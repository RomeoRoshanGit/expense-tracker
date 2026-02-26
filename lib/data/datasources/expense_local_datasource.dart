import 'package:sqflite/sqflite.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

/// Local Data Source handling SQL operations for Transactions and Categories.
/// Uses SQFlite for relational storage.
class ExpenseLocalDataSource {
  final Database database;

  ExpenseLocalDataSource(this.database);

  // --- Transactions ---

  Future<List<TransactionModel>> getTransactions() async {
    // SQL JOIN to fetch category name
    const query = '''
      SELECT t.*, c.name as category_name
      FROM Transactions t
      LEFT JOIN Categories c ON t.category_id = c.id
      WHERE t.is_deleted = 0
      ORDER BY t.timestamp DESC
    ''';
    final List<Map<String, dynamic>> maps = await database.rawQuery(query);
    return maps.map((map) => TransactionModel.fromJson(map)).toList();
  }

  Future<void> insertTransaction(TransactionModel transaction) async {
    await database.insert(
      'Transactions',
      transaction.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteTransaction(String id) async {
    // Soft delete
    await database.update(
      'Transactions',
      {'is_deleted': 1, 'is_synced': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Categories ---

  Future<List<CategoryModel>> getCategories() async {
    final List<Map<String, dynamic>> maps = await database.query(
      'Categories',
      where: 'is_deleted = 0',
    );
    return maps.map((map) => CategoryModel.fromJson(map)).toList();
  }

  Future<void> insertCategory(CategoryModel category) async {
    await database.insert(
      'Categories',
      category.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  Future<void> deleteCategory(String id) async {
    // Soft delete
    await database.update(
      'Categories',
      {'is_deleted': 1, 'is_synced': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Sync Helpers ---

  Future<List<TransactionModel>> getUnsyncedTransactions() async {
    final maps = await database.query('Transactions', where: 'is_synced = 0 AND is_deleted = 0');
    return maps.map((m) => TransactionModel.fromJson(m)).toList();
  }

  Future<List<TransactionModel>> getDeletedTransactions() async {
    final maps = await database.query('Transactions', where: 'is_deleted = 1');
    return maps.map((m) => TransactionModel.fromJson(m)).toList();
  }

  Future<void> markTransactionSynced(String id) async {
    await database.update('Transactions', {'is_synced': 1}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> permanentlyDeleteTransaction(String id) async {
    await database.delete('Transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAllData() async {
    await database.delete('Transactions');
    await database.delete('Categories');
  }

  Future<List<CategoryModel>> getUnsyncedCategories() async {
    final maps = await database.query('Categories', where: 'is_synced = 0 AND is_deleted = 0');
    return maps.map((m) => CategoryModel.fromJson(m)).toList();
  }

  Future<List<CategoryModel>> getDeletedCategories() async {
    final maps = await database.query('Categories', where: 'is_deleted = 1');
    return maps.map((m) => CategoryModel.fromJson(m)).toList();
  }

  Future<void> markCategorySynced(String id) async {
    await database.update('Categories', {'is_synced': 1}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> permanentlyDeleteCategory(String id) async {
    await database.delete('Categories', where: 'id = ?', whereArgs: [id]);
  }
}
