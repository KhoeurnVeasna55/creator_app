import 'dart:convert';
import 'dart:developer';

import 'package:creator_shop_app/core/routes/app_routes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(
  NotificationResponse message,
) async {}

class NotificationService {
  static String? _initPayload;

  static getInitNotificationPayload() {
    final patlaod = _initPayload;
    _initPayload = null;
    return patlaod;
  }

  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static Future<void> init() async {
    try {
      //requestAlertPermission for and
      final AndroidInitializationSettings androidInitSettings =
          AndroidInitializationSettings("@mipmap/ic_launcher");

      //requestAlertPermission for ios
      final DarwinInitializationSettings iosInitSetting =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestSoundPermission: true,
            requestBadgePermission: true,
          );
      final InitializationSettings initializationSettings =
          InitializationSettings(
            iOS: iosInitSetting,
            android: androidInitSettings,
          );

      await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveBackgroundNotificationResponse:
            _firebaseMessagingBackgroundHandler,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final payload =
              jsonDecode(response.payload ?? "") as Map<String, dynamic>;
          final id = payload['id'];

          if (response.payload!.isNotEmpty) {
            goRouter.push(payload['route_name'], extra: {"id": id});
          }
        },
      );
      final onLanuchDetail = await _notificationsPlugin
          .getNotificationAppLaunchDetails();
      if (onLanuchDetail?.didNotificationLaunchApp ?? false) {
        final resp = onLanuchDetail!.notificationResponse;
        final payload = resp!.payload;

        if (payload != null) {
          _initPayload = payload;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error Init: $e");
      }
    }
  }

  static Future<void> createNotification({
    required String title,
    required String body,
    required String payload,
  }) async {
    try {
      const AndroidNotificationDetails
      androidDetails = AndroidNotificationDetails(
        'high_importance_channel',
        'High Importance Notifications',
        channelDescription: 'Used for important notifications',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000, 
        title,
        body,
        notificationDetails,
        payload: payload,
      );

      log(" Local notification shown: $title -> $payload");
    } catch (e) {
      log(' Error creating notification: $e');
    }
  }
}
