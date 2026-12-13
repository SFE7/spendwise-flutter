import 'package:flutter/foundation.dart';

import 'transaction_type.dart';

@immutable
class ExpenseTransaction {
  const ExpenseTransaction({
    this.id,
    required this.categoryId,
    required this.type,
    required this.amountMillimes,
    required this.note,
    required this.occurredAt,
  }) : assert(amountMillimes > 0);

  final int? id;
  final int categoryId;
  final TransactionType type;
  final int amountMillimes;
  final String note;
  final DateTime occurredAt;

  factory ExpenseTransaction.fromMap(Map<String, Object?> map) {
    return ExpenseTransaction(
      id: map['id'] as int,
      categoryId: map['category_id'] as int,
      type: TransactionType.fromDatabaseValue(map['type'] as String),
      amountMillimes: map['amount_millimes'] as int,
      note: map['note'] as String,
      occurredAt: DateTime.fromMillisecondsSinceEpoch(
        map['occurred_at'] as int,
      ),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'category_id': categoryId,
      'type': type.name,
      'amount_millimes': amountMillimes,
      'note': note,
      'occurred_at': occurredAt.millisecondsSinceEpoch,
    };
  }
}
