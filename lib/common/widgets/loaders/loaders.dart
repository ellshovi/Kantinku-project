import 'package:canteen/common/widgets/loaders/snackbars/custom_snackbar.dart';

import 'loading_dialog.dart';

/// Main Loaders API
/// Unified interface untuk loading dialog dan snackbars
/// 
/// Usage:
/// ```dart
/// // Show loading
/// Loaders.show(message: 'Memproses...');
/// 
/// // Hide loading
/// Loaders.hide();
/// 
/// // Show success
/// Loaders.success('Data berhasil disimpan!');
/// 
/// // Show error
/// Loaders.error('Gagal menyimpan data');
/// ```
class Loaders {

  // ==================== LOADING DIALOG ====================

  /// Show loading dialog dengan animasi custom
  static void show({String? message}) {
    LoadingDialog.show(message: message);
  }

  /// Hide loading dialog
  static void hide() {
    LoadingDialog.hide();
  }

  /// Check if loading is currently showing
  static bool get isShowing => LoadingDialog.isShowing;

  // ==================== SNACKBARS ====================

  /// Show success snackbar
  static void success(String message, {Duration? duration}) {
    CustomSnackbar.success(message, duration: duration);
  }

  /// Show error snackbar
  static void error(String message, {Duration? duration}) {
    CustomSnackbar.error(message, duration: duration);
  }

  /// Show info snackbar
  static void info(String message, {Duration? duration}) {
    CustomSnackbar.info(message, duration: duration);
  }

  /// Show warning snackbar
  static void warning(String message, {Duration? duration}) {
    CustomSnackbar.warning(message, duration: duration);
  }

  // ==================== CONVENIENCE METHODS ====================

  /// Show loading, execute async task, then show result
  /// Automatically handles loading, success, and error states
  static Future<T?> execute<T>({
    required Future<T> Function() task,
    String? loadingMessage,
    String? successMessage,
    String? errorMessage,
    bool showSuccessMessage = true,
  }) async {
    try {
      // Show loading
      show(message: loadingMessage);

      // Execute task
      final result = await task();

      // Hide loading
      hide();

      // Show success message if needed
      if (showSuccessMessage && successMessage != null) {
        success(successMessage);
      }

      return result;
    } catch (e) {
      // Hide loading
      hide();

      // Show error
      error(errorMessage ?? 'Terjadi kesalahan: ${e.toString()}');

      return null;
    }
  }
}