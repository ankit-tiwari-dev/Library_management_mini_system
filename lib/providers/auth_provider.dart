import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  UserModel? _user;
  
  bool get isAuthenticated => _isAuthenticated;
  UserModel? get user => _user;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('current_user');
    if (userData != null) {
      _user = UserModel.fromJson(json.decode(userData));
      _isAuthenticated = true;
      notifyListeners();
    }
  }

  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<bool> register(String email, String password) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Check if user already exists
      final usersData = prefs.getString('users') ?? '{}';
      final Map<String, dynamic> users = json.decode(usersData);
      
      if (users.containsKey(email)) {
        return false; // User already exists
      }

      final hashedPassword = _hashPassword(password);
      final newUser = UserModel(email: email, passwordHash: hashedPassword);

      // Save user
      users[email] = newUser.toJson();
      await prefs.setString('users', json.encode(users));

      return true;
    } catch (e) {
      print('Registration error: $e');
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersData = prefs.getString('users') ?? '{}';
      final Map<String, dynamic> users = json.decode(usersData);

      if (users.containsKey(email)) {
        final userData = users[email];
        final hashedPassword = _hashPassword(password);

        if (userData['passwordHash'] == hashedPassword) {
          _user = UserModel.fromJson(Map<String, dynamic>.from(userData));
          _isAuthenticated = true;
          await prefs.setString('current_user', json.encode(_user!.toJson()));
          notifyListeners();
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
    _isAuthenticated = false;
    _user = null;
    notifyListeners();
  }
}
