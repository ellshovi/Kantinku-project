// lib/features/kantin/penjual/screens/orders/order_detail_seller_screen.dart

import 'package:canteen/data/models/order_model.dart';
import 'package:canteen/data/repositories/order_repository.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class OrderDetailSellerScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailSellerScreen({super.key, required this.orderId});

  @override
  State<OrderDetailSellerScreen> createState() =>
      _OrderDetailSellerScreenState();
}

class _OrderDetailSellerScreenState extends State<OrderDetailSellerScreen> {
  final OrderRepository _orderRepository = Get.find<OrderRepository>();

  OrderModel? _order;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final order = await _orderRepository.getOrderById(widget.orderId);
      if (order == null) throw Exception('Pesanan tidak ditemukan');
      setState(() => _order = order);
    } catch (e) {
      setState(() => errorMessage = e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _updateStatus(OrderStatus newStatus) async {
    try {
      await _orderRepository.updateOrderStatus(widget.orderId, newStatus);
      await _loadOrder(); // refresh
      Get.snackbar(
        'Berhasil',
        'Status pesanan diperbarui',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _updatePaymentStatus(PaymentStatus status) async {
    try {
      await _orderRepository.updatePaymentStatus(widget.orderId, status);
      await _loadOrder(); // refresh UI
      Get.snackbar(
        'Berhasil',
        'Status pembayaran diperbarui',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          _order?.orderNumber ?? 'Detail Pesanan',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        backgroundColor: TColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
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
              onPressed: _loadOrder,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      )
          : _buildContent(dark),
    );
  }

  Widget _buildContent(bool dark) {
    final order = _order!;
    final currencyFormat =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // === Status Card ===
          _buildStatusCard(order, dark),
          const SizedBox(height: 16),

          // === Info Pembeli ===
          _buildSectionCard(
            dark: dark,
            title: 'Informasi Pembeli',
            icon: Iconsax.user,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Nama', order.pembeliName, dark),
                _buildInfoRow(
                  'Waktu Pesan',
                  DateFormat('dd MMM yyyy, HH:mm')
                      .format(order.createdAt),
                  dark,
                ),
                if (order.catatan != null && order.catatan!.isNotEmpty)
                  _buildInfoRow('Catatan', order.catatan!, dark),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // === Daftar Item ===
          _buildSectionCard(
            dark: dark,
            title: 'Item Pesanan',
            icon: Iconsax.bag,
            child: Column(
              children: [
                ...order.items.map((item) => _buildOrderItem(item, dark, currencyFormat)),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: dark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      currencyFormat.format(order.totalHarga),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: TColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // === Pembayaran ===
          _buildSectionCard(
            dark: dark,
            title: 'Pembayaran',
            icon: Iconsax.wallet,
            child: Column(
              children: [
                _buildInfoRow(
                  'Metode',
                  order.paymentMethod == PaymentMethod.tunai ? 'Tunai' : 'Saldo',
                  dark,
                ),
                _buildInfoRow(
                  'Status',
                  order.paymentStatus == PaymentStatus.sudahDibayar
                      ? 'Sudah Dibayar'
                      : 'Belum Dibayar',
                  dark,
                  valueColor: order.paymentStatus == PaymentStatus.sudahDibayar
                      ? Colors.green
                      : Colors.orange,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // === Tombol Aksi ===
          _buildActionButtons(order),
        ],
      ),
    );
  }

  Widget _buildStatusCard(OrderModel order, bool dark) {
    final statusColors = {
      OrderStatus.menungguKonfirmasi: Colors.orange,
      OrderStatus.dikonfirmasi: Colors.blue,
      OrderStatus.sedangDisiapkan: Colors.purple,
      OrderStatus.siapDiambil: Colors.green,
      OrderStatus.selesai: Colors.grey,
      OrderStatus.dibatalkan: Colors.red,
    };
    final statusLabels = {
      OrderStatus.menungguKonfirmasi: 'Menunggu Konfirmasi',
      OrderStatus.dikonfirmasi: 'Dikonfirmasi',
      OrderStatus.sedangDisiapkan: 'Sedang Disiapkan',
      OrderStatus.siapDiambil: 'Siap Diambil',
      OrderStatus.selesai: 'Selesai',
      OrderStatus.dibatalkan: 'Dibatalkan',
    };

    final color = statusColors[order.status] ?? Colors.grey;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(Iconsax.info_circle, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Status Pesanan',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              Text(
                statusLabels[order.status] ?? '-',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required bool dark,
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(dark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: TColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: dark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, bool dark,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: dark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: valueColor ?? (dark ? Colors.white : Colors.black87),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(
      OrderItemModel item, bool dark, NumberFormat currencyFormat) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.namaMenu,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: dark ? Colors.white : Colors.black87,
                  ),
                ),
                if (item.catatan != null && item.catatan!.isNotEmpty)
                  Text(
                    'Catatan: ${item.catatan}',
                    style: TextStyle(
                        fontSize: 11,
                        color: dark ? Colors.grey[400] : Colors.grey[600]),
                  ),
              ],
            ),
          ),
          Text(
            '${item.jumlah}x',
            style: TextStyle(
                fontSize: 13,
                color: dark ? Colors.grey[400] : Colors.grey[600]),
          ),
          const SizedBox(width: 12),
          Text(
            currencyFormat.format(item.subtotal),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: dark ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(OrderModel order) {
    final nextStatusMap = {
      OrderStatus.menungguKonfirmasi: OrderStatus.dikonfirmasi,
      OrderStatus.dikonfirmasi: OrderStatus.sedangDisiapkan,
      OrderStatus.sedangDisiapkan: OrderStatus.siapDiambil,
      OrderStatus.siapDiambil: OrderStatus.selesai,
    };

    final nextStatusLabel = {
      OrderStatus.menungguKonfirmasi: 'Konfirmasi Pesanan',
      OrderStatus.dikonfirmasi: 'Mulai Siapkan',
      OrderStatus.sedangDisiapkan: 'Tandai Siap Diambil',
      OrderStatus.siapDiambil: 'Selesaikan Pesanan',
    };

    final nextStatus = nextStatusMap[order.status];
    final label = nextStatusLabel[order.status];

    final bool isTunai = order.paymentMethod == PaymentMethod.tunai;
    final bool belumDibayar = order.paymentStatus == PaymentStatus.belumDibayar;

    return Column(
      children: [
        // ✅ Tombol "Tandai Sudah Dibayar" — muncul jika tunai & belum dibayar
        if (isTunai && belumDibayar) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showConfirmPaymentDialog(),
              icon: const Icon(Iconsax.money_recive, size: 18),
              label: const Text('Tandai Sudah Dibayar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],

        // Tombol update status (jika masih ada next status)
        if (nextStatus != null)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showConfirmStatusDialog(label!, nextStatus),
              icon: const Icon(Iconsax.tick_circle, size: 18),
              label: Text(label!),
              style: ElevatedButton.styleFrom(
                backgroundColor: TColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),

        // Tombol tolak (hanya saat menunggu konfirmasi)
        if (order.status == OrderStatus.menungguKonfirmasi) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showCancelDialog(),
              icon: const Icon(Iconsax.close_circle, size: 18),
              label: const Text('Tolak Pesanan'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _showConfirmPaymentDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi Pembayaran'),
        content: const Text('Tandai pesanan ini sudah dibayar tunai?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _updatePaymentStatus(PaymentStatus.sudahDibayar);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Ya, Sudah Dibayar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showConfirmStatusDialog(
      String label,
      OrderStatus nextStatus,
      ) {
    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi'),
        content: Text('Apakah Anda yakin ingin "$label"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _updateStatus(nextStatus);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
            ),
            child: const Text(
              'Ya',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }


  void _showCancelDialog() {
    final controller = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text('Tolak Pesanan'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Alasan penolakan...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              try {
                await _orderRepository.cancelOrder(
                    widget.orderId, controller.text);
                await _loadOrder();
                Get.snackbar('Berhasil', 'Pesanan ditolak',
                    backgroundColor: Colors.green, colorText: Colors.white,
                    snackPosition: SnackPosition.BOTTOM);
              } catch (e) {
                Get.snackbar('Gagal', e.toString(),
                    backgroundColor: Colors.red, colorText: Colors.white,
                    snackPosition: SnackPosition.BOTTOM);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child:
            const Text('Tolak', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}