import 'dart:convert';
import 'dart:developer';
import 'package:creator_shop_app/core/routes/app_routes.dart';
import 'package:creator_shop_app/services/notitifications/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'package:go_router/go_router.dart';


class FcmService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;
  static FirebaseMessaging get firebaseMessaging => _firebaseMessaging;

  @pragma('vm:entry-point')
  static Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) async {}

  static Future<void> init(GoRouter router) async {
    // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    await Firebase.initializeApp();
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) {
        log("User permisson");
      }
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      if (kDebugMode) {
        print("user provisional permisson");
      } else {
        if (kDebugMode) {
          print("user not accept permisson");
        }
      }
    }

    final token = await _firebaseMessaging.getToken();
    log("🔑 [FCM Token]: $token");
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final notification = message.notification;
      final title = notification!.title ?? '';
      final body = notification.body ?? '';
      final data = message.data;
      final id = data['id'];
      final route = data['route_name'] ?? data['route'];

      final payload = {"route_name": route, "id": id};
      await NotificationService.createNotification(
        title: title,
        body: body,
        payload: jsonEncode(payload),
      );
    });
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      final data = message.data;
      final id = data['id'];
      final route = data['route_name'] ?? data['route'];
      if (route != null && route.isNotEmpty) {
        goRouter.push(route, extra: {"id": id}); 
      }
    });
  }
}
