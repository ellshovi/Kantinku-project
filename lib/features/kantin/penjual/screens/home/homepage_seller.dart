import 'package:canteen/features/authentication/controllers/signin/google_sign_in_controller.dart';
import 'package:canteen/features/kantin/controllers/profile_controller.dart';
import 'package:canteen/features/kantin/penjual/controllers/seller_stats_controller.dart';
import 'package:canteen/features/kantin/penjual/screens/home/items_screen.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../../../data/repositories/menu_repository.dart';
import '../../../../../utils/constants/colors.dart';
import '../../../../../utils/constants/image_strings.dart';
import '../../../controllers/stan_controller.dart';
import '../../controllers/add_menu_controller.dart';
import '../add_menus/add_menus.dart';
import '../manage_menu/manage_menu.dart';

class HomepageSeller extends StatefulWidget {
  HomepageSeller({super.key});

  @override
  State<HomepageSeller> createState() => _HomepageSellerState();
  final ProfileController profileController = Get.find<ProfileController>();
}

class _HomepageSellerState extends State<HomepageSeller> {
  final GoogleSignInController googleSignInController = Get.put(GoogleSignInController());
  final SellerStatsController statsController = Get.find<SellerStatsController>();

  bool isStanOpen = true;
  bool isLoading = true;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final _rupiahFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<MenuRepository>()) Get.put(MenuRepository());
    if (!Get.isRegistered<ProfileController>()) Get.put(ProfileController());
    _loadStanStatus();
  }

  Future<void> _toggleStanStatus(bool value) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      setState(() => isStanOpen = value);

      await _firestore.collection('penjual').doc(user.uid).update({
        'is_open': value,
        'updated_at': FieldValue.serverTimestamp(),
      });
      // ✅ Sinkronkan StanController supaya buyer homepage ikut update
      if (Get.isRegistered<StanController>()) {
        await Get.find<StanController>().refreshStan();
      }
    } catch (e) {
      setState(() => isStanOpen = !value);
      Get.snackbar(
        'Error',
        'Gagal mengubah status stan: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _loadStanStatus() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('penjual')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        setState(() {
          isStanOpen = data['is_open'] ?? true;
          isLoading = false;
        });
      }
    } catch (_) {
      setState(() => isLoading = false);
    }
  }

  Widget _buildImageSourceOption(BuildContext context,
      {required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: TColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: TColors.primary.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: TColors.primary),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  void _showImageSourcePicker() {
    final profileCtrl = Get.find<ProfileController>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text('Pilih Foto Profil',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageSourceOption(context,
                    icon: Iconsax.camera,
                    label: 'Kamera',
                    onTap: () async {
                      Navigator.pop(context);
                      await profileCtrl.pickAndUploadImage(ImageSource.camera);
                    }),
                _buildImageSourceOption(context,
                    icon: Iconsax.gallery,
                    label: 'Galeri',
                    onTap: () async {
                      Navigator.pop(context);
                      await profileCtrl.pickAndUploadImage(ImageSource.gallery);
                    }),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      body: Column(
        children: [
          // Header gradient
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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  children: [
                    Obx(() {
                      final profileCtrl = Get.find<ProfileController>();
                      final namaStan =
                          '${profileCtrl.namaStan.value} - ${profileCtrl.userName.value}';

                      ImageProvider imageProvider;
                      if (profileCtrl.profileImageFile.value != null) {
                        imageProvider = FileImage(profileCtrl.profileImageFile.value!);
                      } else if (profileCtrl.profileImageUrl.value.isNotEmpty) {
                        imageProvider = NetworkImage(profileCtrl.profileImageUrl.value);
                      } else {
                        imageProvider = const AssetImage(TImages.profilePict);
                      }

                      return Row(
                        children: [
                          GestureDetector(
                            onTap: _showImageSourcePicker,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: CircleAvatar(radius: 28, backgroundImage: imageProvider),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  namaStan,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(Icons.circle,
                                        size: 8,
                                        color: isStanOpen
                                            ? Colors.greenAccent
                                            : Colors.redAccent),
                                    const SizedBox(width: 6),
                                    Text(
                                      isStanOpen ? 'Stan Buka' : 'Stan Tutup',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.9),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Dropdown toggle buka/tutup
                          DropdownButtonHideUnderline(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: Colors.white.withOpacity(0.5)),
                              ),
                              child: DropdownButton<bool>(
                                value: isStanOpen,
                                dropdownColor: dark ? Colors.grey[850] : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                items: [
                                  DropdownMenuItem<bool>(
                                    value: true,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.circle, size: 8, color: Colors.greenAccent),
                                        const SizedBox(width: 6),
                                        Text('Buka',
                                            style: TextStyle(
                                              color: dark ? Colors.white : Colors.black87,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            )),
                                      ],
                                    ),
                                  ),
                                  DropdownMenuItem<bool>(
                                    value: false,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.circle, size: 8, color: Colors.redAccent),
                                        const SizedBox(width: 6),
                                        Text('Tutup',
                                            style: TextStyle(
                                              color: dark ? Colors.white : Colors.black87,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            )),
                                      ],
                                    ),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) _toggleStanStatus(value);
                                },
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),

          // Scrollable content
          Expanded(
            child: Obx(() {
              if (statsController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              return RefreshIndicator(
                onRefresh: statsController.loadAll,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),

                      // Stat cards baris 1: Penjualan & Pesanan Pending
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                context: context,
                                icon: Iconsax.money_send,
                                title: 'Penjualan',
                                value: _rupiahFormat.format(
                                    statsController.totalPenjualanHariIni.value),
                                subtitle: 'Hari ini',
                                color: Colors.blue,
                                dark: dark,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                context: context,
                                icon: Iconsax.shopping_cart,
                                title: 'Pesanan',
                                value: '${statsController.jumlahPesananPending.value}',
                                subtitle: 'Pending',
                                color: Colors.orange,
                                dark: dark,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Stat cards baris 2: Menu tersedia
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                context: context,
                                icon: Iconsax.box,
                                title: 'Menu',
                                value: '${statsController.jumlahMenuTersedia.value}',
                                subtitle: 'Tersedia',
                                color: Colors.green,
                                dark: dark,
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Placeholder card — bisa diisi rating nanti
                            Expanded(
                              child: _buildStatCard(
                                context: context,
                                icon: Iconsax.star_1,
                                title: 'Rating',
                                value: '-',
                                subtitle: 'Belum ada',
                                color: Colors.amber,
                                dark: dark,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Quick Actions
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'Aksi Cepat',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge!
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            // homepage_seller.dart
                            Expanded(
                              child: _buildQuickActionButton(
                                context: context,
                                icon: Iconsax.add_circle,
                                label: 'Tambah Menu',
                                color: TColors.primary,
                                dark: dark,
                                onTap: () {
                                  // Bersihkan controller lama jika ada
                                  if (Get.isRegistered<AddMenuController>()) {
                                    Get.delete<AddMenuController>(force: true);
                                  }
                                  Get.to(
                                        () => const AddMenus(),
                                    binding: BindingsBuilder(() {
                                      Get.put(AddMenuController());
                                    }),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildQuickActionButton(
                                context: context,
                                icon: Iconsax.clipboard_text,
                                label: 'Kelola Menu',
                                color: Colors.orange,
                                dark: dark,
                                onTap: () => Get.to(() => const ManageMenuScreen()),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Menu Terlaris
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Menu Terlaris',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                            TextButton(
                              onPressed: () => Get.to(() => const ManageMenuScreen()),
                              child: const Text('Lihat Semua'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (statsController.menuTerlaris.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            'Belum ada data penjualan.',
                            style: TextStyle(color: Colors.grey[500], fontSize: 13),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: statsController.menuTerlaris.length,
                          itemBuilder: (context, index) {
                            final menu = statsController.menuTerlaris[index];
                            return _buildMenuCard(
                              context: context,
                              name: menu.nama,
                              price: _rupiahFormat.format(menu.harga),
                              stock: menu.stok,
                              sales: menu.terjual,
                              dark: dark,
                              // ✅ Sesudah
                              onTap: () async {
                                final menuModel = await Get.find<MenuRepository>()
                                    .getMenuById(menu.id);
                                if (menuModel != null) {
                                  Get.to(() => ItemsScreen(
                                    model: menuModel,
                                    terjual: menu.terjual,  // dari MenuStat
                                  ));
                                }
                              },
                            );
                          },
                        ),


                      const SizedBox(height: 32),

                      // Pesanan Terbaru
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'Pesanan Terbaru',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge!
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (statsController.pesananTerbaru.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            'Belum ada pesanan hari ini.',
                            style: TextStyle(color: Colors.grey[500], fontSize: 13),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: statsController.pesananTerbaru.length,
                          itemBuilder: (context, index) {
                            final order = statsController.pesananTerbaru[index];
                            return _buildOrderCard(
                              context: context,
                              orderId: order.orderNumber,
                              customerName: order.pembeliName,
                              items: '${order.items.length} item',
                              total: _rupiahFormat.format(order.totalHarga),
                              status: order.status.name,
                              dark: dark,
                            );
                          },
                        ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required bool dark,
  }) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required bool dark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: dark ? Colors.grey[800] : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: dark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required BuildContext context,
    required String name,
    required String price,
    required int stock,
    required int sales,
    required bool dark,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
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
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  color: TColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Iconsax.cake, color: TColors.primary, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(price,
                        style: const TextStyle(
                            fontSize: 14, color: TColors.primary, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Iconsax.box, size: 12, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text('Stok: $stock',
                            style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                        const SizedBox(width: 12),
                        Icon(Iconsax.shopping_cart, size: 12, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text('Terjual: $sales',
                            style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Iconsax.arrow_right_3, color: Colors.grey[400], size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard({
    required BuildContext context,
    required String orderId,
    required String customerName,
    required String items,
    required String total,
    required String status,
    required bool dark,
  }) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (status) {
      case 'menungguKonfirmasi':
        statusColor = Colors.orange;
        statusText = 'Pending';
        statusIcon = Iconsax.clock;
        break;
      case 'dikonfirmasi':
      case 'sedangDisiapkan':
        statusColor = Colors.blue;
        statusText = 'Diproses';
        statusIcon = Iconsax.refresh;
        break;
      case 'siapDiambil':
        statusColor = Colors.green;
        statusText = 'Siap';
        statusIcon = Iconsax.tick_circle;
        break;
      case 'selesai':
        statusColor = Colors.teal;
        statusText = 'Selesai';
        statusIcon = Iconsax.tick_circle;
        break;
      case 'dibatalkan':
        statusColor = Colors.red;
        statusText = 'Dibatalkan';
        statusIcon = Iconsax.close_circle;
        break;
      default:
        statusColor = Colors.grey;
        statusText = status;
        statusIcon = Iconsax.info_circle;
    }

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
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(orderId,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(customerName,
                        style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 12, color: statusColor),
                    const SizedBox(width: 4),
                    Text(statusText,
                        style: TextStyle(
                            fontSize: 11, color: statusColor, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(items, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              Text(total,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold, color: TColors.primary)),
            ],
          ),
        ],
      ),
    );
  }
}
