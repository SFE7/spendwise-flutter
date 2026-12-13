import 'package:flutter/foundation.dart';

import 'transaction_type.dart';

@immutable
class Category {
  const Category({
    this.id,
    required this.name,
    required this.type,
    required this.colorValue,
    this.iconKey = 'category',
  }) : assert(name != '');

  final int? id;
  final String name;
  final TransactionType type;
  final int colorValue;
  final String iconKey;

  factory Category.fromMap(Map<String, Object?> map) {
    return Category(
      id: map['id'] as int,
      name: map['name'] as String,
      type: TransactionType.fromDatabaseValue(map['type'] as String),
      colorValue: map['color_value'] as int,
      iconKey: map['icon_key'] as String? ?? 'category',
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name.trim(),
      'type': type.name,
      'color_value': colorValue,
      'icon_key': iconKey,
    };
  }
}
