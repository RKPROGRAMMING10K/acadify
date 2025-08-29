import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notification.dart';

class NotificationState {
  final List<AppNotification> notifications;
  final bool isLoading;
  final String? error;

  const NotificationState({
    this.notifications = const [],
    this.isLoading = false,
    this.error,
  });

  NotificationState copyWith({
    List<AppNotification>? notifications,
    bool? isLoading,
    String? error,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  List<AppNotification> get unreadNotifications =>
      notifications.where((n) => !n.isRead).toList();

  List<AppNotification> get recentNotifications =>
      notifications.take(5).toList();
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  static const String _storageKey = 'app_notifications';

  NotificationNotifier() : super(const NotificationState()) {
    loadNotifications();
    _generateSampleNotifications();
  }

  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList(_storageKey) ?? [];

      final notifications = notificationsJson
          .map((json) => AppNotification.fromJson(jsonDecode(json)))
          .toList();

      // Sort by timestamp (newest first)
      notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      state = state.copyWith(notifications: notifications, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to load notifications: $e',
        isLoading: false,
      );
    }
  }

  Future<void> saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = state.notifications
          .map((notification) => jsonEncode(notification.toJson()))
          .toList();

      await prefs.setStringList(_storageKey, notificationsJson);
    } catch (e) {
      state = state.copyWith(error: 'Failed to save notifications: $e');
    }
  }

  Future<void> addNotification(AppNotification notification) async {
    final updatedNotifications = [notification, ...state.notifications];
    state = state.copyWith(notifications: updatedNotifications);
    await saveNotifications();
  }

  Future<void> markAsRead(String notificationId) async {
    final updatedNotifications = state.notifications.map((notification) {
      if (notification.id == notificationId) {
        return notification.copyWith(isRead: true);
      }
      return notification;
    }).toList();

    state = state.copyWith(notifications: updatedNotifications);
    await saveNotifications();
  }

  Future<void> markAllAsRead() async {
    final updatedNotifications = state.notifications
        .map((notification) => notification.copyWith(isRead: true))
        .toList();

    state = state.copyWith(notifications: updatedNotifications);
    await saveNotifications();
  }

  Future<void> deleteNotification(String notificationId) async {
    final updatedNotifications = state.notifications
        .where((notification) => notification.id != notificationId)
        .toList();

    state = state.copyWith(notifications: updatedNotifications);
    await saveNotifications();
  }

  Future<void> clearAllNotifications() async {
    state = state.copyWith(notifications: []);
    await saveNotifications();
  }

  void _generateSampleNotifications() {
    // Only generate sample data if no notifications exist
    if (state.notifications.isEmpty) {
      final sampleNotifications = [
        AppNotification(
          id: 'notif_1',
          title: 'Assignment Due Tomorrow',
          message:
              'Your Mathematics assignment is due tomorrow at 11:59 PM. Don\'t forget to submit!',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          type: NotificationType.assignment,
        ),
        AppNotification(
          id: 'notif_2',
          title: 'Exam Schedule Released',
          message:
              'Mid-term examination schedule has been published. Check your exam dates.',
          timestamp: DateTime.now().subtract(const Duration(hours: 5)),
          type: NotificationType.exam,
        ),
        AppNotification(
          id: 'notif_3',
          title: 'Fee Payment Reminder',
          message:
              'Your semester fee payment is due in 3 days. Please make the payment to avoid late charges.',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          type: NotificationType.fee,
        ),
        AppNotification(
          id: 'notif_4',
          title: 'Low Attendance Alert',
          message:
              'Your attendance in Physics is below 75%. Please attend classes regularly.',
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
          type: NotificationType.attendance,
        ),
        AppNotification(
          id: 'notif_5',
          title: 'New Course Material',
          message:
              'New study material for Computer Science has been uploaded to the portal.',
          timestamp: DateTime.now().subtract(const Duration(days: 3)),
          type: NotificationType.academic,
          isRead: true,
        ),
        AppNotification(
          id: 'notif_6',
          title: 'Holiday Announcement',
          message:
              'College will remain closed on Monday due to public holiday.',
          timestamp: DateTime.now().subtract(const Duration(days: 4)),
          type: NotificationType.announcement,
          isRead: true,
        ),
      ];

      state = state.copyWith(notifications: sampleNotifications);
      saveNotifications();
    }
  }
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
      return NotificationNotifier();
    });
