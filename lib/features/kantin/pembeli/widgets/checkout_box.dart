import 'package:canteen/services/cart_services.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../screens/order/pembayaran_buyer.dart';

class CheckOutBox extends StatelessWidget {
  final List<CartItem> items;

  const CheckOutBox({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);
    final total = items.fold(0, (sum, item) => sum + item.subtotal);

    return Container(
      height: 170,
      width: double.infinity,
      decoration: BoxDecoration(
          color: dark ? const Color.fromRGBO(28, 28, 28, 1) : TColors.grey,
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(25),
            topLeft: Radius.circular(25),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(dark ? 0.3 : 0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            )
          ]),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Total:",
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      "Rp$total",
                      style: Theme.of(context).textTheme.headlineSmall,
                    )
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Get.to(() => const PembayaranBuyer()),
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
              minimumSize: const Size(double.infinity, 55),
            ),
            child: const Text("Pesan Sekarang"),
          ),
        ],
      ),
    );
  }
}