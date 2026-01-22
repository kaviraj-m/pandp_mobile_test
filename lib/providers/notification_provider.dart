import 'package:flutter/material.dart';
import '../models/notification_item.dart';
import '../services/api_service.dart';

class NotificationProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<NotificationItem> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;

  List<NotificationItem> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setAuthToken(String token) {
    _apiService.setAuthToken(token);
  }

  /// Load notifications from API
  Future<void> loadNotifications({bool refresh = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notifications = await _apiService.getNotifications();
      await loadUnreadCount();
    } catch (e) {
      _error = 'Failed to load notifications';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load unread count
  Future<void> loadUnreadCount() async {
    _unreadCount = await _apiService.getUnreadCount();
    notifyListeners();
  }

  /// Mark notification as read
  Future<void> markAsRead(String id) async {
    final success = await _apiService.markAsRead(id);
    if (success) {
      // Update local state
      final index = _notifications
          .indexWhere((n) => n.id == id);
      if (index != -1) {
        final notification = _notifications[index];
        _notifications[index] = NotificationItem(
          id: notification.id,
          notificationId: notification.notificationId,
          title: notification.title,
          message: notification.message,
          type: notification.type,
          sentAt: notification.sentAt,
          isRead: true,
          readAt: DateTime.now(),
        );
        _unreadCount = _unreadCount > 0 ? _unreadCount - 1 : 0;
        notifyListeners();
      }
    }
  }

  /// Mark all as read
  Future<void> markAllAsRead() async {
    final success = await _apiService.markAllAsRead();
    if (success) {
      // Update local state
      _notifications = _notifications.map((n) {
        return NotificationItem(
          id: n.id,
          notificationId: n.notificationId,
          title: n.title,
          message: n.message,
          type: n.type,
          sentAt: n.sentAt,
          isRead: true,
          readAt: DateTime.now(),
        );
      }).toList();
      _unreadCount = 0;
      notifyListeners();
    }
  }
}
