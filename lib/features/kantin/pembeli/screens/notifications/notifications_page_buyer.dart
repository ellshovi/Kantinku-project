import 'package:canteen/data/models/order_model.dart';
import 'package:canteen/data/repositories/order_repository.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class NotificationsPageBuyer extends StatefulWidget {
  const NotificationsPageBuyer({super.key});

  @override
  State<NotificationsPageBuyer> createState() => _NotificationsPageBuyerState();
}

class _NotificationsPageBuyerState extends State<NotificationsPageBuyer> {
  final OrderRepository _orderRepository = Get.find<OrderRepository>();
  List<OrderModel> activeOrders = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadActiveOrders();
  }

  Future<void> _loadActiveOrders() async {
    setState(() { isLoading = true; errorMessage = null; });
    try {
      final all = await _orderRepository.getOrdersByPembeli();
      // Notifikasi = pesanan yang masih aktif (belum selesai/dibatalkan)
      setState(() {
        activeOrders = all.where((o) =>
        o.status != OrderStatus.selesai &&
            o.status != OrderStatus.dibatalkan
        ).toList();
      });
    } catch (e) {
      setState(() => errorMessage = e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  String _statusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi: return 'Menunggu Konfirmasi';
      case OrderStatus.dikonfirmasi: return 'Dikonfirmasi';
      case OrderStatus.sedangDisiapkan: return 'Sedang Disiapkan';
      case OrderStatus.siapDiambil: return 'Siap Diambil!';
      case OrderStatus.selesai: return 'Selesai';
      case OrderStatus.dibatalkan: return 'Dibatalkan';
    }
  }

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi: return Colors.orange;
      case OrderStatus.dikonfirmasi: return Colors.blue;
      case OrderStatus.sedangDisiapkan: return Colors.purple;
      case OrderStatus.siapDiambil: return Colors.green;
      case OrderStatus.selesai: return Colors.grey;
      case OrderStatus.dibatalkan: return Colors.red;
    }
  }

  IconData _statusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi: return Iconsax.clock;
      case OrderStatus.dikonfirmasi: return Iconsax.tick_circle;
      case OrderStatus.sedangDisiapkan: return Iconsax.shop;
      case OrderStatus.siapDiambil: return Iconsax.bag_tick;
      case OrderStatus.selesai: return Iconsax.tick_square;
      case OrderStatus.dibatalkan: return Iconsax.close_circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? const Color.fromRGBO(18, 18, 18, 1) : Colors.grey[50],
      body: Column(
        children: [
          // Header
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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Iconsax.notification, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifikasi',
                            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                              color: Colors.white, fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Status pesanan aktif kamu',
                            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _loadActiveOrders,
                      icon: const Icon(Iconsax.refresh, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Gagal memuat: $errorMessage'),
                        ElevatedButton(
                          onPressed: _loadActiveOrders,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  )
                : activeOrders.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.notification_circle4, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Tidak ada pesanan aktif',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pesanan yang sedang diproses\nakan muncul di sini',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[500], fontSize: 13),
                  ),
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh: _loadActiveOrders,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: activeOrders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final order = activeOrders[index];
                  final color = _statusColor(order.status);
                  return Container(
                    decoration: BoxDecoration(
                      color: dark ? const Color.fromRGBO(28, 28, 28, 1) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withOpacity(0.3), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(dark ? 0.2 : 0.05),
                          blurRadius: 10, offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(_statusIcon(order.status), color: color, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.namaStan.isNotEmpty
                                    ? order.namaStan
                                    : order.orderNumber,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                order.orderNumber,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey[500],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  _statusLabel(order.status),
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Rp${order.totalHarga}',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold, color: TColors.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('HH:mm').format(order.createdAt),
                              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}