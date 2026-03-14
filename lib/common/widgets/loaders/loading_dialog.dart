import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'loading_animations.dart';

// Snackbar / notifikasi ada di [CustomSnackbar].
// Gunakan [Loaders] sebagai unified API agar tidak perlu import file ini langsung.
// =============================================================================

class LoadingDialog {
  static bool _isShowing = false;

  /// Apakah loading dialog sedang ditampilkan
  static bool get isShowing => _isShowing;

  /// Tampilkan loading dialog dengan animasi [FoodLoadingAnimation].
  ///
  /// Parameter opsional [message] ditampilkan di bawah animasi.
  ///
  /// ```dart
  /// LoadingDialog.show(message: 'Menyimpan data...');
  /// ```
  static void show({String? message}) {
    if (_isShowing) {
      debugPrint('⚠️ LoadingDialog: already showing, skip.');
      return;
    }

    _isShowing = true;

    Get.dialog(
      PopScope(
        canPop: false,
        child: Material(
          color: Colors.black.withOpacity(0.5),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 300, minWidth: 200),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const FoodLoadingAnimation(),
                  if (message != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      message,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
      barrierColor: Colors.transparent,
    );
  }

  /// Sembunyikan loading dialog.
  static void hide() {
    if (!_isShowing) {
      debugPrint('⚠️ LoadingDialog: nothing to hide.');
      return;
    }
    _close();
  }

  /// Paksa sembunyikan tanpa mengecek state — gunakan sebagai fallback.
  static void forceHide() => _close();

  // ---------------------------------------------------------------------------

  static void _close() {
    _isShowing = false;
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }
}