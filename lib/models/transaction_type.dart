enum TransactionType {
  income,
  expense;

  static TransactionType fromDatabaseValue(String value) {
    return switch (value) {
      'income' => TransactionType.income,
      'expense' => TransactionType.expense,
      _ => throw ArgumentError.value(
        value,
        'value',
        'Unknown transaction type',
      ),
    };
  }
}
