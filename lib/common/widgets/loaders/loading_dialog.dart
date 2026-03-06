import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'loading_animations.dart';

/// Loading Dialog dengan custom animation
class LoadingDialog {
  static bool _isShowing = false;

  /// Check if loading dialog is currently showing
  static bool get isShowing => _isShowing;

  /// Show loading dialog dengan animasi custom
  ///
  /// Parameters:
  /// - [message]: Optional message to display below the animation
  ///
  /// Example:
  /// ```dart
  /// LoadingDialog.show(message: 'Menyimpan data...');
  /// ```
  static void show({String? message}) {
    if (_isShowing) {
      debugPrint('⚠️ Loading dialog is already showing');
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
              constraints: const BoxConstraints(
                maxWidth: 300,
                minWidth: 200,
              ),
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
                  // Custom Food Loading Animation
                  const FoodLoadingAnimation(),

                  // Message (optional)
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

  /// Hide/dismiss loading dialog
  static void hide() {
    if (!_isShowing) {
      debugPrint('⚠️ No loading dialog to hide');
      return;
    }

    _isShowing = false;

    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }

  /// Force hide - use when you're not sure if dialog is showing
  static void forceHide() {
    _isShowing = false;

    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }
}