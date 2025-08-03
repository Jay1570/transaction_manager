import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:transaction_manager/model/transaction.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final path = join(await getDatabasesPath(), 'transactions.db');
    _database = await openDatabase(path, version: 1, onCreate: _onCreate);
    return _database!;
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE transactions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT,
      amount REAL,
      type TEXT,
      mode TEXT,
      balanceAfter REAL,
      timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
    )
  ''');

    await db.execute('''
    CREATE TABLE balances (
      id INTEGER PRIMARY KEY,
      cash REAL,
      bank REAL
    )
  ''');

    await db.insert('balances', {'id': 1, 'cash': 0, 'bank': 0});
  }

  Future<List<TransactionModel>> getTransactions() async {
    final db = await database;
    final result = await db.query('transactions', orderBy: 'timestamp DESC');
    return result.map((e) => TransactionModel.fromMap(e)).toList();
  }

  Future<void> insertTransaction(TransactionModel tx) async {
    final db = await database;
    await db.insert(
      'transactions',
      tx.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteTransaction(int id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, double>> getBalances() async {
    final db = await database;
    final result = await db.query('balances', where: 'id = ?', whereArgs: [1]);
    final row = result.first;
    return {
      'cash': (row['cash'] as num).toDouble(),
      'bank': (row['bank'] as num).toDouble(),
    };
  }

  Future<void> updateBalance(String mode, double newBalance) async {
    final db = await database;
    await db.update(
      'balances',
      {mode.toLowerCase(): newBalance},
      where: 'id = ?',
      whereArgs: [1],
    );
  }
}
