# SpendWise

An offline expense tracker for Android, built with Flutter and Dart.

## Stack

- SQLite persistence through `sqflite`
- Provider for app state
- `fl_chart` for the planned statistics screens
- TND values stored as integer millimes (`amount_millimes`), never floating-point

## Current stage

Stage 1 provides the transaction, category, and monthly budget models plus the
SQLite schema and CRUD operations in `lib/data/spendwise_database.dart`.
Categories are specific to income or expense, budgets are limited to expense
categories, and foreign keys prevent deleting categories that are still used.

Run `flutter pub get` and `flutter analyze` to validate the project.
