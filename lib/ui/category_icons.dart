import 'package:flutter/material.dart';

const categoryIcons = <String, IconData>{
  'category': Icons.category_rounded,
  'work': Icons.work_rounded,
  'income': Icons.south_west_rounded,
  'food': Icons.restaurant_rounded,
  'transport': Icons.directions_car_rounded,
  'home': Icons.home_rounded,
  'health': Icons.favorite_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'leisure': Icons.sports_esports_rounded,
  'coffee': Icons.coffee_rounded,
  'education': Icons.school_rounded,
  'travel': Icons.flight_rounded,
  'utilities': Icons.bolt_rounded,
};

IconData iconForCategory(String key) =>
    categoryIcons[key] ?? Icons.category_rounded;
