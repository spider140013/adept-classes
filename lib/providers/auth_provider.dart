import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get error => _error;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('is_logged_in') ?? false;
    
    if (_isLoggedIn) {
      final userId = prefs.getInt('user_id');
      final userName = prefs.getString('user_name');
      final userEmail = prefs.getString('user_email');
      final userPhone = prefs.getString('user_phone');
      
      if (userId != null && userName != null && userEmail != null) {
        _user = User(
          id: userId,
          name: userName,
          email: userEmail,
          phone: userPhone,
        );
      }
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.login(email, password);
      
      if (response['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        
        // Save user data
        final userData = response['user'];
        if (userData != null) {
          await prefs.setInt('user_id', userData['id'] is int ? userData['id'] : int.parse(userData['id'].toString()));
          await prefs.setString('user_name', userData['name'] ?? '');
          await prefs.setString('user_email', userData['email'] ?? '');
          if (userData['phone'] != null) {
            await prefs.setString('user_phone', userData['phone']);
          }
          
          _user = User.fromJson(userData);
        } else {
          // If API doesn't return user data, use email for now
          await prefs.setString('user_email', email);
        }
        
        await prefs.setBool('is_logged_in', true);
        if (response['token'] != null) {
          await prefs.setString('auth_token', response['token']);
        }
        
        _isLoggedIn = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] ?? 'Login failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Connection error. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signup(String name, String phone, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.signup(name, phone, email, password);
      
      if (response['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        
        final userData = response['user'];
        if (userData != null) {
          await prefs.setInt('user_id', userData['id'] is int ? userData['id'] : int.parse(userData['id'].toString()));
          await prefs.setString('user_name', userData['name'] ?? name);
          await prefs.setString('user_email', userData['email'] ?? email);
          await prefs.setString('user_phone', phone);
          
          _user = User.fromJson(userData);
        } else {
          await prefs.setString('user_name', name);
          await prefs.setString('user_email', email);
          await prefs.setString('user_phone', phone);
        }
        
        await prefs.setBool('is_logged_in', true);
        if (response['token'] != null) {
          await prefs.setString('auth_token', response['token']);
        }
        
        _isLoggedIn = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] ?? 'Signup failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Connection error. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _user = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<bool> updateProfile(String name, String email, String phone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.updateProfile(name, email, phone);
      
      if (response['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_name', name);
        await prefs.setString('user_email', email);
        await prefs.setString('user_phone', phone);
        
        _user = User(
          id: _user?.id ?? 0,
          name: name,
          email: email,
          phone: phone,
        );
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] ?? 'Update failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Connection error. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
