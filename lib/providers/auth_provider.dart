import 'package:flutter/material.dart';
import '../models/user.dart';
import '../data/database_helper.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<bool> login(String email, String password) async {
    final user = await DatabaseHelper.instance.getUser(email, password);
    if (user != null) {
      _currentUser = user;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register(String name, String email, String password, String employmentStatus) async {
    try {
      final newUser = User(name: name, email: email, password: password, employmentStatus: employmentStatus);
      final user = await DatabaseHelper.instance.createUser(newUser);
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
