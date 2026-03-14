import 'package:canteen/common/widgets/loaders/loading_animations.dart';
import 'package:canteen/features/authentication/controllers/signin/google_sign_in_controller.dart';
import 'package:canteen/features/kantin/pembeli/screens/home/refund/refund_screen.dart';
import 'package:canteen/features/kantin/pembeli/screens/home/saldo/isi_saldo_screen.dart';
import 'package:canteen/features/kantin/pembeli/models/category_model.dart';
import 'package:canteen/features/kantin/pembeli/screens/carts/cart_screen.dart';
import 'package:canteen/features/kantin/controllers/stan_controller.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../../utils/constants/colors.dart';
import '../../controllers/cart_controller.dart';
import '../../widgets/product_widget/product_stan.dart';

class HomepageBuyer extends StatefulWidget {
  const HomepageBuyer({super.key});

  @override
  State<HomepageBuyer> createState() => _HomepageBuyerState();
}

class _HomepageBuyerState extends State<HomepageBuyer> {
  late final List<CategoryModel> categories;
  final CartController cartController = Get.put(CartController());
  final GoogleSignInController googleSignInController =
  Get.put(GoogleSignInController());
  final StanController stanController = Get.put(StanController());

  // Search controller dan state
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  // Cache untuk menyimpan data menu
  Map<String, List<String>> stanMenuCache = {};
  bool isLoadingMenu = false;

  @override
  void initState() {
    super.initState();
    initCategories();
    loadAllMenus();
  }

  void initCategories() {
    categories = CategoryModel.categories;
  }

  // Load semua menu dari Firestore
  Future<void> loadAllMenus() async {
    if (isLoadingMenu) return;

    try {
      setState(() => isLoadingMenu = true);

      final FirebaseFirestore db = FirebaseFirestore.instance;

      // Ambil semua items dari db_kantin/Makanan/items
      final itemsSnapshot = await db
          .collection('db_kantin')
          .doc('Makanan')
          .collection('items')
          .get();

      // Fallback: Cek juga collection menus jika ada
      final menusSnapshot = await db.collection('menus').get();

      Map<String, List<String>> tempCache = {};

      // Process items dari db_kantin
      for (var doc in itemsSnapshot.docs) {
        final data = doc.data();
        final penjualId = data['penjual_id'] as String?;
        final itemTitle = (data['title'] as String?)?.toLowerCase() ?? '';

        if (penjualId != null && itemTitle.isNotEmpty) {
          if (!tempCache.containsKey(penjualId)) {
            tempCache[penjualId] = [];
          }
          tempCache[penjualId]!.add(itemTitle);
        }
      }

      // Process dari collection menus (fallback)
      for (var doc in menusSnapshot.docs) {
        final data = doc.data();
        final penjualId = data['sellerUID'] as String?;
        final menuTitle = (data['menuTitle'] as String?)?.toLowerCase() ?? '';

        if (penjualId != null && menuTitle.isNotEmpty) {
          if (!tempCache.containsKey(penjualId)) {
            tempCache[penjualId] = [];
          }
          if (!tempCache[penjualId]!.contains(menuTitle)) {
            tempCache[penjualId]!.add(menuTitle);
          }
        }
      }

      setState(() {
        stanMenuCache = tempCache;
        isLoadingMenu = false;
      });

      print('✅ Menu cache loaded: ${stanMenuCache.length} stan dengan menu');

    } catch (e) {
      print('❌ Error loading menus: $e');
      setState(() => isLoadingMenu = false);
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      body: Column(
        children: [
          /// Fixed Header
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  TColors.primary,
                  TColors.primary.withOpacity(0.8),
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Iconsax.location5,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Lokasi Pengambilan',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 11,
                            ),
                          ),
                          const Text(
                            'Kantin Universitas',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: () => Get.to(() => const CartScreen()),
                            icon: const Icon(
                              CupertinoIcons.cart_fill,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Obx(() {
                          if (cartController.cartItems.isEmpty) {
                            return const SizedBox();
                          }
                          return Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                                border:
                                Border.all(color: Colors.white, width: 2),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 20,
                                minHeight: 20,
                              ),
                              child: Center(
                                child: Text(
                                  cartController.cartItems.length.toString(),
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
          ),

          /// Scrollable Content
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await stanController.refreshStan();
                await loadAllMenus(); // Refresh menu cache juga
              },
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header dengan nama user
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, Selamat Datang 👋',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall!
                                .copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Mau pesan apa hari ini?',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// Search Bar dengan functionality
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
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
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: searchController,
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value.toLowerCase();
                            });
                          },
                          style: TextStyle(
                            color: dark
                                ? Colors.white.withOpacity(0.87)
                                : Colors.black,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Cari stan atau makanan...',
                            hintStyle: TextStyle(
                                color:
                                dark ? Colors.grey[500] : Colors.grey[600]),
                            prefixIcon: Icon(
                              Iconsax.search_normal_1,
                              color: dark ? Colors.grey[400] : Colors.grey[600],
                            ),
                            suffixIcon: searchQuery.isNotEmpty
                                ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: dark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                              onPressed: () {
                                searchController.clear();
                                setState(() {
                                  searchQuery = '';
                                });
                              },
                            )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// Saldo Card
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              TColors.primary,
                              TColors.primary.withOpacity(0.7),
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
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Saldo Kamu',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Rp 50.000',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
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
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildActionButton(
                                      icon: Iconsax.wallet_add,
                                      label: 'Isi Saldo',
                                      onTap: () =>
                                          Get.to(() => const IsiSaldoScreen()),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildActionButton(
                                      icon: Iconsax.money_recive,
                                      label: 'Refund',
                                      onTap: () =>
                                          Get.to(() => const RefundScreen()),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    /// Kategori Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Kategori',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text('Lihat Semua'),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// Categories dengan scroll horizontal dan icon
                    SizedBox(
                      height: 110,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: CategoryModel.categories.length,
                        itemBuilder: (context, index) {
                          final category = CategoryModel.categories[index];

                          /// Mapping icon untuk setiap kategori
                          IconData categoryIcon;
                          Color iconColor;

                          if (category.title
                              .toLowerCase()
                              .contains('makanan')) {
                            categoryIcon = Iconsax.cake;
                            iconColor = Colors.orange;
                          } else if (category.title
                              .toLowerCase()
                              .contains('minuman')) {
                            categoryIcon = Iconsax.coffee;
                            iconColor = Colors.blue;
                          } else if (category.title
                              .toLowerCase()
                              .contains('camilan')) {
                            categoryIcon = Iconsax.cake;
                            iconColor = Colors.pink;
                          } else {
                            categoryIcon = Iconsax.category;
                            iconColor = TColors.primary;
                          }

                          return Container(
                            width: 85,
                            margin: const EdgeInsets.only(right: 16),
                            child: Column(
                              children: [
                                /// Kategori Container
                                Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    color: dark
                                        ? const Color.fromRGBO(28, 28, 28, 1)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withOpacity(dark ? 0.3 : 0.08),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    categoryIcon,
                                    color: iconColor,
                                    size: 32,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  category.title,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 32),

                    /// Stan Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'Stan Tersedia',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge!
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// Grid Stan dengan data dari database dan search functionality
                    Obx(() {
                      if (stanController.isLoading.value) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(40.0),
                            child: FoodLoadingAnimation(),
                          ),
                        );
                      }

                      if (stanController.allStan.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(40.0),
                            child: Column(
                              children: [
                                Icon(
                                  Iconsax.shop,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Belum ada stan tersedia',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      // Filter stan berdasarkan nama stan ATAU nama menu/makanan
                      final filteredStan = stanController.allStan.where((stan) {
                        if (searchQuery.isEmpty) return true;

                        // 1. Cek apakah nama stan mengandung search query
                        bool matchStanName = stan.namaStan
                            .toLowerCase()
                            .contains(searchQuery);

                        // 2. Cek apakah ada menu yang mengandung search query
                        bool matchMenuName = false;
                        if (stanMenuCache.containsKey(stan.penjualId)) {
                          final menuList = stanMenuCache[stan.penjualId]!;
                          matchMenuName = menuList.any((menuName) =>
                              menuName.contains(searchQuery)
                          );
                        }

                        return matchStanName || matchMenuName;
                      }).toList();

                      /// Tampilkan pesan jika tidak ada hasil pencarian
                      if (filteredStan.isEmpty && searchQuery.isNotEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(40.0),
                            child: Column(
                              children: [
                                Icon(
                                  Iconsax.search_normal,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Stan tidak ditemukan',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Coba kata kunci lain',
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.75,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                          itemCount: filteredStan.length,
                          itemBuilder: (context, index) {
                            final stan = filteredStan[index];

                            return Opacity(
                              opacity: stan.isOpen ? 1.0 : 0.6,
                              child: InkWell(
                                onTap: stan.isOpen
                                    ? () => Get.to(() => ProductStanPage(
                                  penjualId: stan.penjualId,
                                  namaStan: stan.namaStan,
                                ))
                                    : () {
                                  Get.dialog(
                                    Dialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(24),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(16),
                                              decoration: BoxDecoration(
                                                color: Colors.orange.withOpacity(0.1),
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Iconsax.info_circle,
                                                color: Colors.orange,
                                                size: 48,
                                              ),
                                            ),
                                            const SizedBox(height: 20),
                                            Text(
                                              'Stan Sedang Tutup',
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: dark ? Colors.white : Colors.black87,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              '${stan.namaStan} sedang tidak buka saat ini. Silakan coba lagi nanti.',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey[600],
                                                height: 1.5,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            const SizedBox(height: 24),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                onPressed: () => Get.back(),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.orange,
                                                  foregroundColor: Colors.white,
                                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  elevation: 0,
                                                ),
                                                child: const Text(
                                                  'Mengerti',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    barrierDismissible: true,
                                  );
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: dark
                                        ? Colors.grey[800]
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: stan.isOpen
                                        ? null
                                        : Border.all(
                                      color:
                                      Colors.red.withOpacity(0.08),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 15,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                      children: [
                                        /// Gambar stan atau icon
                                        (stan.imageUrl ?? '').isNotEmpty
                                            ? ClipRRect(
                                          borderRadius:
                                          BorderRadius.circular(50),
                                          child: CachedNetworkImage(
                                            imageUrl: stan.imageUrl ?? '',
                                            width: 70,
                                            height: 70,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) =>
                                                Container(
                                                  width: 70,
                                                  height: 70,
                                                  decoration: BoxDecoration(
                                                    color: TColors.primary
                                                        .withOpacity(0.1),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Center(
                                                    child: SizedBox(
                                                      width: 24,
                                                      height: 24,
                                                      child:
                                                      FoodLoadingAnimation(),
                                                    ),
                                                  ),
                                                ),
                                            errorWidget:
                                                (context, url, error) =>
                                                Container(
                                                  width: 70,
                                                  height: 70,
                                                  decoration: BoxDecoration(
                                                    color: TColors.primary
                                                        .withOpacity(0.1),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Iconsax.shop5,
                                                    size: 35,
                                                    color: TColors.primary,
                                                  ),
                                                ),
                                          ),
                                        )
                                            : Container(
                                          width: 70,
                                          height: 70,
                                          decoration: BoxDecoration(
                                            color: TColors.primary
                                                .withOpacity(0.1),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Iconsax.shop5,
                                            size: 35,
                                            color: TColors.primary,
                                          ),
                                        ),
                                        const SizedBox(height: 12),

                                        /// Nama Stan
                                        Text(
                                          stan.namaStan,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: stan.isOpen
                                                ? null
                                                : (dark
                                                ? Colors.grey[500]
                                                : Colors.grey[600]),
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),

                                        /// Jumlah Menu
                                        Text(
                                          '${stan.jumlahMenu} Menu',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 8),

                                        /// Status Badge
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: stan.isOpen
                                                ? Colors.green.withOpacity(0.1)
                                                : Colors.red.withOpacity(0.1),
                                            borderRadius:
                                            BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.circle,
                                                size: 8,
                                                color: stan.isOpen
                                                    ? Colors.green
                                                    : Colors.red,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                stan.isOpen
                                                    ? 'Buka'
                                                    : 'Tutup',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: stan.isOpen
                                                      ? Colors.green
                                                      : Colors.red,
                                                  fontWeight: FontWeight.w600,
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
                            );
                          },
                        ),
                      );
                    }),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}