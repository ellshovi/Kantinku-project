import 'package:canteen/common/widgets/loaders/snackbars/custom_snackbar.dart';

import 'loading_dialog.dart';

// Arsitektur:
//   Loaders            ← unified API (file ini)
//   ├── LoadingDialog  ← show/hide overlay dialog
//   ├── CustomSnackbar ← success / error / info / warning / custom
//   └── loading_animations.dart ← pure widget, tidak perlu di-import manual
//
// Contoh pemakaian:
// ```dart
// // Tampilkan loading
// Loaders.show(message: 'Memproses pesanan...');
//
// // Sembunyikan loading
// Loaders.hide();
//
// // Notifikasi hasil
// Loaders.success('Pesanan berhasil dikirim!');
// Loaders.error('Gagal terhubung ke server');
// Loaders.info('Fitur ini akan segera hadir');
// Loaders.warning('Stok hampir habis');
//
// // Jalankan task async dengan loading otomatis
// await Loaders.execute(
//   task: () => repository.saveOrder(order),
//   loadingMessage: 'Menyimpan pesanan...',
//   successMessage: 'Pesanan tersimpan!',
// );
//

class Loaders {
  static void show({String? message}) {
    LoadingDialog.show(message: message);
  }

  static void hide() {
    LoadingDialog.hide();
  }

  /// Check if loading is currently showing
  static bool get isShowing => LoadingDialog.isShowing;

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

  /// Jalankan [task] async dengan loading otomatis.
  /// Loading ditampilkan saat task berjalan dan disembunyikan setelah selesai.
  /// Jika task berhasil, tampilkan [successMessage] (opsional).
  /// Jika task gagal, tampilkan [errorMessage] atau pesan error default.
  ///
  /// ```dart
  /// final result = await Loaders.execute(
  ///   task: () => authRepository.loginWithGoogle(),
  ///   loadingMessage: 'Masuk dengan Google...',
  ///   successMessage: 'Selamat datang!',
  /// );
  /// `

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
      show(message: loadingMessage);
      final result = await task();
      hide();

      /// Show success message if needed
      if (showSuccessMessage && successMessage != null) {
        success(successMessage);
      }

      return result;
    } catch (e) {
      hide();

      /// Show error
      error(errorMessage ?? 'Terjadi kesalahan: ${e.toString()}');

      return null;
    }
  }
}