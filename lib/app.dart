import 'package:canteen/bindings/initial_binding.dart';
import 'package:canteen/data/repositories/order_repository.dart';
import 'package:canteen/features/authentication/screens/onboarding/onboarding.dart';
import 'package:canteen/utils/theme/theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'common/widgets/loaders/loading_animations.dart';
import 'features/authentication/controllers/signin/auth_controller.dart';
import 'features/kantin/pembeli/screens/pembeli_home.dart';
import 'features/kantin/penjual/screens/penjual_home.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      initialBinding: InitialBinding(),
      themeMode: ThemeMode.system,
      theme: TAppTheme.lightTheme,
      darkTheme: TAppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      home: const _SplashRedirect(),
    );
  }
}

class _SplashRedirect extends StatefulWidget {
  const _SplashRedirect();

  @override
  State<_SplashRedirect> createState() => _SplashRedirectState();
}

class _SplashRedirectState extends State<_SplashRedirect> {
  @override
  void initState() {
    super.initState();
    _redirect();
  }

  Future<void> _redirect() async {
    final authController = Get.put(AuthController());

    final orderRepository = Get.put(OrderRepository());

    // Tunggu Firebase Auth siap
    await Future.delayed(Duration.zero);

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      // Belum login sama sekali → onboarding
      Get.offAll(() => const OnBoardingScreen());
      return;
    }

    // Sudah login → cek userType tersimpan
    await authController.loadUserType();

    if (authController.isSeller) {
      Get.offAll(() => const SellerNavigationScreen());
    } else if (authController.userType.value == 'Pembeli') {
      Get.offAll(() => const BuyerNavigationScreen());
    } else {
      // UserType hilang/korup → suruh pilih ulang
      Get.offAll(() => const OnBoardingScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tampilan sementara saat redirect berlangsung
    return const Scaffold(
      body: Center(child: FoodLoadingAnimation()),
    );
  }
}