import 'package:flutter/material.dart';
import '../models/budget.dart';
import '../data/database_helper.dart';

class BudgetProvider with ChangeNotifier {
  Budget? _currentBudget;
  bool _isLoading = false;

  Budget? get currentBudget => _currentBudget;
  bool get isLoading => _isLoading;

  Future<void> fetchBudget(int userId, String month) async {
    _isLoading = true;
    notifyListeners();
    _currentBudget = await DatabaseHelper.instance.getBudget(userId, month);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setBudget(int userId, double limit, String month) async {
    if (_currentBudget != null && _currentBudget!.month == month) {
      final updated = Budget(
        budgetId: _currentBudget!.budgetId,
        userId: userId,
        monthlyLimit: limit,
        month: month,
      );
      await DatabaseHelper.instance.updateBudget(updated);
      _currentBudget = updated;
    } else {
      final newBudget = Budget(userId: userId, monthlyLimit: limit, month: month);
      _currentBudget = await DatabaseHelper.instance.createBudget(newBudget);
    }
    notifyListeners();
  }
}
