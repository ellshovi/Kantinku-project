import 'dart:async';

import 'package:canteen/common/widgets/loaders/loaders.dart';
import 'package:canteen/features/authentication/controllers/signin/auth_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../data/models/user_model.dart';
import '../../../kantin/pembeli/screens/pembeli_home.dart';
import '../../../kantin/penjual/screens/penjual_home.dart';
import '../device_token/get_device_token_controller.dart';

class GoogleSignInController extends GetxController {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  @override
  void onInit() {
    super.onInit();
    _warmUpGoogleSignIn(); // ✅ warm up saat controller pertama kali dibuat
  }

  Future<void> signInWithGoogle() async {
    final AuthController authController = Get.find<AuthController>();

    try {
      if (authController.userType.value.isEmpty) {
        Loaders.error('Silakan pilih tipe user terlebih dahulu.');
        return;
      }

      final GoogleSignInAccount? googleSignInAccount = await _googleSignIn.signIn();
      if (googleSignInAccount == null) return; // user cancel

      if (googleSignInAccount == null) {
        Loaders.hide();
        return;
      }

      Loaders.show(message: 'Menghubungkan dengan Google...');

      final GoogleSignInAuthentication googleAuth =
      await googleSignInAccount.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
      await _firebaseAuth.signInWithCredential(credential);
      final User? user = userCredential.user;
      if (user == null) return;

      final String userType = authController.userType.value;
      String collectionName = userType == 'Penjual' ? 'penjual' : 'pembeli';
      String oppositeCollection = userType == 'Penjual' ? 'pembeli' : 'penjual';

      try {
        final docs = await Future.wait([
          FirebaseFirestore.instance
              .collection(collectionName)
              .doc(user.uid)
              .get(),
          FirebaseFirestore.instance
              .collection(oppositeCollection)
              .doc(user.uid)
              .get(),
        ]).timeout(const Duration(seconds: 5));

        final DocumentSnapshot currentDoc = docs[0];
        final DocumentSnapshot oppositeDoc = docs[1];

        if (oppositeDoc.exists) {
          String existingType = userType == 'Penjual' ? 'Pembeli' : 'Penjual';
          Loaders.error(
            'Akun ini sudah terdaftar sebagai $existingType. Silakan pilih tipe user yang sesuai.',
            duration: const Duration(seconds: 5),
          );
          await _firebaseAuth.signOut();
          await _googleSignIn.signOut();
          return;
        }

       if (currentDoc.exists) {
          await authController.saveUserType(userType);
          Loaders.success(
            userType == 'Penjual'
                ? 'Semangat jualan!'
                : 'Selamat datang kembali!',
          );
          if (userType == 'Penjual') {
            Get.offAll(() => const SellerNavigationScreen());
          } else {
            Get.offAll(() => const BuyerNavigationScreen());
          }
          return;
        }

       String deviceToken = await _getDeviceTokenSafely();

       UserModel userModel = UserModel(
          id: user.uid,
          fullName: user.displayName ?? 'User',
          email: user.email ?? '',
          profileImageUrl: user.photoURL ?? '',
          deviceToken: deviceToken,
          shopName: userType == 'Penjual' ? 'Nama Stan' : '',
          userType: userType == 'Penjual' ? UserType.penjual : UserType.pembeli,
          isSeller: userType == 'Penjual',
          isStanActive: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

       await FirebaseFirestore.instance
            .collection(collectionName)
            .doc(user.uid)
            .set(userModel.toMap())
            .timeout(const Duration(seconds: 7));

       await authController.saveUserType(userType);

       Loaders.success(
         userType == 'Penjual'
             ? 'Akun penjual berhasil dibuat!'
             : 'Akun pembeli berhasil dibuat!',
       );

       if (userType == 'Penjual') {
         Get.offAll(() => const SellerNavigationScreen());
       } else {
         Get.offAll(() => const BuyerNavigationScreen());
       }
      } on TimeoutException {
        Loaders.error(
          'Koneksi ke server lambat. Coba lagi ya!',
          duration: const Duration(seconds: 4),
        );
        await _firebaseAuth.signOut();
        await _googleSignIn.signOut();
      }
    } catch (e) {
      Loaders.error(
        'Sign in dengan Google gagal. Coba lagi ya!',
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Helper method untuk mendapatkan device token dengan aman
  Future<String> _getDeviceTokenSafely() async {
    try {
      if (!Get.isRegistered<GetDeviceTokenController>()) {
        Get.put(GetDeviceTokenController(), permanent: true);
      }
      final tokenController = Get.find<GetDeviceTokenController>();
      return tokenController.deviceToken ?? '';
    } catch (e) {
      return '';
    }
  }

  /// Warm up Google Sign In agar popup muncul lebih cepat
  Future<void> _warmUpGoogleSignIn() async {
    try {
      await _googleSignIn.signInSilently();
    } catch (_) {
    }
  }
}