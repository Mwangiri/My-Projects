import 'package:flutter/material.dart';
import '../models/savings_goal.dart';
import '../data/database_helper.dart';

class SavingsProvider with ChangeNotifier {
  List<SavingsGoal> _goals = [];
  bool _isLoading = false;

  List<SavingsGoal> get goals => _goals;
  bool get isLoading => _isLoading;

  Future<void> fetchGoals(int userId) async {
    _isLoading = true;
    notifyListeners();
    _goals = await DatabaseHelper.instance.getSavingsGoals(userId);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addGoal(SavingsGoal goal) async {
    final newGoal = await DatabaseHelper.instance.createSavingsGoal(goal);
    _goals.add(newGoal);
    notifyListeners();
  }

  Future<void> updateGoal(SavingsGoal goal) async {
    await DatabaseHelper.instance.updateSavingsGoal(goal);
    final index = _goals.indexWhere((g) => g.goalId == goal.goalId);
    if (index != -1) {
      _goals[index] = goal;
      notifyListeners();
    }
  }
  
  Future<void> deleteGoal(int id) async {
    await DatabaseHelper.instance.deleteSavingsGoal(id);
    _goals.removeWhere((g) => g.goalId == id);
    notifyListeners();
  }
}
