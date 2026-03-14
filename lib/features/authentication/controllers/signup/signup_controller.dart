import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../../../common/widgets/loaders/loaders.dart';
import '../../../../data/models/user_model.dart';

class SignUpController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// visibilitas password
  var isPasswordVisible = false.obs;

  /// define the user type
  final RxString userType = ''.obs;

  /// for saving email
  final Rx<String> savedEmail = ''.obs;

  /// variabel untuk menentukan apakah user adalah penjual
  final RxBool isSeller = false.obs;

  /// Metode untuk mengatur tipe pengguna
  void setUserType(String user) {
    userType.value = user;
    isSeller.value = (user == 'Penjual');
  }

  Future<UserCredential?> signUpWithEmailAndPassword(
      String userName,
      String? userShopName,
      String userEmail,
      String userPhoneNumber,
      String userPassword,
      String userConfirmPassword,
      String userDeviceToken,
      ) async {
    try {
      Loaders.show(message: 'Membuat akunmu...');

      /// Validasi password match
      if (userPassword != userConfirmPassword) {
        Loaders.hide();

        Loaders.error('Kata sandi tidak cocok\nPastikan kedua kata sandi sama ya');
        return null;
      }

      /// Cek apakah email sudah terdaftar di collection lain
      String oppositeCollection = userType.value == 'Penjual' ? 'pembeli' : 'penjual';
      QuerySnapshot emailCheck = await firestore
          .collection(oppositeCollection)
          .where('email', isEqualTo: userEmail)
          .limit(1)
          .get();

      if (emailCheck.docs.isNotEmpty) {
        Loaders.hide();
        String existingType = userType.value == 'Penjual' ? 'Pembeli' : 'Penjual';

        Loaders.error(
          'Email ini sudah terdaftar sebagai $existingType\nGunakan email lain ya',
          duration: const Duration(seconds: 4),
        );
        return null;
      }

      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: userEmail,
        password: userPassword,
      );

      /// send email verification
      await userCredential.user!.sendEmailVerification();

      UserModel userModel = UserModel(
        id: userCredential.user!.uid,
        fullName: userName,
        email: userEmail,
        profileImageUrl: '',
        deviceToken: userDeviceToken,
        shopName: isSeller.value ? (userShopName ?? '') : '', // only set for seller
        userType: userType == 'Penjual' ? UserType.penjual : UserType.pembeli,
        isSeller: isSeller.value, // ✅ Set sesuai userType
        isStanActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      String collectionName = userType.value == 'Penjual' ? 'penjual' : 'pembeli';

      await firestore
          .collection(collectionName)
          .doc(userCredential.user!.uid)
          .set(userModel.toMap());

      print("✅ User berhasil disimpan ke collection: $collectionName");

      Loaders.hide();

      return userCredential;

    } on FirebaseAuthException catch (e) {
      Loaders.hide();

      String errorMessage = 'Terjadi kesalahan';

      switch (e.code) {
        case 'email-already-in-use':
          errorMessage = 'Email sudah terdaftar\nGunakan email lain atau login';
          break;
        case 'weak-password':
          errorMessage = 'Kata sandi terlalu lemah\nGunakan min. 8 karakter dengan kombinasi huruf & angka';
          break;
        case 'invalid-email':
          errorMessage = 'Format email tidak valid\nCek lagi penulisannya ya';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Pendaftaran sedang tidak tersedia\nCoba lagi nanti';
          break;
        default:
          errorMessage = e.message ?? 'Terjadi kesalahan';
      }

      Loaders.error(errorMessage);

    } catch (e) {
      Loaders.hide();
      print("❌ Error during signup: $e");

      Loaders.error('Ups, ada yang salah 😅\nCoba lagi ya');
    }
    return null;
  }
}