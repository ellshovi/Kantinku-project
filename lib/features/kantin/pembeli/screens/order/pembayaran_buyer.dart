import 'package:canteen/data/models/order_model.dart';
import 'package:canteen/data/repositories/order_repository.dart';
import 'package:canteen/data/services/cart_services.dart';
import 'package:canteen/features/kantin/pembeli/controllers/saldo_controller.dart';
import 'package:canteen/features/kantin/pembeli/screens/pembeli_home.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class PembayaranBuyer extends StatelessWidget {
  const PembayaranBuyer({super.key});

  String _formatRupiah(num amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final SaldoController saldoController = Get.find<SaldoController>();
    final CartService cartService = Get.find<CartService>();
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: TColors.primary,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: Colors.white),
        ),
        title: const Text(
          'Pembayaran',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // ── Header hijau tipis ──────────────────────────────────────────
          Container(
            height: 8,
            color: TColors.primary,
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Saldo Card ─────────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          TColors.primary,
                          TColors.primary.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: TColors.primary.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Iconsax.wallet_1,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Saldo Kamu',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Obx(() => Text(
                              saldoController.formattedSaldo,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            )),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Metode Pembayaran ───────────────────────────────────
                  Text(
                    'Metode Pembayaran',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium!
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color.fromRGBO(28, 28, 28, 1)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color:
                          Colors.black.withOpacity(dark ? 0.2 : 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Obx(() => Column(
                      children: [
                        // Saldo option
                        _buildPaymentOption(
                          context,
                          dark: dark,
                          value: PaymentMethod.saldo,
                          groupValue:
                          saldoController.selectedMethod.value,
                          icon: Iconsax.wallet_1,
                          iconColor: TColors.primary,
                          label: 'Saldo',
                          subtitle: saldoController.formattedSaldo,
                          onChanged: (v) {
                            if (v != null)
                              saldoController.setPaymentMethod(v);
                          },
                          isFirst: true,
                        ),
                        Divider(
                          height: 1,
                          color: dark
                              ? Colors.grey[800]
                              : Colors.grey[200],
                        ),
                        // Tunai option
                        _buildPaymentOption(
                          context,
                          dark: dark,
                          value: PaymentMethod.tunai,
                          groupValue:
                          saldoController.selectedMethod.value,
                          icon: Iconsax.money,
                          iconColor: Colors.green,
                          label: 'Tunai',
                          subtitle: 'Bayar langsung ke penjual',
                          onChanged: (v) {
                            if (v != null)
                              saldoController.setPaymentMethod(v);
                          },
                        ),
                      ],
                    )),
                  ),

                  const SizedBox(height: 24),

                  // ── Detail Pesanan ──────────────────────────────────────
                  Text(
                    'Detail Pesanan',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium!
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color.fromRGBO(28, 28, 28, 1)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color:
                          Colors.black.withOpacity(dark ? 0.2 : 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Obx(() {
                      final items = cartService.cartItems;
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            // List item pesanan
                            ...items.map((item) => Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 6),
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  // Qty badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: TColors.primary
                                          .withOpacity(0.1),
                                      borderRadius:
                                      BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${item.quantity}x',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: TColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  // Nama menu
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.menu.namaMenu,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: dark
                                                ? Colors.white
                                                : Colors.black87,
                                          ),
                                        ),
                                        if (item.catatan != null &&
                                            item.catatan!.isNotEmpty)
                                          Text(
                                            'Catatan: ${item.catatan}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey[500],
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  // Harga
                                  Text(
                                    _formatRupiah(item.subtotal),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: dark
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            )),

                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Divider(),
                            ),

                            // Total
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: dark
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                                Text(
                                  _formatRupiah(cartService.totalPrice),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: TColors.primary,
                                  ),
                                ),
                              ],
                            ),

                            // Warning saldo tidak cukup
                            Obx(() {
                              final isSaldo = saldoController
                                  .selectedMethod.value ==
                                  PaymentMethod.saldo;
                              final cukup = saldoController
                                  .hasCukupSaldo(
                                  cartService.totalPrice.toDouble());
                              if (!isSaldo || cukup) {
                                return const SizedBox.shrink();
                              }
                              return Container(
                                margin: const EdgeInsets.only(top: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: Colors.red.withOpacity(0.3)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Iconsax.warning_2,
                                        color: Colors.red, size: 18),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Saldo tidak mencukupi. Isi saldo atau pilih metode Tunai.',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.red[700],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 100), // space for bottom button
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Tombol Bayar (sticky bottom) ──────────────────────────────────
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: dark ? const Color.fromRGBO(18, 18, 18, 1) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(dark ? 0.3 : 0.08),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Obx(() {
            final isSaldo =
                saldoController.selectedMethod.value == PaymentMethod.saldo;
            final cukup = saldoController
                .hasCukupSaldo(cartService.totalPrice.toDouble());
            final isDisabled = isSaldo && !cukup;

            return SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: isDisabled
                    ? null
                    : () => _prosesOrder(
                  context,
                  saldoController: saldoController,
                  cartService: cartService,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  isDisabled ? Colors.grey[400] : TColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Iconsax.tick_circle, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      isSaldo ? 'Bayar dengan Saldo' : 'Pesan & Bayar Tunai',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildPaymentOption(
      BuildContext context, {
        required bool dark,
        required PaymentMethod value,
        required PaymentMethod groupValue,
        required IconData icon,
        required Color iconColor,
        required String label,
        required String subtitle,
        required ValueChanged<PaymentMethod?> onChanged,
        bool isFirst = false,
      }) {
    final isSelected = value == groupValue;
    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.only(
        topLeft: isFirst ? const Radius.circular(16) : Radius.zero,
        topRight: isFirst ? const Radius.circular(16) : Radius.zero,
        bottomLeft: !isFirst ? const Radius.circular(16) : Radius.zero,
        bottomRight: !isFirst ? const Radius.circular(16) : Radius.zero,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: dark ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Radio<PaymentMethod>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              activeColor: TColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _prosesOrder(
      BuildContext context, {
        required SaldoController saldoController,
        required CartService cartService,
      }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'Silakan login terlebih dahulu',
            backgroundColor: Colors.red, colorText: Colors.white);
        return;
      }


      // Ambil data pembeli dari Firestore
      final pembeliDoc = await FirebaseFirestore.instance
          .collection('pembeli')
          .doc(user.uid)
          .get();
      if (!pembeliDoc.exists) {
        Get.snackbar('Error', 'Data pembeli tidak ditemukan',
            backgroundColor: Colors.red, colorText: Colors.white);
        return;
      }

      final pembeliData = pembeliDoc.data() as Map<String, dynamic>;
      final pembeliName = pembeliData['username'] ?? 'Pembeli';

      // Ambil data stan dari item pertama di cart
      final firstItem = cartService.cartItems.first;
      final stanId = firstItem.menu.stanId;
      final penjualId = firstItem.menu.penjualId;

      // Ambil nama stan dari Firestore
      String namaStan = '';

      if (stanId.isNotEmpty) {
        final penjualDoc = await FirebaseFirestore.instance
            .collection('penjual')
            .doc(stanId)
            .get();

        if (penjualDoc.exists) {
          final data = penjualDoc.data() as Map<String, dynamic>;

          namaStan =
              data['shopName'] ??
                  data['shop_name'] ??
                  data['nama_stan'] ??
                  'Stan';
        }
      }

      // Build order items dari cart
      final orderItems = cartService.cartItems
          .map((item) => OrderItemModel(
        menuId: item.menu.menuId,
        namaMenu: item.menu.namaMenu,
        harga: item.menu.harga,
        jumlah: item.quantity,
        fotoMenu: item.menu.fotoMenu,
        catatan: item.catatan,
      ))
          .toList();

      final isSaldo =
          saldoController.selectedMethod.value == PaymentMethod.saldo;

      // Kurangi saldo jika bayar pakai saldo
      if (isSaldo) {
        final berhasil = await saldoController
            .kurangiSaldo(cartService.totalPrice.toDouble());
        if (!berhasil) return;
      }

      // Buat order model
      final order = OrderModel(
        id: '',
        orderNumber: OrderModel.generateOrderNumber(),
        pembeliId: user.uid,
        pembeliName: pembeliName,
        stanId: stanId,
        namaStan: namaStan,
        penjualId: penjualId,
        items: orderItems,
        totalHarga: cartService.totalPrice,
        status: OrderStatus.menungguKonfirmasi,
        paymentMethod:
        isSaldo ? PaymentMethod.saldo : PaymentMethod.tunai,
        paymentStatus: isSaldo
            ? PaymentStatus.sudahDibayar
            : PaymentStatus.belumDibayar,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Simpan order ke Firestore
      final orderRepo = Get.find<OrderRepository>();
      final orderId = await orderRepo.createOrder(order);

      // Kosongkan cart
      cartService.clearCart();

      // Tampilkan sukses & kembali ke home
      Get.offAll(() => const BuyerNavigationScreen());
      Get.snackbar(
        'Pesanan Berhasil! 🎉',
        'Pesanan kamu sedang diproses oleh penjual',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        icon: const Icon(Iconsax.tick_circle, color: Colors.white),
      );
    } catch (e, stack) {
      print('ERROR: $e');
      print(stack);
      Get.snackbar('Gagal', 'Terjadi kesalahan: $e',);
    }
  }
}
