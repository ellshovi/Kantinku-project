import 'dart:core';
import 'package:canteen/common/widgets/loaders/loading_animations.dart';
import 'package:canteen/data/services/cart_services.dart';
import 'package:canteen/features/kantin/pembeli/screens/order/pembayaran_buyer.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../../data/models/menu_model.dart';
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
  // ── Services ──────────────────────────────────────────────────────────
  late CartService cartService;
  late MenuRepository menuRepository;

  // ── State ─────────────────────────────────────────────────────────────
  /// Key = namaMenu, value = ProductItem (dengan quantity & isSelected)
  Map<String, ProductItem> items = {};

  /// Menyimpan MenuModel asli agar bisa push ke CartService
  Map<String, MenuModel> menuModels = {};

  bool isLoading = true;

  // ── Computed ──────────────────────────────────────────────────────────
  int get totalSelectedItems =>
      items.values.fold(0, (sum, i) => sum + (i.isSelected ? i.quantity : 0));

  double get totalSelectedPrice => items.values.fold(
    0,
        (sum, i) => sum + (i.isSelected ? i.harga * i.quantity : 0),
  );

  String get formattedTotal =>
      'Rp ${totalSelectedPrice.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  // ── Init ──────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _initServices();
    _loadMenuFromDatabase();
  }

  void _initServices() {
    // CartService
    try {
      cartService = Get.find<CartService>();
    } catch (_) {
      cartService = CartService();
      Get.put(cartService);
    }

    // MenuRepository
    try {
      menuRepository = Get.find<MenuRepository>(tag: 'MenuRepository');
    } catch (_) {
      menuRepository = MenuRepository();
      Get.put<MenuRepository>(menuRepository, tag: 'MenuRepository');
    }
  }

  // ── Data Loading ──────────────────────────────────────────────────────
  Future<void> _loadMenuFromDatabase() async {
    try {
      setState(() => isLoading = true);

      final menuList =
      await menuRepository.getMenusByPenjualId(widget.penjualId);

      if (mounted) {
        setState(() {
          menuModels = {for (var m in menuList) m.namaMenu: m};
          items = {
            for (var m in menuList)
              m.namaMenu: ProductItem(
                menuId: m.menuId,
                namaMenu: m.namaMenu,
                kategori: m.kategori,
                harga: m.harga,
                fotoMenu: m.fotoMenu,
                stok: m.stok,
                quantity: 0,
                isSelected: false,
              )
          };
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        Get.snackbar(
          'Error',
          'Gagal memuat menu: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  // ── Cart Logic ────────────────────────────────────────────────────────
  /// Sync item yang dipilih ke CartService, lalu navigasi ke pembayaran
  void _prosesCheckout() {
    final selectedItems = items.values
        .where((i) => i.isSelected && i.quantity > 0)
        .toList();

    if (selectedItems.isEmpty) {
      Get.snackbar(
        'Peringatan',
        'Pilih minimal 1 menu untuk melanjutkan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        icon: const Icon(Iconsax.warning_2, color: Colors.white),
      );
      return;
    }

    // Bersihkan cart lama agar tidak tercampur dengan stan lain
    cartService.clearCart();

    for (final item in selectedItems) {
      final menu = menuModels[item.namaMenu];
      if (menu != null) {
        cartService.addToCart(menu, quantity: item.quantity);
      }
    }

    Get.to(() => const PembayaranBuyer());
  }

  // ── Build ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? TColors.black : const Color(0xFFF5F6FA),
      body: Column(
        children: [
          _buildHeader(dark),
          Expanded(
            child: _buildBody(dark),
          ),
          _buildBottomBar(dark),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────
  Widget _buildHeader(bool dark) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [TColors.primary, Color(0xFF1A8A5E)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 20),
          child: Row(
            children: [
              // Back button
              IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 4),
              // Stan info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat datang di',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      widget.namaStan,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Cart icon
              Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: () => Get.to(() => const CartScreen()),
                      icon: const Icon(CupertinoIcons.cart_fill,
                          color: Colors.white),
                    ),
                  ),
                  // Badge jumlah item di cart
                  Obx(() {
                    final count = cartService.totalItems;
                    if (count == 0) return const SizedBox();
                    return Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        constraints:
                        const BoxConstraints(minWidth: 20, minHeight: 20),
                        child: Center(
                          child: Text(
                            count.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Body ──────────────────────────────────────────────────────────────
  Widget _buildBody(bool dark) {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const FoodLoadingAnimation(),
            const SizedBox(height: 16),
            Text('Memuat menu...', style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      );
    }

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: TColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Iconsax.box, size: 56, color: TColors.primary),
            ),
            const SizedBox(height: 20),
            Text(
              'Belum ada menu',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: dark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.namaStan} belum menambahkan menu',
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMenuFromDatabase,
      color: TColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info strip
            _buildInfoStrip(dark),
            // Konten menu per kategori
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: _buildCategorySections(dark),
              ),
            ),
            // Ruang ekstra agar tidak tertutup bottom bar
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoStrip(bool dark) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: dark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: TColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Iconsax.shop5, color: TColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.namaStan,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: dark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  '${items.length} menu tersedia',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                const Text(
                  'Buka',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Category Sections ─────────────────────────────────────────────────
  List<Widget> _buildCategorySections(bool dark) {
    final Map<String, List<ProductItem>> grouped = {};
    for (final item in items.values) {
      grouped.putIfAbsent(item.kategori, () => []).add(item);
    }

    return grouped.entries.map((entry) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category header
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 22,
                  decoration: BoxDecoration(
                    color: TColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  entry.key,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: dark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: TColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${entry.value.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: TColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Items
          ...entry.value.map((item) => _buildProductCard(item, dark)),
          const SizedBox(height: 8),
        ],
      );
    }).toList();
  }

  // ── Product Card ──────────────────────────────────────────────────────
  Widget _buildProductCard(ProductItem item, bool dark) {
    final outOfStock = item.stok <= 0;

    return GestureDetector(
      onTap: outOfStock
          ? null
          : () {
        setState(() {
          item.isSelected = !item.isSelected;
          if (item.isSelected && item.quantity == 0) {
            item.quantity = 1;
          } else if (!item.isSelected) {
            item.quantity = 0;
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: dark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: item.isSelected
              ? Border.all(color: TColors.primary, width: 2)
              : Border.all(color: Colors.transparent, width: 2),
          boxShadow: [
            BoxShadow(
              color: item.isSelected
                  ? TColors.primary.withOpacity(0.15)
                  : Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Opacity(
          opacity: outOfStock ? 0.5 : 1.0,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Foto menu
                _buildMenuImage(item),
                const SizedBox(width: 14),
                // Info menu
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.namaMenu,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: dark ? Colors.white : Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Rp ${item.harga.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: TColors.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            outOfStock
                                ? Iconsax.close_circle
                                : Iconsax.box_tick,
                            size: 13,
                            color: outOfStock
                                ? Colors.red
                                : Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            outOfStock ? 'Stok habis' : 'Stok: ${item.stok}',
                            style: TextStyle(
                              fontSize: 12,
                              color: outOfStock
                                  ? Colors.red
                                  : Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Qty stepper atau checkbox
                outOfStock
                    ? const SizedBox()
                    : item.isSelected
                    ? _buildQtyStepper(item)
                    : _buildSelectButton(item),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuImage(ProductItem item) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: item.fotoMenu.isNotEmpty
          ? CachedNetworkImage(
        imageUrl: item.fotoMenu,
        width: 80,
        height: 80,
        fit: BoxFit.cover,
        placeholder: (_, __) => _imagePlaceholder(),
        errorWidget: (_, __, ___) => _imagePlaceholder(),
      )
          : _imagePlaceholder(),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: TColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(Iconsax.cake, color: TColors.primary, size: 36),
    );
  }

  Widget _buildSelectButton(ProductItem item) {
    return GestureDetector(
      onTap: () {
        setState(() {
          item.isSelected = true;
          item.quantity = 1;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: TColors.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'Tambah',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildQtyStepper(ProductItem item) {
    return Container(
      decoration: BoxDecoration(
        color: TColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tombol minus
          GestureDetector(
            onTap: () {
              setState(() {
                if (item.quantity > 1) {
                  item.quantity--;
                } else {
                  item.quantity = 0;
                  item.isSelected = false;
                }
              });
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: TColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Iconsax.minus, color: Colors.white, size: 16),
            ),
          ),
          // Angka qty
          SizedBox(
            width: 30,
            child: Text(
              item.quantity.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: TColors.primary,
                fontSize: 15,
              ),
            ),
          ),
          // Tombol plus
          GestureDetector(
            onTap: () {
              if (item.quantity < item.stok) {
                setState(() => item.quantity++);
              } else {
                Get.snackbar(
                  'Stok Habis',
                  'Stok ${item.namaMenu} sudah maksimal',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                );
              }
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: TColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Iconsax.add, color: Colors.white, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom Bar ────────────────────────────────────────────────────────
  Widget _buildBottomBar(bool dark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF121212) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: StatefulBuilder(
          builder: (context, setBottomState) {
            // setState dari parent sudah cukup karena bottom bar ada di tree yg sama
            final selected = totalSelectedItems;
            final hasSelected = selected > 0;

            return Row(
              children: [
                // Info total
                if (hasSelected)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$selected item dipilih',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                        Text(
                          formattedTotal,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: TColors.primary,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Expanded(
                    child: Text(
                      'Pilih menu yang kamu inginkan',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[500],
                      ),
                    ),
                  ),

                const SizedBox(width: 12),

                // Tombol Pesan
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _prosesCheckout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      hasSelected ? TColors.primary : Colors.grey[400],
                      foregroundColor: Colors.white,
                      elevation: hasSelected ? 4 : 0,
                      shadowColor: TColors.primary.withOpacity(0.4),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Iconsax.shopping_bag, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          hasSelected ? 'Pesan ($selected)' : 'Pesan',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}