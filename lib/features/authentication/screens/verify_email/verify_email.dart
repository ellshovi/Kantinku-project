import 'dart:async';
import 'package:canteen/common/widgets/loaders/loading_animations.dart';
import 'package:canteen/common/widgets/loaders/snackbars/custom_snackbar.dart';
import 'package:canteen/features/authentication/screens/auth/auth_screen.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/constants/image_strings.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../common/widgets/loaders/loaders.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String userType;
  final String email;

  const VerifyEmailScreen({
    super.key,
    required this.userType,
    required this.email,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  Timer? _timer;
  bool _isResending = false;
  bool _isChecking = false;
  int _resendCooldown = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    // Auto-check setiap 5 detik apakah email sudah diverifikasi
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _checkEmailVerified());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  /// Cek apakah email sudah diverifikasi
  Future<void> _checkEmailVerified() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await user.reload(); // refresh data dari Firebase
      if (user.emailVerified) {
        _timer?.cancel();
        await FirebaseAuth.instance.signOut();
        Get.offAll(() => AuthScreen(userType: widget.userType));
        CustomSnackbar.success(
          'Email berhasil diverifikasi',
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
    }
  }

  /// Cek manual saat user tekan tombol
  Future<void> _manualCheck() async {
    setState(() => _isChecking = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await user.reload();
      if (user.emailVerified) {
        _timer?.cancel();
        await FirebaseAuth.instance.signOut();
        Get.offAll(() => AuthScreen(userType: widget.userType));
      } else {
        CustomSnackbar.custom(
          title: 'Belum Terverifikasi',
          message: 'Email kamu belum diverifikasi.\nCek folder inbox atau spam ya!',
          backgroundColor: Colors.orangeAccent,
          icon: Icons.mark_email_unread_rounded,
          duration: const Duration(seconds: 3),
        );
      }
    }
    finally {
      setState(() => _isChecking = false);
    }
  }

  /// Kirim ulang email verifikasi
  Future<void> _resendEmail() async {
    if (_resendCooldown > 0) return;

    setState(() => _isResending = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      await user?.sendEmailVerification();

      CustomSnackbar.custom(
        title: 'Email Terkirim!',
        message: 'Email verifikasi sudah dikirim ulang ke ${widget.email}',
        backgroundColor: Colors.orangeAccent,
        icon: Icons.mark_email_unread_rounded,
      );

      // Cooldown 60 detik agar tidak spam
      setState(() => _resendCooldown = 60);
      _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_resendCooldown <= 0) {
          timer.cancel();
        } else {
          setState(() => _resendCooldown--);
        }
      });
    } catch (e) {
      Loaders.error('Gagal mengirim ulang email: $e');
    } finally {
      setState(() => _isResending = false);
    }
  }

  /// Buka aplikasi email
  Future<void> _openEmailApp() async {
    final Uri emailUri = Uri(scheme: 'mailto');
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      Loaders.info(
        'Buka aplikasi email kamu secara manual ya!',
        duration: const Duration(seconds: 3),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () async {
            _timer?.cancel();
            await FirebaseAuth.instance.signOut();
            Get.offAll(() => AuthScreen(userType: widget.userType));
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: TSizes.spaceBtwSections),

              // Ilustrasi
              Image.asset(
                TImages.verifyYourEmail,
                height: 200,
              ),
              const SizedBox(height: TSizes.spaceBtwSections),

              // Judul
              Text(
                'Verifikasi Emailmu!',
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: TSizes.spaceBtwItems),

              // Email yang dikirim
              Text(
                widget.email,
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                  color: TColors.primary,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: TSizes.spaceBtwItems),

              // Subtitle
              Text(
                'Kami sudah mengirim link verifikasi ke emailmu.\nBuka email dan klik link tersebut untuk melanjutkan.',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: TSizes.spaceBtwSections * 1.5),

              // Auto-checking indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: FoodLoadingAnimation(),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Menunggu verifikasi...',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: TSizes.spaceBtwSections),

              // Tombol buka email
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _openEmailApp,
                  icon: const Icon(Icons.email_outlined),
                  label: const Text('Buka Aplikasi Email'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwItems),

              // Tombol sudah verifikasi (manual check)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _isChecking ? null : _manualCheck,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isChecking
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: FoodLoadingAnimation(),
                  )
                      : const Text('Sudah Verifikasi? Cek Sekarang'),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwSections),

              // Kirim ulang
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Tidak menerima email?',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  GestureDetector(
                    onTap: _resendCooldown > 0 || _isResending ? null : _resendEmail,
                    child: Text(
                      _resendCooldown > 0
                          ? 'Kirim ulang (${_resendCooldown}s)'
                          : 'Kirim Ulang',
                      style: TextStyle(
                        color: _resendCooldown > 0
                            ? Colors.grey
                            : TColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}