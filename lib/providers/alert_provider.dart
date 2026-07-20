import 'package:flutter/material.dart';
import '../models/alert.dart';
import '../data/database_helper.dart';

class AlertProvider with ChangeNotifier {
  List<AppAlert> _alerts = [];
  bool _isLoading = false;

  List<AppAlert> get alerts => _alerts;
  bool get isLoading => _isLoading;

  Future<void> fetchAlerts(int userId) async {
    _isLoading = true;
    notifyListeners();
    _alerts = await DatabaseHelper.instance.getAlerts(userId);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addAlert(int userId, String message) async {
    final newAlert = AppAlert(
      userId: userId,
      message: message,
      date: DateTime.now(),
    );
    final saved = await DatabaseHelper.instance.createAlert(newAlert);
    _alerts.insert(0, saved);
    notifyListeners();
  }
}
