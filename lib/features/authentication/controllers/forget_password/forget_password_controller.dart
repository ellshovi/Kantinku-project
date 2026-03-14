import 'package:canteen/features/authentication/controllers/signin/auth_controller.dart';
import 'package:canteen/features/authentication/screens/auth/auth_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/loaders/loaders.dart';

class ForgetPasswordController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final AuthController authController = Get.put(AuthController());

  /// visibilitas password
  var isPasswordVisible = false.obs;

  /// define the user type
  final RxString userType = ''.obs;

  /// for saving email
  final Rx<String> savedEmail = ''.obs;

  Future<void> forgetPassword(String userEmail) async {
    try {
      Loaders.show(message: 'Mengirim email reset...');

      await _auth.sendPasswordResetEmail(email: userEmail);
      Loaders.hide();

      Loaders.success(
        'Email reset kata sandi berhasil dikirim! \nCek inbox atau folder spam ya',
        duration: const Duration(seconds: 4),
      );

      Get.offAll(() => AuthScreen(userType: authController.userType.value));

    } on FirebaseAuthException catch (e) {
      Loaders.hide();

      String errorMessage = 'Gagal mengirim email reset';

      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'Email tidak terdaftar\nCek lagi emailmu ya';
          break;
        case 'invalid-email':
          errorMessage = 'Format email tidak valid';
          break;
        case 'too-many-requests':
          errorMessage = 'Terlalu banyak percobaan\nCoba lagi dalam beberapa menit';
          break;
        default:
          errorMessage = e.message ?? 'Terjadi kesalahan';
      }

      Loaders.error(errorMessage);
    }
    return;
  }
}