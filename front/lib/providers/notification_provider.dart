// lib/providers/notification_provider.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/notification_model.dart';
import '../utils/token_manager.dart';
import '../utils/user_manager.dart';

class NotificationProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int _unreadCount = 0;
  static const String baseUrl = 'http://localhost:5000/api/notifications';

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  int get unreadCount => _unreadCount;

  Future<Map<String, String>> _getHeaders() async {
    final token = await TokenManager.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<void> fetchNotifications({bool refresh = false}) async {
    if (_isLoading) return;

    try {
      _isLoading = true;
      if (refresh) {
        _currentPage = 1;
        _hasMore = true;
        _notifications.clear();
      }

      if (!_hasMore) {
        _isLoading = false;
        return;
      }

      final response = await http.get(
        Uri.parse('$baseUrl?page=$_currentPage&limit=20'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> notificationsJson = data['notifications'] ?? [];

        final List<NotificationModel> newNotifications = notificationsJson
            .map((json) => NotificationModel.fromJson(json))
            .toList();

        if (refresh) {
          _notifications = newNotifications;
        } else {
          _notifications.addAll(newNotifications);
        }

        _hasMore = _currentPage < (data['pagination']?['pages'] ?? 1);
        _currentPage++;
        _unreadCount = data['unreadCount'] ?? 0;

        notifyListeners();
      } else {
        throw Exception('Failed to load notifications');
      }
    } catch (error) {
      print('Error fetching notifications: $error');
      rethrow;
    } finally {
      _isLoading = false;
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/$notificationId/read'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final index = _notifications.indexWhere((n) => n.id == notificationId);
        if (index != -1) {
          _notifications[index] = NotificationModel(
            id: _notifications[index].id,
            title: _notifications[index].title,
            message: _notifications[index].message,
            type: _notifications[index].type,
            data: _notifications[index].data,
            read: true,
            createdAt: _notifications[index].createdAt,
            readAt: DateTime.now(),
          );

          _unreadCount = _unreadCount > 0 ? _unreadCount - 1 : 0;

          notifyListeners();
        }
      }
    } catch (error) {
      print('Error marking notification as read: $error');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/read-all'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        _notifications = _notifications
            .map(
              (notification) => NotificationModel(
                id: notification.id,
                title: notification.title,
                message: notification.message,
                type: notification.type,
                data: notification.data,
                read: true,
                createdAt: notification.createdAt,
                readAt: DateTime.now(),
              ),
            )
            .toList();

        _unreadCount = 0;

        notifyListeners();
      }
    } catch (error) {
      print('Error marking all as read: $error');
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$notificationId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        _notifications.removeWhere((n) => n.id == notificationId);
        notifyListeners();
      }
    } catch (error) {
      print('Error deleting notification: $error');
    }
  }

  Future<void> loadUnreadCount() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/unread-count'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _unreadCount = data['unreadCount'] ?? 0;
        notifyListeners();
      }
    } catch (error) {
      print('Error loading unread count: $error');
    }
  }

  void clear() {
    _notifications.clear();
    _currentPage = 1;
    _hasMore = true;
    _unreadCount = 0;
    notifyListeners();
  }
}
