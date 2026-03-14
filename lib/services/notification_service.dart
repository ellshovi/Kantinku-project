import 'package:canteen/features/authentication/controllers/signin/auth_controller.dart';
import 'package:canteen/features/kantin/pembeli/screens/notifications/notifications_page_buyer.dart';
import 'package:canteen/features/kantin/penjual/screens/notifications/notifications_page_seller.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'dart:convert';

import '../data/repositories/user_repository.dart';

class NotificationService extends GetxController {
  static NotificationService get instance => Get.find();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();
  final AuthController authController = Get.find<AuthController>();

  String? _deviceToken;
  String? get deviceToken => _deviceToken;

  @override
  void onInit() {
    super.onInit();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    await _fcm.requestPermission(alert: true, badge: true, sound: true);

    _deviceToken = await _fcm.getToken();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      _handleBackgroundMessage(initialMessage);
    }
  }

  /// Simpan FCM token ke Firestore setelah login
  Future<void> saveTokenToFirestore(String userId) async {
    final token = await _fcm.getToken();
    if (token == null) return;

    final userRepo = UserRepository.instance;
    final user = await userRepo.getUserById(userId);
    if (user == null) return;

    await userRepo.updateUser(
      user.copyWith(deviceToken: token),
    );
  }

  void _handleForegroundMessage(RemoteMessage message) {
    _showLocalNotification(message);
  }

  Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    final data     = message.data;
    final type     = data['type'] as String?;
    final userType = data['userType'] as String?;

    switch (type) {
      case 'new_order':
      case 'order_status':
        if (userType == 'penjual') {
          Get.to(() => const NotificationsPageSeller());
        } else {
          Get.to(() => const NotificationsPageBuyer());
        }
        break;

      default:
        Get.to(() => const NotificationsPageBuyer());
    }
  }

  void _onNotificationTapped(NotificationResponse response) async {
    if (response.payload == null) return;

    try {
      final data     = jsonDecode(response.payload!) as Map<String, dynamic>;
      final type     = data['type'] as String?;
      final userType = data['userType'] as String?;

      switch (type) {
        case 'new_order':
        case 'order_status':
          if (userType == 'penjual') {
            Get.to(() => const NotificationsPageSeller());
          } else {
            Get.to(() => const NotificationsPageBuyer());
          }
          break;

        default:
          Get.to(() => const NotificationsPageBuyer());
      }
    } catch (e) {
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'order_channel',
      'Notifikasi Kantinku',
      channelDescription: 'Notifikasi pesanan di Kantinku',
      importance: Importance.high,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('default'),
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title,
      message.notification?.body,
      details,
      payload: jsonEncode(message.data), // data dari Cloud Function
    );
  }
}