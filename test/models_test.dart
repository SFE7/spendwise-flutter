import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/models/category.dart';
import 'package:spendwise/models/expense_transaction.dart';
import 'package:spendwise/models/monthly_budget.dart';
import 'package:spendwise/models/transaction_type.dart';

void main() {
  test('transaction serialization preserves integer millimes and date', () {
    final occurredAt = DateTime.utc(2026, 12, 13, 14, 30);
    final transaction = ExpenseTransaction(
      id: 8,
      categoryId: 3,
      type: TransactionType.expense,
      amountMillimes: 1234567,
      note: 'Groceries',
      occurredAt: occurredAt,
    );

    final restored = ExpenseTransaction.fromMap(transaction.toMap());

    expect(restored.amountMillimes, 1234567);
    expect(restored.type, TransactionType.expense);
    expect(
      restored.occurredAt.millisecondsSinceEpoch,
      occurredAt.millisecondsSinceEpoch,
    );
  });

  test('category and monthly budget serialize using database columns', () {
    const category = Category(
      id: 4,
      name: 'Rent',
      type: TransactionType.expense,
      colorValue: 0xFF008577,
      iconCodePoint: 0xE318,
    );
    const budget = MonthlyBudget(
      categoryId: 4,
      year: 2026,
      month: 12,
      amountMillimes: 50000000,
    );

    expect(Category.fromMap(category.toMap()).name, 'Rent');
    expect(MonthlyBudget.fromMap(budget.toMap()).amountMillimes, 50000000);
  });
}
