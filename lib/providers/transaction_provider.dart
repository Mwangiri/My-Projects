import 'package:flutter/material.dart';
import '../models/transaction_item.dart';
import '../data/database_helper.dart';

class TransactionProvider with ChangeNotifier {
  List<TransactionItem> _transactions = [];
  bool _isLoading = false;

  List<TransactionItem> get transactions => _transactions;
  bool get isLoading => _isLoading;

  List<TransactionItem> get incomeTransactions =>
      _transactions.where((t) => t.transactionType == 'Income').toList();
      
  List<TransactionItem> get expenseTransactions =>
      _transactions.where((t) => t.transactionType == 'Expense').toList();

  double get totalIncome =>
      incomeTransactions.fold(0, (sum, item) => sum + item.amount);

  double get totalExpense =>
      expenseTransactions.fold(0, (sum, item) => sum + item.amount);

  double get balance => totalIncome - totalExpense;

  Future<void> fetchTransactions(int userId) async {
    _isLoading = true;
    notifyListeners();
    _transactions = await DatabaseHelper.instance.getTransactions(userId);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTransaction(TransactionItem item) async {
    final newItem = await DatabaseHelper.instance.createTransaction(item);
    _transactions.insert(0, newItem);
    notifyListeners();
  }

  Future<void> updateTransaction(TransactionItem item) async {
    await DatabaseHelper.instance.updateTransaction(item);
    final index = _transactions.indexWhere((t) => t.transactionId == item.transactionId);
    if (index != -1) {
      _transactions[index] = item;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(int id) async {
    await DatabaseHelper.instance.deleteTransaction(id);
    _transactions.removeWhere((t) => t.transactionId == id);
    notifyListeners();
  }

  Future<void> searchTransactions(int userId, String query) async {
    _isLoading = true;
    notifyListeners();
    if (query.isEmpty) {
      _transactions = await DatabaseHelper.instance.getTransactions(userId);
    } else {
      _transactions = await DatabaseHelper.instance.searchTransactions(userId, query);
    }
    _isLoading = false;
    notifyListeners();
  }
}
