import 'package:canteen/data/models/order_model.dart';
import 'package:canteen/data/repositories/order_repository.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class PemesananScreenPembeli extends StatefulWidget {
  const PemesananScreenPembeli({super.key});

  @override
  State<PemesananScreenPembeli> createState() => _PemesananScreenPembeliState();
}

class _PemesananScreenPembeliState extends State<PemesananScreenPembeli> {
  DateTime selectedDate = DateTime.now();
  List<OrderModel> orders = [];
  bool isLoading = false;
  String? errorMessage;

  final OrderRepository _orderRepository = Get.find<OrderRepository>();

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final result = await _orderRepository.getOrdersByPembeliAndMonth(
        selectedDate.month,
        selectedDate.year,
      );
      setState(() => orders = result);
    } catch (e) {
      setState(() => errorMessage = e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() => selectedDate = picked);
      _loadOrders();
    }
  }

  String _statusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi: return 'Menunggu Konfirmasi';
      case OrderStatus.dikonfirmasi: return 'Dikonfirmasi';
      case OrderStatus.sedangDisiapkan: return 'Sedang Disiapkan';
      case OrderStatus.siapDiambil: return 'Siap Diambil';
      case OrderStatus.selesai: return 'Selesai';
      case OrderStatus.dibatalkan: return 'Dibatalkan';
    }
  }

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi: return Colors.orange;
      case OrderStatus.dikonfirmasi: return Colors.blue;
      case OrderStatus.sedangDisiapkan: return Colors.purple;
      case OrderStatus.siapDiambil: return Colors.teal;
      case OrderStatus.selesai: return Colors.green;
      case OrderStatus.dibatalkan: return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      body: Padding(
        padding: const EdgeInsets.all(TSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter bulan
            GestureDetector(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(
                  color: dark ? const Color.fromRGBO(28, 28, 28, 1) : Colors.white,
                  border: Border.all(
                    color: dark ? const Color.fromRGBO(80, 80, 80, 1) : TColors.darkerGrey,
                  ),
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(dark ? 0.2 : 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Pilih Bulan dan Tahun: ',
                        style: Theme.of(context).textTheme.bodyMedium),
                    Text(
                      '${selectedDate.month}/${selectedDate.year}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TSizes.spaceBtwSections),
            Text('Riwayat Pesanan:', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: TSizes.spaceBtwItems),

            // Content
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : errorMessage != null
                  ? Center(child: Text(errorMessage!, style: Theme.of(context).textTheme.labelMedium))
                  : orders.isEmpty
                  ? Center(
                child: Text(
                  'Tidak ada riwayat pemesanan terekam.',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              )
                  : ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    color: dark ? const Color.fromRGBO(28, 28, 28, 1) : Colors.white,
                    elevation: dark ? 2 : 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                order.orderNumber,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _statusColor(order.status).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _statusLabel(order.status),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _statusColor(order.status),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            order.namaStan,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${order.items.length} item • Rp${order.totalHarga}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Iconsax.clock, size: 12, color: Colors.grey[500]),
                              const SizedBox(width: 4),
                              Text(
                                DateFormat('dd MMM yyyy, HH:mm').format(order.createdAt),
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}