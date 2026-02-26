import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Database Helper - Initializes and manages the SQLite database.
class DatabaseHelper {
  static const String _databaseName = "expense_manager.db";
  static const int _databaseVersion = 1;

  Future<Database> initialize() async {
    final path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Categories Table
    await db.execute('''
      CREATE TABLE Categories (
        id TEXT PRIMARY KEY,
        name TEXT,
        is_synced INTEGER DEFAULT 0,
        is_deleted INTEGER DEFAULT 0
      )
    ''');

    // Transactions Table
    await db.execute('''
      CREATE TABLE Transactions (
        id TEXT PRIMARY KEY,
        amount REAL,
        note TEXT,
        type TEXT,
        category_id TEXT,
        timestamp TEXT,
        is_synced INTEGER DEFAULT 0,
        is_deleted INTEGER DEFAULT 0,
        FOREIGN KEY (category_id) REFERENCES Categories (id)
      )
    ''');
  }
}
