import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/category.dart';
import '../models/expense_transaction.dart';
import '../models/monthly_budget.dart';
import '../models/transaction_type.dart';

class SpendWiseDatabase {
  SpendWiseDatabase._();

  static final SpendWiseDatabase instance = SpendWiseDatabase._();

  static const _databaseName = 'spendwise.db';
  static const _databaseVersion = 2;

  Future<Database>? _database;

  Future<Database> get database => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final databasesPath = await getDatabasesPath();
    return openDatabase(
      join(databasesPath, _databaseName),
      version: _databaseVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createSchema,
      onUpgrade: _upgradeSchema,
    );
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL COLLATE NOCASE CHECK (length(trim(name)) > 0),
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        color_value INTEGER NOT NULL,
        icon_key TEXT NOT NULL DEFAULT 'category',
        UNIQUE (type, name)
      )
    ''');
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL REFERENCES categories(id),
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        amount_millimes INTEGER NOT NULL CHECK (amount_millimes > 0),
        note TEXT NOT NULL DEFAULT '',
        occurred_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE monthly_budgets (
        category_id INTEGER NOT NULL REFERENCES categories(id),
        year INTEGER NOT NULL,
        month INTEGER NOT NULL CHECK (month BETWEEN 1 AND 12),
        amount_millimes INTEGER NOT NULL CHECK (amount_millimes >= 0),
        PRIMARY KEY (category_id, year, month)
      )
    ''');
    await db.execute('''
      CREATE INDEX transactions_by_date
      ON transactions (occurred_at DESC)
    ''');
    await db.execute('''
      CREATE INDEX transactions_by_category_date
      ON transactions (category_id, occurred_at DESC)
    ''');
    await db.execute('''
      CREATE INDEX monthly_budgets_by_month
      ON monthly_budgets (year, month)
    ''');
    await db.execute('''
      CREATE TRIGGER validate_transaction_category_insert
      BEFORE INSERT ON transactions
      WHEN (SELECT type FROM categories WHERE id = NEW.category_id) IS NOT NEW.type
      BEGIN
        SELECT RAISE(ABORT, 'transaction type must match category type');
      END
    ''');
    await db.execute('''
      CREATE TRIGGER validate_transaction_category_update
      BEFORE UPDATE OF category_id, type ON transactions
      WHEN (SELECT type FROM categories WHERE id = NEW.category_id) IS NOT NEW.type
      BEGIN
        SELECT RAISE(ABORT, 'transaction type must match category type');
      END
    ''');
    await db.execute('''
      CREATE TRIGGER prevent_category_type_change_with_records
      BEFORE UPDATE OF type ON categories
      WHEN OLD.type IS NOT NEW.type
        AND (
          EXISTS (SELECT 1 FROM transactions WHERE category_id = OLD.id)
          OR EXISTS (SELECT 1 FROM monthly_budgets WHERE category_id = OLD.id)
        )
      BEGIN
        SELECT RAISE(ABORT, 'category with records cannot change type');
      END
    ''');
    await db.execute('''
      CREATE TRIGGER validate_monthly_budget_insert
      BEFORE INSERT ON monthly_budgets
      WHEN (SELECT type FROM categories WHERE id = NEW.category_id) IS NOT 'expense'
      BEGIN
        SELECT RAISE(ABORT, 'monthly budgets require expense categories');
      END
    ''');
    await db.execute('''
      CREATE TRIGGER validate_monthly_budget_update
      BEFORE UPDATE OF category_id, year, month ON monthly_budgets
      WHEN (SELECT type FROM categories WHERE id = NEW.category_id) IS NOT 'expense'
      BEGIN
        SELECT RAISE(ABORT, 'monthly budgets require expense categories');
      END
    ''');
    await db.execute('''
      CREATE TABLE app_metadata (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    await _seedDefaultCategories(db);
  }

  Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE categories ADD COLUMN icon_key TEXT NOT NULL DEFAULT 'category'",
      );
      await db.execute('''
        CREATE TABLE app_metadata (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');
      await _seedDefaultCategories(db);
    }
  }

  Future<void> _seedDefaultCategories(DatabaseExecutor db) async {
    const defaults = [
      Category(
        name: 'Salary',
        type: TransactionType.income,
        colorValue: 0xFF72D7B3,
        iconKey: 'work',
      ),
      Category(
        name: 'Other income',
        type: TransactionType.income,
        colorValue: 0xFF72C8D7,
        iconKey: 'income',
      ),
      Category(
        name: 'Food',
        type: TransactionType.expense,
        colorValue: 0xFFFFB46A,
        iconKey: 'food',
      ),
      Category(
        name: 'Transport',
        type: TransactionType.expense,
        colorValue: 0xFF83A9FF,
        iconKey: 'transport',
      ),
      Category(
        name: 'Housing',
        type: TransactionType.expense,
        colorValue: 0xFFC5A2FF,
        iconKey: 'home',
      ),
      Category(
        name: 'Health',
        type: TransactionType.expense,
        colorValue: 0xFFFF879A,
        iconKey: 'health',
      ),
      Category(
        name: 'Shopping',
        type: TransactionType.expense,
        colorValue: 0xFFFFD166,
        iconKey: 'shopping',
      ),
      Category(
        name: 'Leisure',
        type: TransactionType.expense,
        colorValue: 0xFF76D7C4,
        iconKey: 'leisure',
      ),
    ];

    final metadata = await db.query(
      'app_metadata',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: ['default_categories_seeded'],
      limit: 1,
    );
    if (metadata.isNotEmpty) return;

    final categoryCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM categories'),
    );
    if (categoryCount == 0) {
      for (final category in defaults) {
        await db.insert('categories', category.toMap()..remove('id'));
      }
    }
    await db.insert('app_metadata', {
      'key': 'default_categories_seeded',
      'value': 'true',
    });
  }

  Future<int> insertCategory(Category category) async {
    return (await database).insert(
      'categories',
      category.toMap()..remove('id'),
    );
  }

  Future<int> updateCategory(Category category) async {
    final id = category.id;
    if (id == null) {
      throw ArgumentError('An existing category must have an id to update.');
    }

    final db = await database;
    final currentRows = await db.query(
      'categories',
      columns: ['type'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (currentRows.isNotEmpty &&
        currentRows.single['type'] != category.type.name) {
      final transactions = await db.query(
        'transactions',
        columns: ['id'],
        where: 'category_id = ?',
        whereArgs: [id],
        limit: 1,
      );
      final budgets = await db.query(
        'monthly_budgets',
        columns: ['category_id'],
        where: 'category_id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (transactions.isNotEmpty || budgets.isNotEmpty) {
        throw StateError(
          'A category with transactions or budgets cannot change type.',
        );
      }
    }

    return db.update(
      'categories',
      category.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteCategory(int id) async {
    return (await database).delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Category>> getCategories({TransactionType? type}) async {
    final rows = await (await database).query(
      'categories',
      where: type == null ? null : 'type = ?',
      whereArgs: type == null ? null : [type.name],
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(Category.fromMap).toList(growable: false);
  }

  Future<int> insertTransaction(ExpenseTransaction transaction) async {
    return (await database).insert(
      'transactions',
      transaction.toMap()..remove('id'),
    );
  }

  Future<int> updateTransaction(ExpenseTransaction transaction) async {
    final id = transaction.id;
    if (id == null) {
      throw ArgumentError('An existing transaction must have an id to update.');
    }

    return (await database).update(
      'transactions',
      transaction.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    return (await database).delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<ExpenseTransaction>> getTransactions({
    TransactionType? type,
    int? categoryId,
    DateTime? from,
    DateTime? through,
  }) async {
    final conditions = <String>[];
    final arguments = <Object>[];
    if (type != null) {
      conditions.add('type = ?');
      arguments.add(type.name);
    }
    if (categoryId != null) {
      conditions.add('category_id = ?');
      arguments.add(categoryId);
    }
    if (from != null) {
      conditions.add('occurred_at >= ?');
      arguments.add(from.millisecondsSinceEpoch);
    }
    if (through != null) {
      conditions.add('occurred_at <= ?');
      arguments.add(through.millisecondsSinceEpoch);
    }

    final rows = await (await database).query(
      'transactions',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
      orderBy: 'occurred_at DESC, id DESC',
    );
    return rows.map(ExpenseTransaction.fromMap).toList(growable: false);
  }

  Future<void> saveMonthlyBudget(MonthlyBudget budget) async {
    final db = await database;
    final categories = await db.query(
      'categories',
      columns: ['type'],
      where: 'id = ?',
      whereArgs: [budget.categoryId],
      limit: 1,
    );
    if (categories.isEmpty ||
        categories.single['type'] != TransactionType.expense.name) {
      throw ArgumentError(
        'A monthly budget requires an existing expense category.',
      );
    }

    await db.insert(
      'monthly_budgets',
      budget.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<MonthlyBudget>> getMonthlyBudgets({
    required int year,
    required int month,
  }) async {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Must be between 1 and 12.');
    }
    final rows = await (await database).query(
      'monthly_budgets',
      where: 'year = ? AND month = ?',
      whereArgs: [year, month],
      orderBy: 'category_id ASC',
    );
    return rows.map(MonthlyBudget.fromMap).toList(growable: false);
  }

  Future<int> deleteMonthlyBudget({
    required int categoryId,
    required int year,
    required int month,
  }) async {
    return (await database).delete(
      'monthly_budgets',
      where: 'category_id = ? AND year = ? AND month = ?',
      whereArgs: [categoryId, year, month],
    );
  }

  Future<void> close() async {
    final dbFuture = _database;
    if (dbFuture == null) return;

    final db = await dbFuture;
    await db.close();
    _database = null;
  }
}
