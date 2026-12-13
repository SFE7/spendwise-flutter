import 'package:flutter/foundation.dart' hide Category;
import 'package:sqflite/sqflite.dart';

import '../data/spendwise_database.dart';
import '../models/category.dart';
import '../models/expense_transaction.dart';
import '../models/monthly_budget.dart';
import '../models/transaction_type.dart';

class CategoryInUseException implements Exception {
  const CategoryInUseException();

  @override
  String toString() => 'This category is used by a transaction or budget.';
}

class SpendWiseProvider extends ChangeNotifier {
  SpendWiseProvider({SpendWiseDatabase? database, bool autoLoad = true})
    : _database = database ?? SpendWiseDatabase.instance {
    if (autoLoad) load();
  }

  final SpendWiseDatabase _database;
  bool isLoading = true;
  String? loadError;
  List<Category> categories = const [];
  List<ExpenseTransaction> transactions = const [];
  List<MonthlyBudget> monthlyBudgets = const [];

  DateTime get now => DateTime.now();

  DateTime get monthStart => DateTime(now.year, now.month);

  List<Category> get incomeCategories => categories
      .where((category) => category.type == TransactionType.income)
      .toList(growable: false);

  List<Category> get expenseCategories => categories
      .where((category) => category.type == TransactionType.expense)
      .toList(growable: false);

  List<ExpenseTransaction> get currentMonthTransactions => transactions
      .where(
        (transaction) =>
            transaction.occurredAt.year == now.year &&
            transaction.occurredAt.month == now.month,
      )
      .toList(growable: false);

  int get currentMonthIncome => currentMonthTransactions
      .where((transaction) => transaction.type == TransactionType.income)
      .fold(0, (total, transaction) => total + transaction.amountMillimes);

  int get currentMonthExpenses => currentMonthTransactions
      .where((transaction) => transaction.type == TransactionType.expense)
      .fold(0, (total, transaction) => total + transaction.amountMillimes);

  int get currentMonthBalance => currentMonthIncome - currentMonthExpenses;

  int spentForCategory(int categoryId) => currentMonthTransactions
      .where(
        (transaction) =>
            transaction.type == TransactionType.expense &&
            transaction.categoryId == categoryId,
      )
      .fold(0, (total, transaction) => total + transaction.amountMillimes);

  int? budgetForCategory(int categoryId) {
    for (final budget in monthlyBudgets) {
      if (budget.categoryId == categoryId) return budget.amountMillimes;
    }
    return null;
  }

  Future<void> load({bool showLoading = true}) async {
    isLoading = showLoading;
    if (showLoading) loadError = null;
    notifyListeners();
    try {
      final month = now;
      categories = await _database.getCategories();
      transactions = await _database.getTransactions();
      monthlyBudgets = await _database.getMonthlyBudgets(
        year: month.year,
        month: month.month,
      );
      loadError = null;
    } catch (error) {
      loadError = 'Could not load your local data: $error';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveTransaction(ExpenseTransaction transaction) async {
    if (transaction.id == null) {
      await _database.insertTransaction(transaction);
    } else {
      await _database.updateTransaction(transaction);
    }
    await load(showLoading: false);
  }

  Future<void> deleteTransaction(int id) async {
    await _database.deleteTransaction(id);
    await load(showLoading: false);
  }

  Future<void> saveCategory(Category category) async {
    if (category.id == null) {
      await _database.insertCategory(category);
    } else {
      await _database.updateCategory(category);
    }
    await load(showLoading: false);
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _database.deleteCategory(id);
    } on DatabaseException catch (error) {
      if (error.toString().contains('FOREIGN KEY constraint failed')) {
        throw const CategoryInUseException();
      }
      rethrow;
    }
    await load(showLoading: false);
  }
}
