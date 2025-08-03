import 'package:flutter/foundation.dart';
import 'package:transaction_manager/database/database_helper.dart';

import '../model/transaction.dart';

class TransactionViewModel extends ChangeNotifier {
  List<TransactionModel> _transactions = [];

  List<TransactionModel> get transactions => _transactions;

  final DatabaseHelper _dbHelper = DatabaseHelper();

  double cashBalance = 0;
  double bankBalance = 0;

  Future<void> loadBalances() async {
    final balances = await _dbHelper.getBalances();
    cashBalance = balances['cash']!;
    bankBalance = balances['bank']!;
    notifyListeners();
  }

  Future<void> addTransaction(
    String title,
    double amount,
    String type,
    String mode,
  ) async {
    final currentBalances = await _dbHelper.getBalances();
    double oldBalance = mode == 'Cash'
        ? currentBalances['cash']!
        : currentBalances['bank']!;
    double newBalance = type == 'Credit'
        ? oldBalance + amount
        : oldBalance - amount;

    if (newBalance < 0) {
      throw Exception("Low balance cannot debit amount.");
    }

    final tx = TransactionModel(
      title: title,
      amount: amount,
      type: type,
      mode: mode,
      balanceAfter: newBalance,
      timestamp: DateTime.now(),
    );

    await _dbHelper.insertTransaction(tx);
    await _dbHelper.updateBalance(mode, newBalance);
    await loadBalances();
    await loadTransactions();
  }

  Future<void> loadTransactions() async {
    _transactions = await _dbHelper.getTransactions();
    notifyListeners();
  }

  Future<void> loadTransactionsBetween(DateTime start, DateTime end) async {
    final db = await _dbHelper.database;

    final result = await db.query(
      'transactions',
      where: 'datetime(timestamp) BETWEEN datetime(?) AND datetime(?)',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'timestamp DESC',
    );

    _transactions = result.map((e) => TransactionModel.fromMap(e)).toList();
    notifyListeners();
  }

  Future<void> deleteTransaction(int id) async {
    await _dbHelper.deleteTransaction(id);
    await loadTransactions();
  }
}
