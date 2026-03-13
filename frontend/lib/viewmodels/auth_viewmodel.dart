import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/api_service.dart';
import '../../core/constants/app_constants.dart';

class AuthViewModel extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _errorMessage;
  int? _userId;
  String? _userName;
  String? _userEmail;

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get userId => _userId;
  String? get userName => _userName;
  String? get userEmail => _userEmail;

  Future<void> checkLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token != null) {
      _isLoggedIn = true;
      _userId = prefs.getInt('user_id');
      _userName = prefs.getString('user_name');
      _userEmail = prefs.getString('user_email');
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final response = await ApiService.post(AppConstants.login, {
        'email': email,
        'password': password,
      });
      await _saveSession(response);
      _isLoggedIn = true;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Connection failed. Check if server is running.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register(
    String name,
    String email,
    String password,
    String phone,
  ) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final response = await ApiService.post(AppConstants.register, {
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
      });
      await _saveSession(response);
      _isLoggedIn = true;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Connection failed. Check if server is running.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await ApiService.clearToken();
    _isLoggedIn = false;
    _userId = null;
    _userName = null;
    _userEmail = null;
    notifyListeners();
  }

  Future<void> _saveSession(Map<String, dynamic> response) async {
    final prefs = await SharedPreferences.getInstance();
    await ApiService.saveToken(response['accessToken']);
    await prefs.setInt('user_id', response['userId']);
    await prefs.setString('user_name', response['name']);
    await prefs.setString('user_email', response['email']);
    _userId = response['userId'];
    _userName = response['name'];
    _userEmail = response['email'];
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }
}
