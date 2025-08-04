import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal() {
    _initLocalNotifications();
    _loadNotificationsFromPrefs();
  }

  final List<NotificationItem> _notifications = [];
  final ValueNotifier<List<NotificationItem>> notificationsNotifier = 
      ValueNotifier<List<NotificationItem>>([]);

  // Local notifications plugin
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> _initLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );
    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // Request notification permissions (required for Android 13+)
    // Removed requestPermission() call as per user request
  }

  List<NotificationItem> get notifications => _notifications;

  void addNotification({
    required String title,
    required String message,
    required NotificationType type,
    String? candidateName,
  }) {
    final notification = NotificationItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      type: type,
      candidateName: candidateName,
      timestamp: DateTime.now(),
      isRead: false,
    );

    _notifications.insert(0, notification);
    notificationsNotifier.value = List.from(_notifications);
    _saveNotificationsToPrefs();

    // Show local (top-bar) notification
    _showLocalNotification(title, message);

    // Placeholder for push notification logic
    // _sendPushNotificationToBackend(title, message, type, candidateName);
  }

  Future<void> _showLocalNotification(String title, String message) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'default_channel_id',
      'Default',
      channelDescription: 'Default channel for notifications',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      message,
      platformChannelSpecifics,
    );
  }

  // Placeholder for push notification logic
  // Future<void> _sendPushNotificationToBackend(String title, String message, NotificationType type, String? candidateName) async {
  //   // TODO: Implement push notification trigger via backend
  // }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      notificationsNotifier.value = List.from(_notifications);
      _saveNotificationsToPrefs();
    }
  }

  void markAllAsRead() {
    for (var notification in _notifications) {
      notification.isRead = true;
    }
    notificationsNotifier.value = List.from(_notifications);
    _saveNotificationsToPrefs();
  }

  void clearAll() {
    _notifications.clear();
    notificationsNotifier.value = [];
    _saveNotificationsToPrefs();
  }

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // Persist notifications to shared_preferences
  Future<void> _saveNotificationsToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final notificationList = _notifications.map((n) => n.toJson()).toList();
    prefs.setString('notifications', jsonEncode(notificationList));
  }

  // Load notifications from shared_preferences
  Future<void> _loadNotificationsFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('notifications');
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      _notifications.clear();
      _notifications.addAll(decoded.map((n) => NotificationItem.fromJson(n)));
      notificationsNotifier.value = List.from(_notifications);
    }
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final String? candidateName;
  final DateTime timestamp;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.candidateName,
    required this.timestamp,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'type': type.index,
        'candidateName': candidateName,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
      };

  factory NotificationItem.fromJson(Map<String, dynamic> json) => NotificationItem(
        id: json['id'],
        title: json['title'],
        message: json['message'],
        type: NotificationType.values[json['type']],
        candidateName: json['candidateName'],
        timestamp: DateTime.parse(json['timestamp']),
        isRead: json['isRead'] ?? false,
      );
}

enum NotificationType {
  interview,
  reschedule,
  reached,
  general,
}
