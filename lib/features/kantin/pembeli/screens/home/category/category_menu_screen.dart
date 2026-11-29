import 'package:canteen/features/kantin/pembeli/controllers/category_menu_controller.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:canteen/features/kantin/pembeli/screens/menu_detail/menu_detail_screen.dart';
import '../../../../../../data/models/menu_model.dart';

class CategoryMenuScreen extends StatefulWidget {
  final String title;
  final String subCollection;

  const CategoryMenuScreen({
    super.key,
    required this.title,
    required this.subCollection,
  });

  @override
  State<CategoryMenuScreen> createState() => _CategoryMenuScreenState();
}

class _CategoryMenuScreenState extends State<CategoryMenuScreen> {
  late final CategoryMenuController controller;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filterMode = 'semua'; // 'semua' | 'tersedia' | 'harga_asc' | 'harga_desc'

  @override
  void initState() {
    super.initState();
    controller = Get.put(CategoryMenuController(), tag: widget.subCollection);
    controller.fetchMenusByKategori(widget.subCollection);
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    Get.delete<CategoryMenuController>(tag: widget.subCollection);
    super.dispose();
  }

  String _formatRupiah(num amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  List<MenuModel> _filteredMenus(List<MenuModel> menus) {
    var list = menus.where((m) {
      final matchSearch = m.namaMenu.toLowerCase().contains(_searchQuery);
      final matchFilter = _filterMode == 'tersedia' ? m.stok > 0 : true;
      return matchSearch && matchFilter;
    }).toList();

    if (_filterMode == 'harga_asc') {
      list.sort((a, b) => a.harga.compareTo(b.harga));
    } else if (_filterMode == 'harga_desc') {
      list.sort((a, b) => b.harga.compareTo(a.harga));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? TColors.black : const Color(0xFFF5F5F5),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            pinned: true,
            floating: true,
            backgroundColor: TColors.primary,
            // ❌ Hapus expandedHeight dan flexibleSpace
            leading: IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.white),
            ),
            title: Text(
              widget.title,
              style: const TextStyle(
                  color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(96), // search (44) + chips (44) + padding (8)
              child: Column(
                children: [
                  // Search bar — selalu muncul
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: _buildSearchBar(dark),
                  ),
                  // Filter chips — selalu muncul
                  _buildFilterChips(),
                ],
              ),
            ),
          ),
        ],
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
                child: CircularProgressIndicator(color: TColors.primary));
          }

          if (controller.errorMessage.isNotEmpty) {
            return _buildErrorState();
          }

          final filtered = _filteredMenus(controller.menus);

          if (filtered.isEmpty) {
            return _buildEmptyState();
          }

          return GridView.builder(
            padding: const EdgeInsets.all(14),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.70,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final menu = filtered[index];
              return _buildMenuCard(menu, dark);
            },
          );
        }),
      ),
    );
  }

  Widget _buildSearchBar(bool dark) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: dark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(
            fontSize: 14, color: dark ? Colors.white : Colors.black87),
        decoration: InputDecoration(
          hintText: 'Cari menu...',
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(Iconsax.search_normal,
              size: 18, color: Colors.grey[400]),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.close, size: 18, color: Colors.grey[400]),
            onPressed: () => _searchController.clear(),
          )
              : null,
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      {'key': 'semua', 'label': 'Semua'},
      {'key': 'tersedia', 'label': 'Tersedia'},
      {'key': 'harga_asc', 'label': 'Harga ↑'},
      {'key': 'harga_desc', 'label': 'Harga ↓'},
    ];

    return Container(
      color: TColors.primary,
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final f = filters[index];
          final active = _filterMode == f['key'];
          return GestureDetector(
            onTap: () => setState(() => _filterMode = f['key']!),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: active ? Colors.white : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                f['label']!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? TColors.primary : Colors.white,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuCard(MenuModel menu, bool dark) {
    final bool tersedia = menu.stok > 0;

    return GestureDetector(
      onTap: () => Get.to(() => MenuDetailScreen(menu: menu)),
      child: Container(
        decoration: BoxDecoration(
          color: dark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -- Gambar dengan badge stok
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
                  child: ColorFiltered(
                    colorFilter: tersedia
                        ? const ColorFilter.mode(
                        Colors.transparent, BlendMode.multiply)
                        : const ColorFilter.matrix([
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0, 0, 0, 1, 0,
                    ]),
                    child: menu.fotoMenu.isNotEmpty
                        ? CachedNetworkImage(
                      imageUrl: menu.fotoMenu,
                      width: double.infinity,
                      height: 115,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => _imgPlaceholder(),
                      errorWidget: (_, __, ___) => _imgPlaceholder(),
                    )
                        : _imgPlaceholder(),
                  ),
                ),
                // Badge stok
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: tersedia
                          ? Colors.white.withOpacity(0.92)
                          : Colors.red.shade600,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      tersedia ? 'Stok: ${menu.stok}' : 'Habis',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color:
                        tersedia ? Colors.green.shade700 : Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // -- Info
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama menu
                  Text(
                    menu.namaMenu,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: dark ? Colors.white : const Color(0xFF1A1A1A),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),

                  // Nama stan
                  Obx(() {
                    final shopName =
                        controller.shopNames[menu.stanId] ?? '';
                    return Row(
                      children: [
                        Icon(Iconsax.shop,
                            size: 11, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            shopName,
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey[500]),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 6),

                  // Harga + tombol +
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatRupiah(menu.harga),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: TColors.primary,
                        ),
                      ),
                      if (tersedia)
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: TColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.add,
                              size: 16, color: Colors.white),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imgPlaceholder() {
    return Container(
      height: 115,
      width: double.infinity,
      color: TColors.primary.withOpacity(0.08),
      child: const Center(
        child: Icon(Iconsax.image, size: 36, color: TColors.primary),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.warning_2, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 14),
          Text(controller.errorMessage.value,
              style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () =>
                controller.fetchMenusByKategori(widget.subCollection),
            style:
            ElevatedButton.styleFrom(backgroundColor: TColors.primary),
            icon: const Icon(Icons.refresh, color: Colors.white, size: 16),
            label: const Text('Coba Lagi',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.shop, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 14),
          Text(
            _searchQuery.isNotEmpty
                ? 'Menu "$_searchQuery" tidak ditemukan'
                : 'Belum ada menu tersedia',
            style: TextStyle(color: Colors.grey[600], fontSize: 15),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}