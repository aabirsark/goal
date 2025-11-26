import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_strategy_app/models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];

  List<NotificationModel> get notifications => _notifications;
  List<NotificationModel> get unreadNotifications =>
      _notifications.where((n) => !n.isRead).toList();

  int get unreadCount => unreadNotifications.length;

  List<NotificationModel> filterByType(NotificationType? type) {
    if (type == null) return _notifications;
    return _notifications.where((n) => n.type == type).toList();
  }

  NotificationProvider() {
    _loadNotifications();
    _addSampleNotifications(); // Add sample data for demo
  }

  Future<void> _loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> notifList =
        prefs.getStringList('notifications_list') ?? [];
    _notifications =
        notifList.map((n) => NotificationModel.fromJson(n)).toList();
    notifyListeners();
  }

  Future<void> _saveNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> notifList =
        _notifications.map((n) => n.toJson()).toList();
    await prefs.setStringList('notifications_list', notifList);
  }

  void addNotification(NotificationModel notification) {
    _notifications.insert(0, notification); // Add to beginning
    _saveNotifications();
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      _saveNotifications();
      notifyListeners();
    }
  }

  void markAllAsRead() {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    _saveNotifications();
    notifyListeners();
  }

  void deleteNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    _saveNotifications();
    notifyListeners();
  }

  void _addSampleNotifications() {
    if (_notifications.isEmpty) {
      final now = DateTime.now();
      _notifications = [
        NotificationModel(
          id: '1',
          title: 'Goal Achieved! 🎉',
          message: 'You completed your weekly meditation goal!',
          type: NotificationType.goal,
          icon: 'target',
          timestamp: now.subtract(const Duration(hours: 2)),
        ),
        NotificationModel(
          id: '2',
          title: 'Reminder: Drink Water',
          message: 'Stay hydrated! Time for your water break.',
          type: NotificationType.reminder,
          icon: 'water_drop',
          timestamp: now.subtract(const Duration(hours: 5)),
        ),
        NotificationModel(
          id: '3',
          title: 'New Habit Added',
          message: 'Morning Yoga has been added to your routine.',
          type: NotificationType.habit,
          icon: 'check_circle',
          timestamp: now.subtract(const Duration(hours: 5)),
        ),
        NotificationModel(
          id: '4',
          title: 'Weekly Progress Report',
          message: 'Your weekly summary is ready to view!',
          type: NotificationType.report,
          icon: 'notifications',
          timestamp: now.subtract(const Duration(days: 1)),
        ),
      ];
      _saveNotifications();
    }
  }
}
