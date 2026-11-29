import 'package:canteen/data/models/order_model.dart';
import 'package:canteen/data/repositories/order_repository.dart';
import 'package:canteen/features/kantin/pembeli/screens/history/history_page_buyer.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class PemesananScreenPembeli extends StatefulWidget {
  final OrderFilterBuyer activeFilter;

  const PemesananScreenPembeli({
    super.key,
    required this.activeFilter,
  });

  @override
  State<PemesananScreenPembeli> createState() =>
      _PemesananScreenPembeliState();
}

class _PemesananScreenPembeliState extends State<PemesananScreenPembeli> {
  DateTime selectedDate = DateTime.now();
  List<OrderModel> _allOrders = [];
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
      setState(() => _allOrders = result);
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
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() => selectedDate = picked);
      _loadOrders();
    }
  }

  // Filter orders sesuai chip yang dipilih dari parent
  List<OrderModel> get _filteredOrders {
    switch (widget.activeFilter) {
      case OrderFilterBuyer.semua:
        return _allOrders;
      case OrderFilterBuyer.belumDibayar:
        return _allOrders
            .where((o) => o.paymentStatus == PaymentStatus.belumDibayar)
            .toList();
      case OrderFilterBuyer.siapDiambil:
        return _allOrders
            .where((o) => o.status == OrderStatus.siapDiambil)
            .toList();
      case OrderFilterBuyer.selesai:
        return _allOrders
            .where((o) => o.status == OrderStatus.selesai)
            .toList();
    }
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi:
        return const Color(0xFFE67E22);
      case OrderStatus.dikonfirmasi:
        return const Color(0xFF2980B9);
      case OrderStatus.selesai:
        return const Color(0xFF27AE60);
      case OrderStatus.dibatalkan:
        return const Color(0xFFE74C3C);
      default:
        return Colors.grey;
    }
  }

  Color _getStatusBgColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi:
        return const Color(0xFFE67E22).withOpacity(0.12);
      case OrderStatus.dikonfirmasi:
        return const Color(0xFF2980B9).withOpacity(0.12);
      case OrderStatus.selesai:
        return const Color(0xFF27AE60).withOpacity(0.12);
      case OrderStatus.dibatalkan:
        return const Color(0xFFE74C3C).withOpacity(0.12);
      default:
        return Colors.grey.withOpacity(0.12);
    }
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi:
        return 'Menunggu Konfirmasi';
      case OrderStatus.dikonfirmasi:
        return 'Dikonfirmasi';
      case OrderStatus.selesai:
        return 'Selesai';
      case OrderStatus.dibatalkan:
        return 'Dibatalkan';
      default:
        return status.name;
    }
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi:
        return Iconsax.clock;
      case OrderStatus.dikonfirmasi:
        return Iconsax.tick_circle;
      case OrderStatus.selesai:
        return Iconsax.bag_tick;
      case OrderStatus.dibatalkan:
        return Iconsax.close_circle;
      default:
        return Iconsax.info_circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);
    final filtered = _filteredOrders;

    final Color cardBg = dark ? const Color(0xFF1C1C1C) : Colors.white;
    final Color borderColor =
    dark ? const Color(0xFF3A3A3A) : Colors.grey.shade200;
    final Color subtitleColor = Colors.grey.shade500;

    return Scaffold(
      backgroundColor: dark ? TColors.black : const Color(0xFFF5F5F5),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(TSizes.md, TSizes.md, TSizes.md, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month Selector
            GestureDetector(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor, width: 0.5),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: TColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Iconsax.calendar,
                        color: TColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pilih bulan dan tahun',
                            style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: subtitleColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat('MMMM yyyy').format(selectedDate),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: subtitleColor,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: TSizes.spaceBtwSections),

            // Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Riwayat Pesanan',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (!isLoading && errorMessage == null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color(0xFF2A2A2A)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor, width: 0.5),
                    ),
                    child: Text(
                      '${filtered.length} pesanan',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: subtitleColor),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: TSizes.spaceBtwItems),

            // Content Area
            Expanded(
              child: isLoading
                  ? _buildLoadingState()
                  : errorMessage != null
                  ? _buildErrorState(errorMessage!)
                  : filtered.isEmpty
                  ? _buildEmptyState(dark, subtitleColor)
                  : _buildOrderList(
                  dark, cardBg, borderColor, subtitleColor),
            ),
          ],
        ),
      ),
    );
  }

  // Loading State
  Widget _buildLoadingState() {
    return ListView.builder(
      itemCount: 4,
      itemBuilder: (context, index) => _buildSkeletonCard(),
    );
  }

  Widget _buildSkeletonCard() {
    final dark = HelperFunctions.isDarkMode(context);
    final shimmerColor =
    dark ? const Color(0xFF2A2A2A) : Colors.grey.shade200;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF1C1C1C) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: dark ? const Color(0xFF3A3A3A) : Colors.grey.shade200,
          width: 0.5,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: shimmerColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 13,
                      width: 130,
                      decoration: BoxDecoration(
                        color: shimmerColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 11,
                      width: 100,
                      decoration: BoxDecoration(
                        color: shimmerColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 13,
                width: 70,
                decoration: BoxDecoration(
                  color: shimmerColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            thickness: 0.5,
            color: dark ? const Color(0xFF3A3A3A) : Colors.grey.shade200,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 26,
                width: 140,
                decoration: BoxDecoration(
                  color: shimmerColor,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              Container(
                height: 13,
                width: 50,
                decoration: BoxDecoration(
                  color: shimmerColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Error State
  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE74C3C).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Iconsax.warning_2,
              color: Color(0xFFE74C3C),
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Terjadi kesalahan',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.grey.shade500),
          ),
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: _loadOrders,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Coba lagi'),
            style: TextButton.styleFrom(foregroundColor: TColors.primary),
          ),
        ],
      ),
    );
  }

  // Empty State
  Widget _buildEmptyState(bool dark, Color subtitleColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: TColors.primary.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Iconsax.receipt_item,
              color: TColors.primary,
              size: 36,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.activeFilter == OrderFilterBuyer.semua
                ? 'Belum ada pesanan'
                : 'Tidak ada pesanan "${widget.activeFilter.label}"',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(
            widget.activeFilter == OrderFilterBuyer.semua
                ? 'Tidak ada riwayat pesanan\npada bulan ini.'
                : 'Coba pilih filter lain.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: subtitleColor),
          ),
        ],
      ),
    );
  }

  // Order List
  Widget _buildOrderList(
      bool dark,
      Color cardBg,
      Color borderColor,
      Color subtitleColor,
      ) {
    final filtered = _filteredOrders;
    return RefreshIndicator(
      onRefresh: _loadOrders,
      color: TColors.primary,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final order = filtered[index];
          return _buildOrderCard(
            order: order,
            dark: dark,
            cardBg: cardBg,
            borderColor: borderColor,
            subtitleColor: subtitleColor,
          );
        },
      ),
    );
  }

  // Order Card
  Widget _buildOrderCard({
    required OrderModel order,
    required bool dark,
    required Color cardBg,
    required Color borderColor,
    required Color subtitleColor,
  }) {
    final statusColor = _getStatusColor(order.status);
    final statusBgColor = _getStatusBgColor(order.status);
    final statusText = _getStatusText(order.status);
    final statusIcon = _getStatusIcon(order.status);
    final itemCount = order.items?.length ?? 0;

    return GestureDetector(
      onTap: () {
        // TODO: navigasi ke detail pesanan
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 0.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Baris atas: icon + info + nominal
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: TColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Iconsax.receipt_item,
                      color: TColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.orderNumber,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          DateFormat('dd MMM yyyy, HH:mm')
                              .format(order.createdAt),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: subtitleColor),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    NumberFormat.currency(
                      locale: 'id_ID',
                      symbol: 'Rp ',
                      decimalDigits: 0,
                    ).format(order.totalHarga),
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),

              // Divider
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(
                  height: 1,
                  thickness: 0.5,
                  color: borderColor,
                ),
              ),

              // Baris bawah: status badge + jumlah item + chevron
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: statusBgColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, color: statusColor, size: 13),
                        const SizedBox(width: 5),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        '$itemCount item',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: subtitleColor),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: subtitleColor,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}