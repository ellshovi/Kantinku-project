import 'package:canteen/data/models/menu_model.dart';
import 'package:canteen/data/services/cart_services.dart';
import 'package:canteen/features/kantin/pembeli/screens/carts/cart_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../utils/constants/colors.dart';
import '../../../../../utils/helpers/helper_functions.dart';

class MenuDetailScreen extends StatefulWidget {
  final MenuModel menu;

  const MenuDetailScreen({super.key, required this.menu});

  @override
  State<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends State<MenuDetailScreen> {
  int quantity = 1;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  double calculateTotalPrice() {
    return widget.menu.harga * quantity;
  }

  bool get isOutOfStock => !widget.menu.isAvailable || widget.menu.stok <= 0;

  @override
  Widget build(BuildContext context) {
    double totalPrice = calculateTotalPrice();

    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      body: Stack(
          children: [
      SizedBox(
      height: MediaQuery.of(context).size.height,
      child: SingleChildScrollView(
        child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Image Header with Back button
                Stack(
                  children: [

                    // Foto menu dari Firestore (via Cloudinary)
                    widget.menu.fotoMenu.isNotEmpty
                        ? CachedNetworkImage(
                      imageUrl: widget.menu.fotoMenu,
                      height: 300,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 325,
                        color: dark ? TColors.black : Colors.grey[50],
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF8B4513),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 300,
                        color: Colors.grey[200],
                        child: const Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            size: 64,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    )
                        : Container(
                      height: 300,
                      color: Colors.grey[200],
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                      ),
                    ),

                    // Back button
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.white,
                              child: IconButton(
                                icon: const Icon(Icons.arrow_back,
                                    color: Colors.black87),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Badge stok habis di atas gambar
                    if (isOutOfStock)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black.withOpacity(0.45),
                          child: const Center(
                            child: Text(
                              'STOK HABIS',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                // Details Container
                Transform.translate(
                  offset: const Offset(0, -20),
                  child: Container(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height - 280,
                    ),
                    decoration: const BoxDecoration(
                      color: TColors.darkerGrey,
                      borderRadius:
                      BorderRadius.vertical(top: Radius.circular(36)),
                    ),
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Nama Menu & Harga ──────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                widget.menu.namaMenu,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _currencyFormat.format(widget.menu.harga),
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // ── Kategori & Status Stok ─────────────────────
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECE9FA),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                widget.menu.kategori.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4E2A15),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Badge status stok
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isOutOfStock
                                    ? Colors.red[50]
                                    : Colors.green[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isOutOfStock
                                        ? Icons.cancel_outlined
                                        : Icons.check_circle_outline,
                                    size: 13,
                                    color: isOutOfStock
                                        ? Colors.red
                                        : Colors.green[700],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isOutOfStock
                                        ? 'Stok Habis'
                                        : 'Stok: ${widget.menu.stok}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isOutOfStock
                                          ? Colors.red
                                          : Colors.green[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // ── Deskripsi ──────────────────────────────────
                        const Text(
                          'DESKRIPSI',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.menu.deskripsi.isNotEmpty
                              ? widget.menu.deskripsi
                              : 'Tidak ada deskripsi untuk menu ini.',
                          style: const TextStyle(
                            color: Colors.grey,
                            height: 1.6,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 28),

                        // ── Quantity ───────────────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'JUMLAH',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                                letterSpacing: 1,
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFECE9FA).withOpacity(0.5),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              padding: const EdgeInsets.all(4),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: dark ? Colors.grey[300]
                                      : TColors.primary,
                                    child: IconButton(
                                      icon: Icon(Icons.remove, color: dark ? Colors.grey
                                          : Colors.white, size: 16),
                                      onPressed: isOutOfStock
                                          ? null
                                          : () {
                                        if (quantity > 1) {
                                          setState(() => quantity--);
                                        }
                                      },
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16.0),
                                    child: Text(
                                      quantity.toString(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: isOutOfStock
                                        ? Colors.grey[300]
                                        : TColors.primary,
                                    child: IconButton(
                                      icon: Icon(
                                        Icons.add,
                                        size: 16,
                                        color: isOutOfStock
                                            ? Colors.grey
                                            : Colors.white,
                                      ),
                                      onPressed: isOutOfStock
                                          ? null
                                          : () {
                                        // Batasi quantity maksimal sesuai stok
                                        if (quantity <
                                            widget.menu.stok) {
                                          setState(() => quantity++);
                                        } else {
                                          Get.snackbar(
                                            'Stok Terbatas',
                                            'Jumlah tidak boleh melebihi stok tersedia (${widget.menu.stok})',
                                            snackPosition:
                                            SnackPosition.BOTTOM,
                                            backgroundColor:
                                            Colors.orange[100],
                                            colorText:
                                            Colors.orange[900],
                                            duration: const Duration(
                                                seconds: 2),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 100), // ruang untuk bottom bar
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ),

          // ─── Sticky Bottom Bar ────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.white.withOpacity(0.95),
              padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Total Harga',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        Text(
                          _currencyFormat.format(totalPrice),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: TColors.primary,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: isOutOfStock
                          ? null
                          : () {
                        CartService.instance.addToCart(
                          widget.menu,
                          quantity: quantity,
                        );

                        Get.snackbar(
                          'Berhasil',
                          '${widget.menu.namaMenu} ditambahkan ke keranjang',
                          snackPosition: SnackPosition.TOP,
                          duration: const Duration(seconds: 2),
                        );

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CartScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.shopping_basket_outlined,
                          color: Colors.white),
                      label: Text(
                        isOutOfStock ? 'Stok Habis' : 'Tambah ke Keranjang',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isOutOfStock
                            ? Colors.grey[400]
                            : TColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: isOutOfStock ? 0 : 5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}