import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../screens/auth/auth_screen.dart';
import '../signin/auth_controller.dart';

class OnBoardingController extends GetxController {
  static OnBoardingController get instance => Get.find();

  /// variables
  final PageController pageController = PageController();
  final RxInt currentPageIndex = 0.obs;

  final AuthController authController = Get.find();

  @override
  void onInit() {
    super.onInit();
    /// Reset userType agar tidak ada pilihan yang tercentang otomatis
    final authController = Get.find<AuthController>();
    authController.clearUserType();
  }

  /// jump to the specific dot-selected page.
  void dotNavigationClick(index) {
    currentPageIndex.value = index;
    pageController.jumpToPage(index);
  }

  /// update current index when page scrolls
  void updatePageIndicator(int index) {
    currentPageIndex.value = index;
  }

  /// update current index and jump to next page
  void nextPage() {
    if (currentPageIndex.value < 1) {
      int nextIndex = currentPageIndex.value + 1;
      currentPageIndex.value = nextIndex; /// Update index segera
      pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      Get.to(() => AuthScreen(userType: authController.userType.value));
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}