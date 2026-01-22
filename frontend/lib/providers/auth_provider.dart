import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _token;
  bool _isLoading = false;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _loadUserData();
  }

  // Load user data from shared preferences
  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userData = prefs.getString('userData');
    String? token = prefs.getString('token');

    if (userData != null && token != null) {
      Map<String, dynamic> userMap = json.decode(userData);
      _user = User.fromJson(userMap);
      _token = token;
      notifyListeners();
    }
  }

  // Check if user is logged in
  Future<bool> checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    return token != null && token.isNotEmpty;
  }

  // Register a new user
  Future<bool> register(String fullName, String phoneNumber, String? email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.register(fullName, phoneNumber, email, password);
      
      if (response['success']) {
        // Save token and user data
        await _saveUserData(response['user'], response['token']);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print('Registration error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login user
  Future<bool> login(String phoneNumber, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.login(phoneNumber, password);
      
      if (response['success']) {
        // Save token and user data
        await _saveUserData(response['user'], response['token']);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print('Login error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save user data to shared preferences
  Future<void> _saveUserData(Map<String, dynamic> userData, String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    
    _user = User.fromJson(userData);
    _token = token;
    
    await prefs.setString('userData', json.encode(userData));
    await prefs.setString('token', token);
    
    notifyListeners();
  }

  // Logout user
  Future<void> logout() async {
    _user = null;
    _token = null;
    
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('userData');
    await prefs.remove('token');
    
    notifyListeners();
  }

  // Get user profile
  Future<Map<String, dynamic>?> getUserProfile() async {
    if (_token == null) return null;
    
    try {
      final response = await ApiService.getUserProfile(_token!);
      if (response['success']) {
        // Update local user data
        _user = User.fromJson(response['user']);
        notifyListeners();
        return response;
      }
      return null;
    } catch (e) {
      print('Get user profile error: $e');
      return null;
    }
  }

  // Update user profile
  Future<bool> updateUserProfile({
    String? fullName,
    String? email,
    DateTime? dateOfBirth,
    String? gender,
  }) async {
    if (_token == null) return false;
    
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.updateUserProfile(
        _token!,
        fullName: fullName,
        email: email,
        dateOfBirth: dateOfBirth,
        gender: gender,
      );
      
      if (response['success']) {
        // Update local user data
        _user = User.fromJson(response['user']);
        
        // Update shared preferences
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('userData', json.encode(response['user']));
        
        return true;
      }
      return false;
    } catch (e) {
      print('Update user profile error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}