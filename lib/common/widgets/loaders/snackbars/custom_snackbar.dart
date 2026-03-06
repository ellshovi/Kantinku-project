import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:canteen/utils/constants/colors.dart';

import '../loading_dialog.dart';

/// Custom Snackbar dengan styling yang konsisten
class CustomSnackbar {

  // ==================== PRIVATE HELPER ====================

  static void _show({
    required String title,
    required String message,
    required Color backgroundColor,
    required IconData icon,
    Duration? duration,
  }) {
    // Auto hide loading dialog jika sedang showing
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

  // ==================== SUCCESS ====================

  /// Show success snackbar
  ///
  /// Example:
  /// ```dart
  /// CustomSnackbar.success('Data berhasil disimpan!');
  /// ```
  static void success(String message, {Duration? duration}) {
    _show(
      title: 'Berhasil! ✅',
      message: message,
      backgroundColor: TColors.success.withOpacity(0.9),
      icon: Icons.check_circle,
      duration: duration ?? const Duration(seconds: 2),
    );
  }

  // ==================== ERROR ====================

  /// Show error snackbar
  ///
  /// Example:
  /// ```dart
  /// CustomSnackbar.error('Gagal menyimpan data');
  /// ```
  static void error(String message, {Duration? duration}) {
    _show(
      title: 'Ups! ❌',
      message: message,
      backgroundColor: TColors.error.withOpacity(0.9),
      icon: Icons.error,
      duration: duration ?? const Duration(seconds: 3),
    );
  }

  // ==================== INFO ====================

  /// Show info snackbar
  ///
  /// Example:
  /// ```dart
  /// CustomSnackbar.info('Fitur akan segera hadir');
  /// ```
  static void info(String message, {Duration? duration}) {
    _show(
      title: 'Info ℹ️',
      message: message,
      backgroundColor: TColors.info.withOpacity(0.9),
      icon: Icons.info,
      duration: duration ?? const Duration(seconds: 2),
    );
  }

  // ==================== WARNING ====================

  /// Show warning snackbar
  ///
  /// Example:
  /// ```dart
  /// CustomSnackbar.warning('Stok hampir habis');
  /// ```
  static void warning(String message, {Duration? duration}) {
    _show(
      title: 'Perhatian! ⚠️',
      message: message,
      backgroundColor: TColors.warning.withOpacity(0.9),
      icon: Icons.warning,
      duration: duration ?? const Duration(seconds: 2),
    );
  }

  // ==================== CUSTOM ====================

  /// Show custom snackbar dengan custom title, color, dan icon
  ///
  /// Example:
  /// ```dart
  /// CustomSnackbar.custom(
  ///   title: 'Custom Title',
  ///   message: 'Custom message',
  ///   backgroundColor: Colors.purple,
  ///   icon: Icons.star,
  /// );
  /// ```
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