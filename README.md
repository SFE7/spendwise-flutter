# SpendWise

An offline expense tracker for Android, built with Flutter and Dart.

## Stack

- SQLite persistence through `sqflite`
- Provider for app state
- `fl_chart` for the planned statistics screens
- TND values stored as integer millimes (`amount_millimes`), never floating-point

## Current stage

Stages 1 and 2 provide the transaction, category, and monthly budget models,
SQLite persistence, Provider-backed app state, and the dashboard, statistics
placeholders, and category settings screens. Default categories are seeded on
first launch; category icons are stored as keys mapped to compile-time `Icons`.
Categories are specific to income or expense, budgets are limited to expense
categories, and foreign keys prevent deleting categories that are still used.

Amounts are entered and displayed with exactly three decimal places. Parsing,
formatting, storage, and aggregation use integer millimes.

Run `flutter pub get` and `flutter analyze` to validate the project.
