import 'dart:core';
import 'package:canteen/common/widgets/loaders/loading_animations.dart';
import 'package:canteen/features/kantin/pembeli/controllers/cart_controller.dart';
import 'package:canteen/features/kantin/pembeli/screens/order/pembayaran_buyer.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../../data/repositories/menu_repository.dart';
import '../../../../../utils/constants/colors.dart';
import '../../models/product_item.dart';
import '../../screens/carts/cart_screen.dart';

class ProductStanPage extends StatefulWidget {
  final String penjualId;
  final String namaStan;

  const ProductStanPage({
    super.key,
    required this.penjualId,
    required this.namaStan,
  });

  @override
  State<ProductStanPage> createState() => _ProductStanPageState();
}

class _ProductStanPageState extends State<ProductStanPage> {
  final CartController cartController = Get.find<CartController>();

  late MenuRepository menuRepository;

  Map<String, ProductItem> items = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeRepository();
    _loadMenuFromDatabase();
  }

  /// Inisialisasi repository dengan error handling
  void _initializeRepository() {
    try {
      menuRepository = Get.find<MenuRepository>(tag: 'MenuRepository');
      print('✅ MenuRepository berhasil ditemukan');
    } catch (e) {
      print('⚠️ MenuRepository tidak ditemukan, membuat instance baru');
      menuRepository = MenuRepository();
      Get.put<MenuRepository>(menuRepository, tag: 'MenuRepository');
    }
  }

  Future<void> _loadMenuFromDatabase() async {
    try {
      print('📍 DEBUG - Memuat menu untuk penjualId: ${widget.penjualId}');
      print('📍 DEBUG - Nama Stan: ${widget.namaStan}');

      setState(() => isLoading = true);

      /// Ambil menu dari database
      final menuList = await menuRepository.getMenusByPenjualId(widget.penjualId);

      print('📍 DEBUG - Jumlah menu ditemukan: ${menuList.length}');

      if (mounted) {
        setState(() {
          items = {
            for (var menu in menuList)
              menu.namaMenu: ProductItem(
                id: menu.id,
                name: menu.namaMenu,
                category: menu.kategori.name,
                price: menu.harga,
                imageUrl: menu.imageUrl!,
                stok: menu.stok,
                quantity: 0,
                isSelected: false,
              )
          };
          isLoading = false;
        });

        print('Items berhasil dimuat ke UI: ${items.length}');
      }
    } catch (e, stackTrace) {
      print('❌ ERROR saat memuat menu: $e');
      print('❌ StackTrace: $stackTrace');

      if (mounted) {
        setState(() => isLoading = false);
        Get.snackbar(
          'Error',
          'Gagal memuat menu: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  void _updateCart() {
    List<String> cartItems = items.values
        .where((item) => item.isSelected && item.quantity > 0)
        .map((item) => "${item.name} (${item.quantity})")
        .toList();

    if (cartItems.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${cartItems.join(", ")} ditambahkan ke keranjang.'),
          duration: const Duration(seconds: 4),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada item yang dipilih'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: TColors.primary,
        toolbarHeight: 75,
        title: Padding(
          padding: const EdgeInsets.only(top: 7, right: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat datang di',
                      style: Theme.of(context).textTheme.labelMedium!.apply(color: TColors.grey),
                    ),
                    Text(
                      widget.namaStan,
                      style: Theme.of(context).textTheme.headlineSmall!.apply(color: TColors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                alignment: Alignment.center,
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                    color: const Color.fromRGBO(48, 58, 56, 0.7),
                    borderRadius: BorderRadius.circular(12),
                    shape: BoxShape.rectangle
                ),
                child: IconButton(
                  onPressed: () => Get.to(() => const CartScreen()),
                  icon: const Icon(
                    CupertinoIcons.cart_fill_badge_plus,
                    color: TColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: isLoading
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const FoodLoadingAnimation(),
                    const SizedBox(height: 16),
                    Text(
                      'Memuat menu...',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              )
                  : items.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Iconsax.box,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada menu tersedia',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Stan: ${widget.namaStan}',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
                  : RefreshIndicator(
                onRefresh: _loadMenuFromDatabase,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Stan Info
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: TColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Iconsax.shop5,
                                size: 32,
                                color: TColors.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.namaStan,
                                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${items.length} menu tersedia',
                                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Group menu by category
                        ..._buildCategorySections(),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom action buttons
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: dark ? Colors.grey[900] : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  SizedBox(
                    height: 54,
                    width: 54,
                    child: Material(
                      elevation: 8,
                      shadowColor: Colors.black.withOpacity(0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      clipBehavior: Clip.hardEdge,
                      color: TColors.primary,
                      child: InkWell(
                        onTap: _updateCart,
                        child: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Icon(
                            CupertinoIcons.cart_fill_badge_plus,
                            color: TColors.white,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final selectedItems = items.values
                            .where((item) => item.isSelected && item.quantity > 0)
                            .toList();

                        if (selectedItems.isEmpty) {
                          Get.snackbar(
                            'Peringatan',
                            'Pilih minimal 1 item untuk melanjutkan',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.orange,
                            colorText: Colors.white,
                          );
                          return;
                        }

                        Get.to(() => const PembayaranBuyer());
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 8,
                        shadowColor: Colors.black.withOpacity(0.5),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Pesan Sekarang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildCategorySections() {
    final Map<String, List<ProductItem>> groupedItems = {};

    for (var item in items.values) {
      if (!groupedItems.containsKey(item.category)) {
        groupedItems[item.category] = [];
      }
      groupedItems[item.category]!.add(item);
    }

    return groupedItems.entries.map((entry) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: TColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  entry.key,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: TColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${entry.value.length} item',
                    style: TextStyle(
                      fontSize: 12,
                      color: TColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...entry.value.map((item) => _buildProductItem(item)).toList(),
          const SizedBox(height: 16),
        ],
      );
    }).toList();
  }

  Widget _buildProductItem(ProductItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Checkbox(
              value: item.isSelected,
              onChanged: (bool? value) {
                setState(() {
                  item.isSelected = value ?? false;
                  if (!item.isSelected) {
                    item.quantity = 0;
                  } else if (item.quantity == 0) {
                    item.quantity = 1;
                  }
                });
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            if (item.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: item.imageUrl,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: 60,
                    height: 60,
                    color: Colors.grey[200],
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: 60,
                    height: 60,
                    color: Colors.grey[200],
                    child: const Icon(Icons.fastfood, color: Colors.grey),
                  ),
                ),
              )
            else
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: TColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Iconsax.cake,
                  color: TColors.primary,
                  size: 30,
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${item.price.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: TColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Stok: ${item.stok}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 36,
              decoration: BoxDecoration(
                color: TColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () {
                      if (item.quantity > 1) {
                        setState(() => item.quantity--);
                      } else if (item.quantity == 1) {
                        setState(() {
                          item.quantity = 0;
                          item.isSelected = false;
                        });
                      }
                    },
                    iconSize: 18,
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(),
                    icon: Icon(Iconsax.minus, color: TColors.primary),
                  ),
                  Container(
                    constraints: const BoxConstraints(minWidth: 28),
                    child: Text(
                      item.quantity.toString(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: TColors.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      if (item.quantity < item.stok) {
                        setState(() {
                          item.quantity++;
                          if (!item.isSelected) item.isSelected = true;
                        });
                      } else {
                        Get.snackbar(
                          'Stok Habis',
                          'Stok ${item.name} tidak mencukupi',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.orange,
                          colorText: Colors.white,
                          duration: const Duration(seconds: 2),
                        );
                      }
                    },
                    iconSize: 18,
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(),
                    icon: Icon(Iconsax.add, color: TColors.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}