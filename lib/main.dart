import 'package:canteen/features/authentication/controllers/device_token/get_device_token_controller.dart';
import 'package:canteen/firebase_options.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app.dart';
import 'data/services/permission_services.dart';

/// Handler untuk background message
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

void main() async {
  /// Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseAppCheck.instance.activate();
  await _setupFirebaseMessaging();
  await PermissionService.requestAllPermissions();

  runApp(const App());
}

/// Setup Firebase Cloud Messaging
Future<void> _setupFirebaseMessaging() async {
  try {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Request permission untuk iOS
    NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
    } else {
    }

    // Get initial token
    String? token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
    } else {
    }

    // ✅ Listen to token refresh
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      // Update token in controller if needed
      if (Get.isRegistered<GetDeviceTokenController>()) {
        final controller = Get.find<GetDeviceTokenController>();
        controller.updateToken(newToken);
      }
    });

    /// Listen to foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    });

    /// Handle notification tap when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    });

  } catch (e) {
  }
}