import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:canteen/utils/constants/colors.dart';
import '../loading_dialog.dart';

// Otomatis menyembunyikan [LoadingDialog] sebelum menampilkan snackbar
// Gunakan [Loaders] sebagai unified API agar tidak perlu import file ini langsung.
// =============================================================================

class CustomSnackbar {
  static void _show({
    required String title,
    required String message,
    required Color backgroundColor,
    required IconData icon,
    Duration? duration,
  }) {
    if (LoadingDialog.isShowing) {
      LoadingDialog.hide();
    }

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      duration: duration ?? const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: Icon(icon, color: Colors.white, size: 28),
      shouldIconPulse: true,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
    );
  }

  static void success(String message, {Duration? duration}) {
    _show(
      title: 'Berhasil! ✅',
      message: message,
      backgroundColor: TColors.success.withOpacity(0.9),
      icon: Icons.check_circle,
      duration: duration ?? const Duration(seconds: 2),
    );
  }

  static void error(String message, {Duration? duration}) {
    _show(
      title: 'Ups! ❌',
      message: message,
      backgroundColor: TColors.error.withOpacity(0.9),
      icon: Icons.error,
      duration: duration ?? const Duration(seconds: 3),
    );
  }

  static void info(String message, {Duration? duration}) {
    _show(
      title: 'Info ℹ️',
      message: message,
      backgroundColor: TColors.info.withOpacity(0.9),
      icon: Icons.info,
      duration: duration ?? const Duration(seconds: 2),
    );
  }

  static void warning(String message, {Duration? duration}) {
    _show(
      title: 'Perhatian! ⚠️',
      message: message,
      backgroundColor: TColors.warning.withOpacity(0.9),
      icon: Icons.warning,
      duration: duration ?? const Duration(seconds: 2),
    );
  }

  /// CustomSnackbar.custom(
  ///   title: 'Pesanan Diterima',
  ///   message: 'Makananmu sedang diproses',
  ///   backgroundColor: Colors.purple,
  ///   icon: Icons.restaurant,
  /// );
  static void custom({
    required String title,
    required String message,
    required Color backgroundColor,
    required IconData icon,
    Duration? duration,
  }) {
    _show(
      title: title,
      message: message,
      backgroundColor: backgroundColor,
      icon: icon,
      duration: duration,
    );
  }
}