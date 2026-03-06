import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:canteen/utils/constants/colors.dart';

class LoadingAnimations {
  static bool _isShowing = false;

  /// Show loading dengan animasi custom
  static void show({String? status}) {
    if (_isShowing) return;

    _isShowing = true;
    Get.dialog(
      PopScope(
        canPop: false,
        child: Material(
          color: Colors.black.withOpacity(0.5),
          child: Center(
            child: Container(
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
                  if (status != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      status,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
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

  /// Dismiss loading
  static void dismiss() {
    if (_isShowing) {
      _isShowing = false;
      Get.back();
    }
  }

  /// Show success message dengan animasi
  static void showSuccess(String message, {Duration? duration}) {
    dismiss();
    Get.snackbar(
      'Berhasil!',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: TColors.success.withOpacity(0.9),
      colorText: Colors.white,
      duration: duration ?? const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.check_circle, color: Colors.white, size: 28),
      shouldIconPulse: true,
    );
  }

  /// Show error message
  static void showError(String message, {Duration? duration}) {
    dismiss();
    Get.snackbar(
      'Ups!',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: TColors.error.withOpacity(0.9),
      colorText: Colors.white,
      duration: duration ?? const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.error, color: Colors.white, size: 28),
      shouldIconPulse: true,
    );
  }

  /// Show info message
  static void showInfo(String message, {Duration? duration}) {
    dismiss();
    Get.snackbar(
      'Info ℹ️',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: TColors.info.withOpacity(0.9),
      colorText: Colors.white,
      duration: duration ?? const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.info, color: Colors.white, size: 28),
      shouldIconPulse: true,
    );
  }

  /// Show warning message
  static void showWarning(String message, {Duration? duration}) {
    dismiss();
    Get.snackbar(
      'Perhatian! ⚠️',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: TColors.warning.withOpacity(0.9),
      colorText: Colors.white,
      duration: duration ?? const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.warning, color: Colors.white, size: 28),
      shouldIconPulse: true,
    );
  }
}

/// Custom Food Loading Animation
/// Animasi rotating icon dengan pulse effect
class FoodLoadingAnimation extends StatefulWidget {
  const FoodLoadingAnimation({super.key});

  @override
  State<FoodLoadingAnimation> createState() => _FoodLoadingAnimationState();
}

class _FoodLoadingAnimationState extends State<FoodLoadingAnimation>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late Animation<double> _rotationAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Rotation animation
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();

    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 2 * 3.14159,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.linear,
    ));

    // Pulse animation
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(
      begin: 0.9,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_rotationController, _pulseController]),
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value,
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    TColors.primary,
                    TColors.primary.withOpacity(0.6),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: TColors.primary.withOpacity(0.3),
                    blurRadius: 15,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: const Icon(
                Icons.restaurant_menu,
                size: 35,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Alternative: Bouncing Dots Loading (Lebih Simple)
class BouncingDotsLoading extends StatefulWidget {
  final Color? color;

  const BouncingDotsLoading({super.key, this.color});

  @override
  State<BouncingDotsLoading> createState() => _BouncingDotsLoadingState();
}

class _BouncingDotsLoadingState extends State<BouncingDotsLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final delay = index * 0.2;
            final value = (_controller.value - delay).clamp(0.0, 1.0);

            // Cubic ease out bounce
            final bounce = value < 0.5
                ? 4 * value * value * value
                : 1 - 4 * (1 - value) * (1 - value) * (1 - value);

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: Transform.translate(
                offset: Offset(0, -20 * bounce),
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color ?? TColors.primary,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

/// Spinning Circle Loading (Alternative Simple)
class SpinningCircleLoading extends StatefulWidget {
  final Color? color;

  const SpinningCircleLoading({super.key, this.color});

  @override
  State<SpinningCircleLoading> createState() => _SpinningCircleLoadingState();
}

class _SpinningCircleLoadingState extends State<SpinningCircleLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: _controller.value * 2 * 3.14159,
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: widget.color ?? TColors.primary,
                width: 4,
              ),
              gradient: SweepGradient(
                colors: [
                  widget.color ?? TColors.primary,
                  (widget.color ?? TColors.primary).withOpacity(0.1),
                ],
                stops: const [0.0, 1.0],
              ),
            ),
          ),
        );
      },
    );
  }
}