import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../../utils/constants/colors.dart';
import '../../../../../utils/helpers/helper_functions.dart';
import '../../controllers/rekomendasi_pesanan_controller.dart';


class RekomendasiPesanan extends StatefulWidget {
  const RekomendasiPesanan({super.key});

  @override
  State<RekomendasiPesanan> createState() => _RekomendasiPesananState();
}

class _RekomendasiPesananState extends State<RekomendasiPesanan> {
  final RekomendasiPesananController controller =
  Get.put(RekomendasiPesananController());

  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'Semua';
  final List<String> _filters = ['Semua', 'Terlaris', 'Terbaru'];

  List<MenuRekomendasi> get _filteredList {
    List<MenuRekomendasi> list = List.from(controller.allRekomendasi);

    // Filter search
    final query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      list = list
          .where((e) => e.namaMenu.toLowerCase().contains(query))
          .toList();
    }

    // Sort
    switch (_selectedFilter) {
      case 'Terlaris':
        list.sort((a, b) => b.sales.compareTo(a.sales));
        break;
      case 'Terbaru':
        list = list.reversed.toList();
        break;
    // 'Semua' → urutan default (terlaris dari controller)
    }

    return list;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      appBar: AppBar(
        title: const Text('Rekomendasi Pesanan'),
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Iconsax.warning_2, size: 64, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text(controller.errorMessage.value,
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.fetchRekomendasi,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        final filtered = _filteredList;
        final topItem = controller.allRekomendasi.isNotEmpty
            ? controller.allRekomendasi.first
            : null;

        return Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(20),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Cari menu...',
                  prefixIcon: const Icon(Iconsax.search_normal_1),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Iconsax.close_circle),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  )
                      : null,
                  filled: true,
                  fillColor: dark ? Colors.grey[800] : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // Filter Chips
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _filters.length,
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(filter),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _selectedFilter = filter),
                      backgroundColor:
                      dark ? Colors.grey[800] : Colors.white,
                      selectedColor: TColors.primary.withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? TColors.primary
                            : (dark ? Colors.white : Colors.black87),
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      side: BorderSide(
                        color: isSelected
                            ? TColors.primary
                            : Colors.transparent,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Statistics Card
            if (topItem != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        TColors.primary,
                        TColors.primary.withOpacity(0.7)
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        'Total Menu',
                        '${controller.allRekomendasi.length}',
                        Iconsax.box,
                      ),
                      Container(
                          width: 1,
                          height: 40,
                          color: Colors.white.withOpacity(0.3)),
                      _buildStatItem(
                        'Terlaris',
                        '${topItem.sales}',
                        Iconsax.chart,
                      ),
                      Container(
                          width: 1,
                          height: 40,
                          color: Colors.white.withOpacity(0.3)),
                      _buildStatItem(
                        'Terjual',
                        '${controller.allRekomendasi.fold(0, (sum, e) => sum + e.sales)}',
                        Iconsax.shopping_cart,
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // List
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Iconsax.search_normal,
                        size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Tidak ada menu ditemukan',
                      style: TextStyle(
                          color: Colors.grey[600], fontSize: 16),
                    ),
                  ],
                ),
              )
                  : RefreshIndicator(
                onRefresh: controller.fetchRekomendasi,
                child: ListView.builder(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return _buildCard(
                        filtered[index], dark, index + 1);
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold)),
        Text(label,
            style: TextStyle(
                color: Colors.white.withOpacity(0.9), fontSize: 12)),
      ],
    );
  }

  Widget _buildCard(MenuRekomendasi item, bool dark, int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Rank badge
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: rank <= 3
                  ? Colors.amber.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: rank <= 3 ? Colors.amber[700] : Colors.grey[600],
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Foto menu
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: item.fotoMenu.isNotEmpty
                ? CachedNetworkImage(
              imageUrl: item.fotoMenu,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                width: 60,
                height: 60,
                color: Colors.grey[200],
                child: const Icon(Iconsax.image, color: Colors.grey),
              ),
              errorWidget: (_, __, ___) => Container(
                width: 60,
                height: 60,
                color: Colors.grey[200],
                child: const Icon(Iconsax.image, color: Colors.grey),
              ),
            )
                : Container(
              width: 60,
              height: 60,
              color: TColors.primary.withOpacity(0.1),
              child: Icon(Iconsax.cake, color: TColors.primary),
            ),
          ),
          const SizedBox(width: 12),

          // Detail
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.namaMenu,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(item.hargaFormatted,
                    style: TextStyle(
                        fontSize: 14,
                        color: TColors.primary,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Iconsax.shopping_cart,
                        size: 12, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text('${item.sales} terjual',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey[600])),
                  ],
                ),
              ],
            ),
          ),

          // Kategori badge
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: TColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item.kategori,
              style: TextStyle(
                  fontSize: 11,
                  color: TColors.primary,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}