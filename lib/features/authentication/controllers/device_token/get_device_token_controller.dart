import 'package:canteen/common/widgets/loaders/snackbars/custom_snackbar.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';

class GetDeviceTokenController extends GetxController {
  String? deviceToken;
  final RxBool isLoading = false.obs;
  final RxBool isTokenReady = false.obs;

  @override
  void onInit() {
    super.onInit();
    getDeviceToken();
  }

  Future<void> getDeviceToken() async {
    try {
      isLoading.value = true;

      /// Request permission terlebih dahulu
      NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {

        /// Get token dengan timeout dan retry mechanism
        String? token = await _getTokenWithRetry();

        if (token != null && token.isNotEmpty) {
          deviceToken = token;
          isTokenReady.value = true;
          update();
        } else {
          isTokenReady.value = false;
        }
      } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
        String? token = await _getTokenWithRetry();
        if (token != null && token.isNotEmpty) {
          deviceToken = token;
          isTokenReady.value = true;
          update();
        }
      } else {
        isTokenReady.value = false;
      }
    } catch (e) {
      isTokenReady.value = false;
      CustomSnackbar.error(''
          'Gagal mendapatkan device token'
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Get token dengan retry mechanism
  Future<String?> _getTokenWithRetry({int maxRetries = 3}) async {
    for (int i = 0; i < maxRetries; i++) {
      try {
        String? token = await FirebaseMessaging.instance
            .getToken()
            .timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            return null;
          },
        );

        if (token != null && token.isNotEmpty) {
          return token;
        }

        /// Wait before retry
        if (i < maxRetries - 1) {
          await Future.delayed(Duration(seconds: 1 + i));
        }
      } catch (e) {
        if (i == maxRetries - 1) rethrow;
      }
    }
    return null;
  }

  /// Method untuk refresh token
  Future<void> refreshToken() async {
    deviceToken = null;
    isTokenReady.value = false;
    await getDeviceToken();
  }

  /// Method untuk update token (dipanggil saat token refresh)
  void updateToken(String newToken) {
    deviceToken = newToken;
    isTokenReady.value = true;
    update();
  }

  /// Method untuk wait sampai token ready
  Future<String> waitForToken({Duration timeout = const Duration(seconds: 15)}) async {
    final stopwatch = Stopwatch()..start();

    while (!isTokenReady.value && stopwatch.elapsed < timeout) {
      if (deviceToken != null && deviceToken!.isNotEmpty) {
        return deviceToken!;
      }
      await Future.delayed(const Duration(milliseconds: 500));
    }

    stopwatch.stop();

    if (deviceToken != null && deviceToken!.isNotEmpty) {
      return deviceToken!;
    } else {
      return '';
    }
  }
}