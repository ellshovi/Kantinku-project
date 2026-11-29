import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../../utils/constants/colors.dart';
import '../../../../../utils/helpers/helper_functions.dart';

class RekomendasiPesanan extends StatefulWidget {
  const RekomendasiPesanan({super.key});

  @override
  State<RekomendasiPesanan> createState() => _RekomendasiPesananState();
}

class _RekomendasiPesananState extends State<RekomendasiPesanan> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'Semua';

  bool isSaving = false;

  final List<String> _filters = ['Semua', 'Terlaris', 'Rating Tinggi', 'Terbaru'];

  // Sample data - replace with actual data from Firebase
  final List<Map<String, dynamic>> _recommendations = [
    {
      'name': 'Nasi Goreng Spesial',
      'category': 'Makanan',
      'price': 'Rp 15.000',
      'sales': 245,
      'rating': 4.8,
      'image': Iconsax.cake,
      'color': Colors.orange,
    },
    {
      'name': 'Es Teh Manis',
      'category': 'Minuman',
      'price': 'Rp 5.000',
      'sales': 432,
      'rating': 4.9,
      'image': Iconsax.coffee,
      'color': Colors.blue,
    },
    {
      'name': 'Ayam Geprek',
      'category': 'Makanan',
      'price': 'Rp 18.000',
      'sales': 198,
      'rating': 4.7,
      'image': Iconsax.cake,
      'color': Colors.red,
    },
    {
      'name': 'Jus Alpukat',
      'category': 'Minuman',
      'price': 'Rp 10.000',
      'sales': 156,
      'rating': 4.6,
      'image': Iconsax.coffee,
      'color': Colors.green,
    },
    {
      'name': 'Mie Ayam',
      'category': 'Makanan',
      'price': 'Rp 12.000',
      'sales': 287,
      'rating': 4.8,
      'image': Iconsax.cake,
      'color': Colors.amber,
    },
  ];

  List<Map<String, dynamic>> get _filteredRecommendations {
    List<Map<String, dynamic>> filtered = List.from(_recommendations);

    // Apply search filter
    if (_searchController.text.isNotEmpty) {
      filtered = filtered.where((item) {
        return item['name']
            .toString()
            .toLowerCase()
            .contains(_searchController.text.toLowerCase());
      }).toList();
    }

    // Apply sort filter
    switch (_selectedFilter) {
      case 'Terlaris':
        filtered.sort((a, b) => (b['sales'] as int).compareTo(a['sales'] as int));
        break;
      case 'Rating Tinggi':
        filtered.sort((a, b) => (b['rating'] as double).compareTo(a['rating'] as double));
        break;
      case 'Terbaru':
      // Assuming most recent items are at the end
        filtered = filtered.reversed.toList();
        break;
    }

    return filtered;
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
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [TColors.primary, TColors.primary.withOpacity(0.8)],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 30, 16, 35),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: isSaving ? null : () => Get.back(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20,
                        ),
                        padding: const EdgeInsets.all(8),
                        constraints: const BoxConstraints(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rekomendasi Pesanan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() {}),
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
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                    backgroundColor: dark ? Colors.grey[800] : Colors.white,
                    selectedColor: TColors.primary.withOpacity(0.2),
                    labelStyle: TextStyle(
                      color: isSelected ? TColors.primary : (dark ? Colors.white : Colors.black87),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    side: BorderSide(
                      color: isSelected ? TColors.primary : Colors.transparent,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Statistics Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [TColors.primary, TColors.primary.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Total Menu', '${_recommendations.length}', Iconsax.box),
                  Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
                  _buildStatItem('Terlaris', '${_recommendations[0]['sales']}', Iconsax.chart),
                  Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
                  _buildStatItem('Rating', '${_recommendations[0]['rating']}', Iconsax.star_1),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Recommendations List
          Expanded(
            child: _filteredRecommendations.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.search_normal, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Tidak ada menu ditemukan',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _filteredRecommendations.length,
              itemBuilder: (context, index) {
                final item = _filteredRecommendations[index];
                return _buildRecommendationCard(item, dark, index + 1);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationCard(Map<String, dynamic> item, bool dark, int rank) {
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
          // Rank Badge
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: rank <= 3 ? Colors.amber.withOpacity(0.2) : Colors.grey.withOpacity(0.1),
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

          // Icon
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: (item['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item['image'] as IconData,
              color: item['color'] as Color,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item['price'],
                  style: TextStyle(
                    fontSize: 14,
                    color: TColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Iconsax.shopping_cart, size: 12, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${item['sales']} terjual',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 12),
                    Icon(Iconsax.star_1, size: 12, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      '${item['rating']}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Category Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: TColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item['category'],
              style: TextStyle(
                fontSize: 11,
                color: TColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}