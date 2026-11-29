import 'package:canteen/data/repositories/order_repository.dart';
import 'package:canteen/features/kantin/penjual/controllers/seller_stats_controller.dart';
import 'package:get/get.dart';

import '../data/repositories/menu_repository.dart';
import '../data/services/cart_services.dart';
import '../features/authentication/controllers/device_token/get_device_token_controller.dart';
import '../features/authentication/controllers/signin/auth_controller.dart';
import '../features/authentication/controllers/signin/google_sign_in_controller.dart';
import '../features/authentication/controllers/signin/signin_controller.dart';
import '../features/authentication/controllers/signup/signup_controller.dart';
import '../features/kantin/pembeli/controllers/cart_controller.dart';
import '../features/kantin/controllers/stan_controller.dart';
import '../features/kantin/controllers/profile_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthController(), permanent: true);
    Get.put(SignUpController(), permanent: true);
    Get.put(SignInController(), permanent: true);
    Get.put(GetDeviceTokenController(), permanent: true);
    Get.put(GoogleSignInController(), permanent: true);
    Get.put(ProfileController(), permanent: true);
    Get.put(CartService(), permanent: true);
    Get.put(CartController(), permanent: true);
    Get.put(StanController(), permanent: true);
    Get.put(MenuRepository(), permanent: true);
    Get.put(OrderRepository(), permanent: true);
    Get.put(SellerStatsController(), permanent: true);
  }
}