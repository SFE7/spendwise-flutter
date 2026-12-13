import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/data/spendwise_database.dart';
import 'package:spendwise/models/category.dart';
import 'package:spendwise/models/expense_transaction.dart';
import 'package:spendwise/models/monthly_budget.dart';
import 'package:spendwise/models/transaction_type.dart';
import 'package:spendwise/providers/spendwise_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory databaseDirectory;
  final database = SpendWiseDatabase.instance;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    databaseDirectory = await Directory.systemTemp.createTemp(
      'spendwise_database_test_',
    );
    await databaseFactory.setDatabasesPath(databaseDirectory.path);
  });

  tearDown(() async {
    await database.close();
  });

  tearDownAll(() async {
    await databaseDirectory.delete(recursive: true);
  });

  test('seeds default categories once with stable icon keys', () async {
    final categories = await database.getCategories();
    final food = categories.singleWhere((category) => category.name == 'Food');
    expect(
      categories.where((category) => category.type == TransactionType.income),
      hasLength(2),
    );
    expect(food.iconKey, 'food');

    await database.deleteCategory(food.id!);
    await database.close();
    final afterReopen = await database.getCategories();
    expect(afterReopen.any((category) => category.name == 'Food'), isFalse);
  });

  test(
    'provider loads categories, transactions, and current budgets',
    () async {
      final provider = SpendWiseProvider(autoLoad: false);
      addTearDown(provider.dispose);

      await provider.load();

      expect(provider.isLoading, isFalse);
      expect(provider.loadError, isNull);
      expect(provider.categories, isNotEmpty);
      expect(provider.transactions, isEmpty);
    },
  );

  test(
    'transaction CRUD stores exact millimes and enforces category links',
    () async {
      final categoryId = await database.insertCategory(
        const Category(
          name: 'Groceries',
          type: TransactionType.expense,
          colorValue: 0xFF008577,
        ),
      );
      final occurredAt = DateTime(2026, 12, 13);
      final transactionId = await database.insertTransaction(
        ExpenseTransaction(
          categoryId: categoryId,
          type: TransactionType.expense,
          amountMillimes: 1234567,
          note: 'Market',
          occurredAt: occurredAt,
        ),
      );

      final transactions = await database.getTransactions(
        type: TransactionType.expense,
        categoryId: categoryId,
      );
      expect(transactions.single.amountMillimes, 1234567);

      await database.updateTransaction(
        ExpenseTransaction(
          id: transactionId,
          categoryId: categoryId,
          type: TransactionType.expense,
          amountMillimes: 7654321,
          note: 'Updated',
          occurredAt: occurredAt,
        ),
      );
      expect((await database.getTransactions()).single.amountMillimes, 7654321);
      final provider = SpendWiseProvider(autoLoad: false);
      addTearDown(provider.dispose);
      await provider.load();
      expect(
        provider.deleteCategory(categoryId),
        throwsA(isA<CategoryInUseException>()),
      );
      expect(
        database.deleteCategory(categoryId),
        throwsA(isA<DatabaseException>()),
      );

      await database.deleteTransaction(transactionId);
      expect(await database.deleteCategory(categoryId), 1);
    },
  );

  test(
    'monthly budgets are unique by category and month, and expense-only',
    () async {
      final expenseCategoryId = await database.insertCategory(
        const Category(
          name: 'Rent',
          type: TransactionType.expense,
          colorValue: 0xFF008577,
        ),
      );
      final incomeCategoryId = await database.insertCategory(
        const Category(
          name: 'Salary transaction',
          type: TransactionType.income,
          colorValue: 0xFF008577,
        ),
      );

      await database.saveMonthlyBudget(
        MonthlyBudget(
          categoryId: expenseCategoryId,
          year: 2026,
          month: 12,
          amountMillimes: 50000000,
        ),
      );
      await database.saveMonthlyBudget(
        MonthlyBudget(
          categoryId: expenseCategoryId,
          year: 2026,
          month: 12,
          amountMillimes: 55000000,
        ),
      );

      final budgets = await database.getMonthlyBudgets(year: 2026, month: 12);
      expect(budgets, hasLength(1));
      expect(budgets.single.amountMillimes, 55000000);
      expect(
        database.saveMonthlyBudget(
          MonthlyBudget(
            categoryId: incomeCategoryId,
            year: 2026,
            month: 12,
            amountMillimes: 10000000,
          ),
        ),
        throwsArgumentError,
      );
    },
  );
}
