import 'package:flutter/foundation.dart';

@immutable
class MonthlyBudget {
  const MonthlyBudget({
    required this.categoryId,
    required this.year,
    required this.month,
    required this.amountMillimes,
  }) : assert(month >= 1 && month <= 12),
       assert(amountMillimes >= 0);

  final int categoryId;
  final int year;
  final int month;
  final int amountMillimes;

  factory MonthlyBudget.fromMap(Map<String, Object?> map) {
    return MonthlyBudget(
      categoryId: map['category_id'] as int,
      year: map['year'] as int,
      month: map['month'] as int,
      amountMillimes: map['amount_millimes'] as int,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'category_id': categoryId,
      'year': year,
      'month': month,
      'amount_millimes': amountMillimes,
    };
  }
}
