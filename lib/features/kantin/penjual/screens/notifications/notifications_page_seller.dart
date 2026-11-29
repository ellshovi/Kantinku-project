import 'package:canteen/data/models/notification_item.dart';
import 'package:canteen/data/models/order_model.dart';
import 'package:canteen/data/repositories/order_repository.dart';
import 'package:canteen/data/repositories/user_repository.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../orders/order_detail_seller_screen.dart';

class NotificationsPageSeller extends StatefulWidget {
  const NotificationsPageSeller({super.key});  // ✅ tidak perlu parameter lagi

  @override
  State<NotificationsPageSeller> createState() => _NotificationsPageSellerState();
}

class _NotificationsPageSellerState extends State<NotificationsPageSeller> {
  final OrderRepository _orderRepository = Get.find<OrderRepository>();
  final UserRepository _userRepository = UserRepository.instance;

  String selectedFilter = 'Semua';
  final List<String> filters = ['Semua', 'Belum Dibaca', 'Sudah Dibaca'];

  List<NotificationItem> _notifications = [];
  String _username = '';
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() { isLoading = true; errorMessage = null; });
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) throw Exception('User tidak ditemukan');

      // Fetch username dan orders secara bersamaan
      final results = await Future.wait([
        _userRepository.getUserById(userId),
        _orderRepository.getOrdersByPenjual(),  // sesuaikan nama method
      ]);

      final user = results[0] as dynamic;
      final orders = results[1] as List<OrderModel>;

      // Konversi orders ke NotificationItem
      // Hanya pesanan aktif (belum selesai/dibatalkan)
      final notifications = orders
          .where((o) =>
      o.status != OrderStatus.selesai &&
          o.status != OrderStatus.dibatalkan)
          .map((o) => NotificationItem.fromOrder(o))
          .toList();

      // Urutkan dari terbaru
      notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      setState(() {
        _username = user?.userName ?? 'Penjual';
        _notifications = notifications;
      });
    } catch (e) {
      setState(() => errorMessage = e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  List<NotificationItem> get filteredNotifications {
    if (selectedFilter == 'Belum Dibaca') {
      return _notifications.where((n) => !n.isRead).toList();
    } else if (selectedFilter == 'Sudah Dibaca') {
      return _notifications.where((n) => n.isRead).toList();
    }
    return _notifications;
  }

  Map<String, List<NotificationItem>> get groupedNotifications {
    final orderKeys = ['Hari Ini', 'Kemarin', 'Minggu Ini', 'Bulan Ini', 'Lebih Lama'];
    final Map<String, List<NotificationItem>> grouped = {};

    for (var notification in filteredNotifications) {
      final key = NotificationItem.groupKey(notification.timestamp);
      grouped.putIfAbsent(key, () => []).add(notification);
    }

    final Map<String, List<NotificationItem>> sorted = {};
    for (final key in orderKeys) {
      if (grouped.containsKey(key)) {
        sorted[key] = grouped[key]!;
      }
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Gagal memuat: $errorMessage'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      )
          : Column(
        children: [
          // Header
          _buildHeader(context, dark, unreadCount),

          // Content
          Expanded(
            child: filteredNotifications.isEmpty
                ? _buildEmptyState(dark)
                : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: groupedNotifications.length,
                itemBuilder: (context, groupIndex) {
                  final entries = groupedNotifications.entries.toList();
                  final groupKey = entries[groupIndex].key;
                  final groupItems = entries[groupIndex].value;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: 12,
                          top: groupIndex == 0 ? 0 : 16,
                        ),
                        child: Text(
                          groupKey,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: dark ? Colors.grey[400] : Colors.grey[700],
                          ),
                        ),
                      ),
                      ...groupItems.map((n) => _buildNotificationCard(n, dark)),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool dark, int unreadCount) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [TColors.primary, TColors.primary.withOpacity(0.8)],
        ),
        boxShadow: [
          BoxShadow(
            color: TColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        const Icon(Iconsax.notification, color: Colors.white, size: 24),
                        if (unreadCount > 0)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, $_username!',  // ✅ dari Firestore
                          style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          unreadCount > 0
                              ? '$unreadCount notifikasi belum dibaca'
                              : 'Semua notifikasi sudah dibaca',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        for (var n in _notifications) {
                          n.isRead = true;
                        }
                      });
                    },
                    icon: const Icon(Iconsax.tick_square, color: Colors.white),
                    tooltip: 'Tandai semua dibaca',
                  ),
                ],
              ),
            ),

            // Filter Chips
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: filters.map((filter) {
                    final isSelected = selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () => setState(() => selectedFilter = filter),
                        borderRadius: BorderRadius.circular(20),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: isSelected
                                ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))]
                                : [],
                          ),
                          child: Text(
                            filter,
                            style: TextStyle(
                              color: isSelected ? TColors.primary : Colors.white,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(NotificationItem notification, bool dark) {
    final bool isTunai = notification.paymentMethod == PaymentMethod.tunai;
    final bool sudahDibayar = notification.paymentStatus == PaymentStatus.sudahDibayar;
    final bool menunggu = notification.status == OrderStatus.menungguKonfirmasi;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: !notification.isRead
              ? TColors.primary.withOpacity(0.3)
              : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(dark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(                          // ← root adalah Column
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // === Baris 1: Order ID + unread dot ===
          Row(
            children: [
              Expanded(
                child: Text(
                  notification.orderNumber,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: dark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              if (!notification.isRead)
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: TColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),         // ← SizedBox di Column, bukan Row

          // === Nama pembeli ===
          Text(
            notification.pembeliName,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: dark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 10),

          // === Badge status + metode bayar ===
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildBadge(
                icon: notification.statusIcon,
                label: notification.statusLabel,
                color: notification.statusColor,
              ),
              _buildBadge(
                icon: isTunai ? Iconsax.money : Iconsax.wallet,
                label: isTunai ? 'Tunai' : 'Saldo',
                color: isTunai ? Colors.green : Colors.blue,
              ),
              if (sudahDibayar)
                _buildBadge(
                  icon: Iconsax.tick_circle,
                  label: 'Sudah Dibayar',
                  color: Colors.teal,
                ),
            ],
          ),

          // === Catatan opsional ===
          if (notification.catatan != null && notification.catatan!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              notification.catatan!,
              style: TextStyle(
                fontSize: 12,
                color: dark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
          const SizedBox(height: 8),

          // === Waktu ===
          Row(
            children: [
              Icon(Iconsax.clock,
                  size: 12,
                  color: dark ? Colors.grey[400] : Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                notification.timeAgo,
                style: TextStyle(
                  fontSize: 12,
                  color: dark ? Colors.grey[400] : Colors.grey[500],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // === Tombol aksi ===
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() => notification.isRead = true);
                    Get.to(() => OrderDetailSellerScreen(orderId: notification.id));
                  },
                  icon: const Icon(Iconsax.eye, size: 15),
                  label: const Text('Lihat Detail',
                      style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: TColors.primary,
                    side: BorderSide(color: TColors.primary.withOpacity(0.4)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              if (menunggu)
                const SizedBox(width: 8),
              if (menunggu)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _konfirmasiPesanan(notification),
                    icon: const Icon(Iconsax.tick_circle, size: 15),
                    label: const Text('Konfirmasi',
                        style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _konfirmasiPesanan(NotificationItem notification) async {
    try {
      // Update Firestore
      await _orderRepository.updateOrderStatus(
        notification.id,
        OrderStatus.dikonfirmasi,
      );

      // Update lokal supaya UI langsung berubah
      final idx = _notifications.indexWhere((n) => n.id == notification.id);
      if (idx != -1) {
        setState(() {
          _notifications[idx] = _notifications[idx].copyWith(
            status: OrderStatus.dikonfirmasi,
            isRead: true,
          );
        });
      }

      Get.snackbar(
        'Berhasil',
        'Pesanan ${notification.orderNumber} dikonfirmasi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        icon: const Icon(Iconsax.tick_circle, color: Colors.white),
      );
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Tidak bisa konfirmasi: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Widget _buildEmptyState(bool dark) {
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
            child: Icon(Iconsax.notification_bing, size: 64, color: TColors.primary),
          ),
          const SizedBox(height: 24),
          Text(
            'Tidak Ada Notifikasi',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: dark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Notifikasi pesanan akan muncul di sini',
            style: TextStyle(fontSize: 14, color: dark ? Colors.grey[400] : Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}