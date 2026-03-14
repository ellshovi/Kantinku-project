import 'package:canteen/data/models/order_model.dart';
import 'package:canteen/data/repositories/order_repository.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class RefundScreenPembeli extends StatefulWidget {
  const RefundScreenPembeli({super.key});

  @override
  State<RefundScreenPembeli> createState() => _RefundScreenPembeliState();
}

class _RefundScreenPembeliState extends State<RefundScreenPembeli> {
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
    setState(() { isLoading = true; errorMessage = null; });
    try {
      final all = await _orderRepository.getOrdersByPembeliAndMonth(
        selectedDate.month,
        selectedDate.year,
      );
      // Refund = pesanan yang dibatalkan
      setState(() => orders = all.where((o) => o.status == OrderStatus.dibatalkan).toList());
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
            GestureDetector(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(
                  color: dark ? const Color.fromRGBO(28, 28, 28, 1) : Colors.white,
                  border: Border.all(color: dark ? const Color.fromRGBO(80, 80, 80, 1) : TColors.darkerGrey),
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(dark ? 0.2 : 0.05), blurRadius: 8, offset: const Offset(0, 2))],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Pilih Bulan dan Tahun: ', style: Theme.of(context).textTheme.bodyMedium),
                    Text('${selectedDate.month}/${selectedDate.year}', style: Theme.of(context).textTheme.headlineSmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TSizes.spaceBtwSections),
            Text('Riwayat Refund:', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: TSizes.spaceBtwItems),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : errorMessage != null
                  ? Center(child: Text(errorMessage!))
                  : orders.isEmpty
                  ? Center(child: Text('Tidak ada riwayat refund terekam.', style: Theme.of(context).textTheme.labelMedium))
                  : ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    color: dark ? const Color.fromRGBO(28, 28, 28, 1) : Colors.white,
                    elevation: dark ? 2 : 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                        child: const Icon(Iconsax.money_recive, color: Colors.red, size: 20),
                      ),
                      title: Text(order.orderNumber, style: Theme.of(context).textTheme.titleSmall),
                      subtitle: Text(DateFormat('dd MMM yyyy, HH:mm').format(order.createdAt)),
                      trailing: Text('Rp${order.totalHarga}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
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