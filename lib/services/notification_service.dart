import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// Initialize local notifications and FCM listeners (call from main before runApp)
  Future<void> init() async {
    // Local plugin init
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();

    // Use named 'settings' parameter as required by the plugin version in pubspec
    await _plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tapped logic here if needed
        debugPrint('Notification tapped with payload: ${response.payload}');
      },
    );

    // FCM permissions and token
    await _messaging.requestPermission();
    String? token = await _messaging.getToken();
    debugPrint('FCM Token: $token');

    // If the user is signed in, save token to their user document so Cloud Functions
    // can deliver notifications to the correct device tokens.
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null && token != null && token.isNotEmpty) {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'fcmToken': token,
          'lastTokenUpdated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Failed to save FCM token: $e');
    }

    // Listen for token refresh and keep Firestore updated
    _messaging.onTokenRefresh.listen((newToken) async {
      try {
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null && newToken.isNotEmpty) {
          await FirebaseFirestore.instance.collection('users').doc(uid).set({
            'fcmToken': newToken,
            'lastTokenUpdated': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      } catch (e) {
        debugPrint('Failed to update refreshed token: $e');
      }
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Foreground message: ${message.notification?.title}');
      final title = message.notification?.title ?? 'New Notification';
      final body = message.notification?.body ?? '';
      try {
        showOrderPlaced(title: title, body: body);
      } catch (e) {
        debugPrint('Error showing notification: $e');
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Notification clicked');
    });
  }

  Future<void> showOrderPlaced({required String title, required String body, String? payload}) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'orders_channel',
        'Orders',
        channelDescription: 'Notifications about orders',
        importance: Importance.max,
        priority: Priority.high,
      );

      const iosDetails = DarwinNotificationDetails();

      final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(android: androidDetails, iOS: iosDetails),
        payload: payload,
      );
      
      debugPrint('Order notification shown successfully');
    } catch (e) {
      debugPrint('Error showing order notification: $e');
      rethrow;
    }
  }

  Future<String?> getToken() async {
    return await _messaging.getToken();
  }
}
