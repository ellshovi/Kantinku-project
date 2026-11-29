import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../data/services/cart_services.dart';
import '../../widgets/card_tile.dart';
import '../../widgets/checkout_box.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CartService cartService = Get.find<CartService>();
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      appBar: AppBar(
        toolbarHeight: 60,
        backgroundColor: dark ? const Color.fromRGBO(18, 18, 18, 1) : TColors.softGrey,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: Colors.white,
          ),
        ),
        title: const Text(
          "Keranjang Pemesanan",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
        bottomSheet: const CheckOutBox(),
      body: Obx(() {
        if (cartService.cartItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart_outlined,
                    size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'Keranjang kosong',
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 190),
          itemCount: cartService.cartItems.length,
          separatorBuilder: (context, index) => const SizedBox(height: 20),
          itemBuilder: (context, index) {
            final item = cartService.cartItems[index];
            return CartTile(
              item: item,
              onAdd: () => cartService.updateQuantity(
                item.menu.menuId,
                item.quantity + 1,
              ),
              onRemove: () => cartService.updateQuantity(
                item.menu.menuId,
                item.quantity - 1,
              ),
              onDelete: () => cartService.removeFromCart(item.menu.menuId),
            );
          },
        );
      }),
    );
  }
}