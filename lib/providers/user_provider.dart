import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/database_helper.dart';
import '../models/user_model.dart';

class UserProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  UserModel? _currentUser;
  bool _isLoggedIn = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('userEmail') || !prefs.containsKey('userPassword')) {
      return;
    }
    final email = prefs.getString('userEmail')!;
    final password = prefs.getString('userPassword')!;
    await login(email, password);
  }

  Future<bool> login(String email, String password) async {
    // Handle hardcoded admin account
    if (email == 'admin@ucd.ac.ma' && password == 'estsb') {
      _currentUser = UserModel(
        id: 'admin_user',
        fullName: 'Admin ESTSB',
        email: email,
        password: password,
        major: 'Administration',
        year: 'Staff',
        role: UserRole.admin,
      );
      _isLoggedIn = true;
      notifyListeners();
      return true;
    }

    final user = await _dbHelper.getUser(email, password);
    if (user != null) {
      _currentUser = user;
      _isLoggedIn = true;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userEmail', email);
      await prefs.setString('userPassword', password);

      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> signUp(UserModel user) async {
    await _dbHelper.insertUser(user);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isFirstLaunch', false);
    
    // Automatically log the user in after sign up
    await login(user.email, user.password);
  }

  Future<bool> checkIfUserExists(String email) async {
    return await _dbHelper.doesUserExist(email);
  }

  Future<void> updateUser(UserModel user) async {
    await _dbHelper.updateUser(user);
    _currentUser = user;
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    _isLoggedIn = false;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userEmail');
    await prefs.remove('userPassword');

    notifyListeners();
  }
}
