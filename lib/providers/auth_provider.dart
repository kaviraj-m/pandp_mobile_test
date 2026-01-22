import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  String? _userEmail;
  String? _authToken;
  bool _isLoggedIn = false;

  String? get userEmail => _userEmail;
  String? get authToken => _authToken;
  bool get isLoggedIn => _isLoggedIn;

  /// Initialize from stored preferences
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _userEmail = prefs.getString('user_email');
    _authToken = prefs.getString('auth_token');
    _isLoggedIn = _authToken != null; // Check token existence for login status
    notifyListeners();
  }

  /// Login with pasted token
  Future<void> loginWithToken(String token) async {
    try {
      if (token.isEmpty) throw Exception('Token cannot be empty');
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      
      _authToken = token;
      _isLoggedIn = true;
      
      // Optionally request a simple profile endpoint to get email/name if needed
      // For now, we just set a placeholder or decode if possible (jwt_decoder package needed for that)
      _userEmail = 'User (Token Auth)'; 
      await prefs.setString('user_email', _userEmail!);

      notifyListeners();
    } catch (e) {
      print('Token login error: $e');
      rethrow;
    }
  }

  /// Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_email');
    await prefs.remove('auth_token');
    
    _userEmail = null;
    _authToken = null;
    _isLoggedIn = false;
    notifyListeners();
  }
}
