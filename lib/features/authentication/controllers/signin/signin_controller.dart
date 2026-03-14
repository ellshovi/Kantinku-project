import 'package:canteen/common/widgets/loaders/loaders.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// visibilitas password
  var isPasswordVisible = false.obs;

  /// define the user type
  final RxString userType = ''.obs;

  /// for saving email
  final Rx<String> savedEmail = ''.obs;

  // ✅ Method untuk set userType
  void setUserType(String type) {
    userType.value = type;
    print("SignInController userType set to: $type");
  }

  Future<UserCredential?> signInMethod(
      String userNameOrEmail,
      String userPassword,
      ) async {
    try {
      Loaders.show(message: 'Memverifikasi akun...');

      /// Pilih koleksi berdasar userType (HURUF KECIL SEMUA)
      String collectionName = userType.value == 'Penjual' ? 'penjual' : 'pembeli';
      String oppositeCollection = userType.value == 'Penjual' ? 'pembeli' : 'penjual';

      print("Looking for user in collection: $collectionName");
      print("Current userType: ${userType.value}");
      print("Searching for: $userNameOrEmail");

      String userEmail;

      /// Cek apakah input adalah email atau username
      if (userNameOrEmail.contains('@')) {
        /// Input adalah email
        userEmail = userNameOrEmail;
        print("Input detected as email");

        /// CEK APAKAH EMAIL ADA DI COLLECTION YANG SALAH
        QuerySnapshot oppositeCheck = await firestore
            .collection(oppositeCollection)
            .where('email', isEqualTo: userEmail)
            .limit(1)
            .get();

        if (oppositeCheck.docs.isNotEmpty) {
          Loaders.hide();
          String usrType = userType.value == 'Penjual' ? 'Pembeli' : 'Penjual';
          Loaders.error(
            'Email ini terdaftar sebagai $usrType\nGunakan email lain ya.',
            duration: const Duration(seconds: 4),
          );
          return null;
        }

      } else {
        /// Input adalah username, cari email di Firestore
        print("Input detected as username, searching in Firestore...");

        QuerySnapshot userSnapshot = await firestore
            .collection(collectionName)
            .where('username', isEqualTo: userNameOrEmail)
            .limit(1)
            .get();

        if (userSnapshot.docs.isEmpty) {
          Loaders.hide();
          Loaders.error(
              'Username tidak ditemukan\nCek lagi atau daftar dulu ya.'
          );
          return null;
        }

        userEmail = userSnapshot.docs[0]['email'];
        print("Found email: $userEmail");
      }

      /// Sign in dengan email dan password
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: userEmail,
        password: userPassword,
      );

      /// VERIFIKASI LAGI SETELAH LOGIN
      DocumentSnapshot verifyDoc = await firestore
          .collection(collectionName)
          .doc(userCredential.user!.uid)
          .get();

      if (!verifyDoc.exists) {
        /// User login berhasil tapi tidak ada di collection yang benar
        await _auth.signOut();
        Loaders.hide();

        String correctType = userType.value == 'Penjual' ? 'Pembeli' : 'Penjual';
        Loaders.error(
          'Akun ini terdaftar sebagai $correctType\nGunakan email yang lain',
          duration: const Duration(seconds: 4),
        );
        return null;
      }

      if (!userCredential.user!.emailVerified) {
        await _auth.signOut();
        Loaders.hide();
        Loaders.error(
          'Email belum diverifikasi...',
          duration: const Duration(seconds: 4),
        );
        return null;
      }

      print("✅ Sign in successful for user: ${userCredential.user?.uid}");

      Loaders.hide();
      return userCredential;

    } on FirebaseAuthException catch (e) {
      Loaders.hide();

      String errorMessage = 'Login gagal';

      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'User tidak ditemukan\nCek lagi atau daftar dulu ya.';
          break;
        case 'wrong-password':
          errorMessage = 'Kata sandi salah\nCoba ingat-ingat lagi atau reset?';
          break;
        case 'invalid-email':
          errorMessage = 'Format email tidak valid\nCek lagi penulisannya.';
          break;
        case 'user-disabled':
          errorMessage = 'Akun dinonaktifkan\nHubungi admin untuk info lebih lanjut.';
          break;
        case 'too-many-requests':
          errorMessage = 'Terlalu banyak percobaan\nCoba lagi dalam beberapa menit ya.';
          break;
        case 'invalid-credential':
          errorMessage = 'Email atau kata sandi salah\nCek lagi ya.';
          break;
        default:
          errorMessage = e.message ?? 'Terjadi kesalahan';
      }
      Loaders.error(errorMessage);

    } catch (e) {
      Loaders.hide();
      Loaders.error('Ups, ada yang salah 😅\nCoba lagi ya');
    }
    return null;
  }

  Future<void> readDataAndSetDataLocally(User currentUser) async {
    /// Pilih koleksi berdasar userType (HURUF KECIL SEMUA)
    String collectionName = userType.value == 'Penjual' ? 'penjual' : 'pembeli';
    print("Reading data from collection: $collectionName");

    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .doc(currentUser.uid)
          .get();

      if (snapshot.exists) {
        var userData = snapshot.data() as Map<String, dynamic>;
        print("✅ User data found: ${userData['username']}");

        /// Simpan data ke SharedPreferences jika diperlukan
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('uid', currentUser.uid);
        await prefs.setString('email', userData['email'] ?? '');
        await prefs.setString('username', userData['username'] ?? '');
        await prefs.setString('userType', userData['userType'] ?? '');
        await prefs.setBool('isSeller', userData['isSeller'] ?? false);
      } else {
        print("❌ User document not found in collection: $collectionName");
      }
    } catch (e) {
      print("❌ Error reading user data: $e");
    }
  }
}