import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/notification_item.dart';

class ApiService {
  // TODO: Update this to your actual backend URL
  static const String baseUrl = 'https://tube-fastest-walk-excluding.trycloudflare.com'; 
  // static const String baseUrl = 'http://10.0.2.2:3070'; // Android emulator localhost
  // static const String baseUrl = 'https://your-tunnel-url.com'; // Cloudflare/Ngrok

  String? _authToken;

  void setAuthToken(String token) {
    _authToken = token;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      };

  /// Login user via Cognito (Direct HTTP)
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      // Direct call to AWS Cognito IDP
      final response = await http.post(
        Uri.parse('https://cognito-idp.me-central-1.amazonaws.com/'),
        headers: {
          'Content-Type': 'application/x-amz-json-1.1',
          'X-Amz-Target': 'AWSCognitoIdentityProviderService.InitiateAuth',
        },
        body: jsonEncode({
          'AuthFlow': 'USER_PASSWORD_AUTH',
          'ClientId': '53ve1slo6bd2f93b33ereudeen', // Mobile Client ID
          'AuthParameters': {
            'USERNAME': email,
            'PASSWORD': password,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final result = data['AuthenticationResult'];
        
        return {
          'success': true,
          'data': {
            'token': result['AccessToken'], 
            'idToken': result['IdToken'],
            'refreshToken': result['RefreshToken'],
            'user': {'email': email} // Mock user object for compatibility
          }
        };
      } else {
        print('Cognito Error: ${response.body}');
        throw Exception('Login failed: ${response.body}');
      }
    } catch (e) {
      print('Error during login: $e');
      rethrow;
    }
  }

  /// Register device token with backend
  Future<bool> registerDeviceToken(String token, String platform) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/notifications/register-device'),
        headers: _headers,
        body: jsonEncode({
          'token': token,
          'platform': platform,
        }),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error registering device token: $e');
      return false;
    }
  }

  /// Get user notifications
  Future<List<NotificationItem>> getNotifications({
    int page = 1,
    int limit = 20,
    bool unreadOnly = false,
  }) async {
    try {
      final response = await http.get(
        Uri.parse(
            '$baseUrl/notifications?page=$page&limit=$limit&unreadOnly=$unreadOnly'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> items = data['data'] ?? [];
        return items.map((json) => NotificationItem.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching notifications: $e');
      return [];
    }
  }

  /// Get unread count
  Future<int> getUnreadCount() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notifications/unread-count'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['unreadCount'] ?? 0;
      }
      return 0;
    } catch (e) {
      print('Error fetching unread count: $e');
      return 0;
    }
  }

  /// Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/notifications/$notificationId/read'),
        headers: _headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error marking notification as read: $e');
      return false;
    }
  }

  /// Mark all notifications as read
  Future<bool> markAllAsRead() async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/notifications/mark-all-read'),
        headers: _headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error marking all as read: $e');
      return false;
    }
  }

  /// Remove device token (logout)
  Future<bool> removeDeviceToken(String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/notifications/remove-device'),
        headers: _headers,
        body: jsonEncode({'token': token}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error removing device token: $e');
      return false;
    }
  }
}
