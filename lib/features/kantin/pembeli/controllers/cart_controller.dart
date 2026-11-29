
import 'package:get/get.dart';

import '../../../../data/services/cart_services.dart';

class CartController extends GetxController {
  final CartService cartService = Get.find<CartService>();

  RxList<CartItem> get cartItems => cartService.cartItems as RxList<CartItem>;

  double get total => cartService.totalPrice.toDouble();

  void addItemToCart(CartItem item) {
    cartService.addToCart(item.menu, quantity: item.quantity, catatan: item.catatan);
  }

  void removeFromCart(CartItem item) {
    cartService.updateQuantity(item.menu.menuId, item.quantity - 1);
  }

  void deleteFromCart(CartItem item) {
    cartService.removeFromCart(item.menu.menuId);
  }

  void toggleSelection(CartItem item) {
    // Handled by CartService
  }
}