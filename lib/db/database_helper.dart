import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expense.db');
    return _database!;
  }
  /// INSERT TRANSACTION
  Future<int> insertTransaction(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('transactions', row);
  }

  /// GET ALL TRANSACTIONS
  Future<List<Map<String, dynamic>>> getAllTransactions() async {
    final db = await instance.database;
    return await db.query('transactions');
  }
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {

    /// 📂 BẢNG CATEGORY
    await db.execute('''
    CREATE TABLE categories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      type TEXT NOT NULL, -- expense / income
      icon TEXT,
      color TEXT
    )
  ''');

    /// 💰 BẢNG ACCOUNT (ví tiền)
    await db.execute('''
    CREATE TABLE accounts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      balance REAL DEFAULT 0
    )
  ''');

    /// 📊 BẢNG TRANSACTION
    await db.execute('''
    CREATE TABLE transactions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT,
      amount REAL NOT NULL,
      type TEXT NOT NULL, -- expense / income
      category_id INTEGER,
      account_id INTEGER,
      date TEXT,
      note TEXT,

      FOREIGN KEY (category_id) REFERENCES categories (id),
      FOREIGN KEY (account_id) REFERENCES accounts (id)
    )
  ''');

    /// 🌱 DATA MẪU

    await db.insert('categories', {
      'name': 'Ăn uống',
      'type': 'expense',
      'icon': 'food',
      'color': 'orange'
    });

    await db.insert('categories', {
      'name': 'Giải trí',
      'type': 'expense',
      'icon': 'movie',
      'color': 'red'
    });

    await db.insert('categories', {
      'name': 'Mua sắm',
      'type': 'expense',
      'icon': 'salary',
      'color': 'green'
    });

    await db.insert('accounts', {
      'name': 'Tiền mặt',
      'balance': 1000000
    });

    await db.insert('accounts', {
      'name': 'Ngân hàng',
      'balance': 5000000
    });
  }
}
