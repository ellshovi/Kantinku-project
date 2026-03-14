import 'package:canteen/features/authentication/screens/onboarding/onboarding.dart';
import 'package:canteen/features/kantin/pembeli/screens/pembeli_home.dart';
import 'package:canteen/features/kantin/penjual/screens/penjual_home.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    loadUserType();
  }

  final FirebaseAuth auth = FirebaseAuth.instance;

  /// Cek user sudah login atau belum
  Stream<User?> get streamAuthStatus => auth.authStateChanges();
  Future<bool> isLoggedIn() async => auth.currentUser != null;

  final Rx<String> userType = ''.obs; // simpan usertype
  final selectedSegment = 0.obs; // simpan segment pada onboardingscreen (circular next button)

  /// Cek user adalah penjual atau pembeli
  bool get isSeller => userType.value == "Penjual";

  /// Reset usertype (dipanggil saat onboarding dimulai)
  Future<void> clearUserType() async {
    userType.value = '';
    final sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.remove('userType');
  }

  /// setter untuk usertype
  void setUserType(String selectedUserType) {
    if (selectedUserType == "Penjual" || selectedUserType == "Pembeli") {
      userType.value = selectedUserType;
      saveUserType(selectedUserType);
    } else {
    }
  }

  /// setter untuk segment pd onboarding screen
  void setSelectedSegment(int value) {
    selectedSegment.value = value;
  }

  /// simpan usertype di shared preferences
  Future<void> saveUserType(String userType) async {
    final sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setString('userType', userType);
    this.userType.value = userType;
  }

  /// ambil usertype dari shared preferences
  Future<void> loadUserType() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    userType.value = sharedPreferences.getString('userType') ?? '';
  }

  /// navigasi berdasar usertype
  Future<void> navigateBasedOnUserType() async {
    await loadUserType();

    if (isSeller) {
      Get.offAll(() => const SellerNavigationScreen());
    } else if (userType.value == 'Pembeli') {
      Get.offAll(() => const BuyerNavigationScreen());
    } else {
      /// Jika userType tidak valid atau belum diset, arahkan ke halaman onboarding
      Get.offAll(() => const OnBoardingScreen());
    }
  }
}