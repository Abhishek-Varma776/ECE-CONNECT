import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);
  }

  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'vgnt_ece_connect',
      'VGNT ECE Connect',
      channelDescription: 'Notifications for VGNT ECE Connect app',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      details,
      payload: payload,
    );
  }

  Future<void> showJobAlert(String jobTitle, String company) async {
    await showNotification(
      title: 'New Job Opportunity',
      body: '$jobTitle at $company',
      payload: 'job_alert',
    );
  }

  Future<void> showChatMessage(String senderName, String message) async {
    await showNotification(
      title: 'New Message from $senderName',
      body: message,
      payload: 'chat_message',
    );
  }

  Future<void> showAchievementUpdate(String achievementTitle) async {
    await showNotification(
      title: 'New Achievement',
      body: 'Congratulations! You earned: $achievementTitle',
      payload: 'achievement_update',
    );
  }

  Future<void> showGeneralNotification(String title, String message) async {
    await showNotification(
      title: title,
      body: message,
      payload: 'general',
    );
  }

  // Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notifications_enabled') ?? true;
  }

  // Enable/disable notifications
  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
  }

  // Show notification settings dialog
  void showNotificationSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notification Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Enable Notifications'),
              subtitle: const Text('Receive push notifications'),
              trailing: FutureBuilder<bool>(
                future: areNotificationsEnabled(),
                builder: (context, snapshot) {
                  return Switch(
                    value: snapshot.data ?? true,
                    onChanged: (value) async {
                      await setNotificationsEnabled(value);
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              value ? 'Notifications enabled' : 'Notifications disabled'
                            ),
                          ),
                        );
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
} 