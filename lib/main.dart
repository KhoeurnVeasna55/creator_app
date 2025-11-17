import 'dart:developer';
import 'package:creator_shop_app/core/routes/app_routes.dart';
import 'package:creator_shop_app/my_app.dart';
import 'package:creator_shop_app/services/local_storage.dart/storage_service.dart';
import 'package:creator_shop_app/services/notitifications/fcm_service.dart';
import 'package:creator_shop_app/services/notitifications/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  await FcmService.init(goRouter);
  await StorageService.init();
  await dotenv.load(fileName: ".env");
  final initialMessage = await FcmService.firebaseMessaging.getInitialMessage();
  if (initialMessage != null) {
    final data = initialMessage.data;
    final route = data['route'] ?? data['route_name'];
    final id = data['id'];
    if (route != null && route.isNotEmpty) {
      pendingNotificationRoute = route;
      log(" App launched from terminated notification: $route (id=$id)");
    }
  }

  runApp(ProviderScope(child: MyApp()));
}
