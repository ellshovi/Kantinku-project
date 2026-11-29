import 'package:canteen/data/models/order_model.dart';
import 'package:canteen/data/repositories/order_repository.dart';
import 'package:canteen/features/kantin/penjual/screens/history/history_page_seller.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PemesananScreenPenjual extends StatefulWidget {
  final OrderFilter activeFilter;

  const PemesananScreenPenjual({
    super.key,
    required this.activeFilter,
  });

  @override
  State<PemesananScreenPenjual> createState() => _PemesananScreenPenjualState();
}

class _PemesananScreenPenjualState extends State<PemesananScreenPenjual> {
  DateTime selectedDate = DateTime.now();
  List<OrderModel> _allOrders = [];
  bool isLoading = false;
  String? errorMessage;

  final _repo = OrderRepository.instance;
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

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
      final result = await _repo.getOrdersByPenjualAndMonth(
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
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() => selectedDate = picked);
      await _loadOrders();
    }
  }

  List<OrderModel> get _filteredOrders {
    switch (widget.activeFilter) {
      case OrderFilter.semua:
        return _allOrders;
      case OrderFilter.belumDibayar:
        return _allOrders
            .where((o) => o.paymentStatus == PaymentStatus.belumDibayar)
            .toList();
      case OrderFilter.siapDiambil:
        return _allOrders
            .where((o) => o.status == OrderStatus.siapDiambil)
            .toList();
      case OrderFilter.selesai:
        return _allOrders
            .where((o) => o.status == OrderStatus.selesai)
            .toList();
    }
  }

  String _statusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi: return 'Menunggu Konfirmasi';
      case OrderStatus.dikonfirmasi:       return 'Dikonfirmasi';
      case OrderStatus.sedangDisiapkan:    return 'Sedang Disiapkan';
      case OrderStatus.siapDiambil:        return 'Siap Diambil';
      case OrderStatus.selesai:            return 'Selesai';
      case OrderStatus.dibatalkan:         return 'Dibatalkan';
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);
    final filtered = _filteredOrders;

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      body: Padding(
        padding: const EdgeInsets.all(TSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date picker
            GestureDetector(
              onTap: () => _selectDate(context),
              child: Container(
                padding:
                const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: dark ? const Color(0xFF1E1E1E) : Colors.white,
                  border: Border.all(
                    color: dark
                        ? Colors.white12
                        : Colors.black.withOpacity(0.08),
                    width: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_month_rounded,
                            size: 18, color: TColors.primary),
                        const SizedBox(width: 8),
                        Text('Pilih Bulan dan Tahun',
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: TColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        DateFormat('MM / yyyy').format(selectedDate),
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(
                          color: TColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Label + jumlah
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Riwayat Pesanan',
                    style: Theme.of(context).textTheme.titleMedium),
                if (!isLoading && filtered.isNotEmpty)
                  Text(
                    '${filtered.length} pesanan',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: dark ? Colors.white38 : Colors.black38,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: TSizes.spaceBtwItems),

            // Content
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : errorMessage != null
                  ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline_rounded,
                        size: 40,
                        color:
                        dark ? Colors.white30 : Colors.black26),
                    const SizedBox(height: 12),
                    Text(errorMessage!,
                        style:
                        Theme.of(context).textTheme.labelMedium,
                        textAlign: TextAlign.center),
                  ],
                ),
              )
                  : filtered.isEmpty
                  ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.receipt_long_outlined,
                        size: 48,
                        color: dark
                            ? Colors.white24
                            : Colors.black26),
                    const SizedBox(height: 12),
                    Text(
                      widget.activeFilter == OrderFilter.semua
                          ? 'Belum ada pesanan bulan ini'
                          : 'Tidak ada pesanan "${widget.activeFilter.label}"',
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(
                        color: dark
                            ? Colors.white38
                            : Colors.black38,
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final order = filtered[index];
                  return _OrderCard(
                    order: order,
                    statusLabel: _statusLabel(order.status),
                    currencyFormat: _currencyFormat,
                    dark: dark,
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

// ---------------------------------------------------------------------------
// Order Card
// ---------------------------------------------------------------------------

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final String statusLabel;
  final NumberFormat currencyFormat;
  final bool dark;

  const _OrderCard({
    required this.order,
    required this.statusLabel,
    required this.currencyFormat,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    final cancelled = order.status == OrderStatus.dibatalkan;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: dark ? Colors.white12 : Colors.black.withOpacity(0.08),
          width: 0.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber,
                        style:
                        Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: TColors.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 11,
                            color: dark ? Colors.white38 : Colors.black38,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            DateFormat('dd MMM yyyy, HH:mm')
                                .format(order.createdAt),
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                              color:
                              dark ? Colors.white38 : Colors.black38,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: order.status, label: statusLabel),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                _InitialsAvatar(name: order.pembeliName),
                const SizedBox(width: 8),
                Text(
                  order.pembeliName,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: dark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: dark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: order.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.namaMenu,
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 1),
                          decoration: BoxDecoration(
                            color: dark ? Colors.white10 : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color:
                              dark ? Colors.white12 : Colors.black12,
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            'x${item.jumlah}',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                              color: dark
                                  ? Colors.white54
                                  : Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: dark ? Colors.white38 : Colors.black38,
                      ),
                    ),
                    Text(
                      currencyFormat.format(order.totalHarga),
                      style:
                      Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: cancelled
                            ? (dark
                            ? Colors.white30
                            : Colors.black26)
                            : TColors.primary,
                        decoration: cancelled
                            ? TextDecoration.lineThrough
                            : null,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: dark ? Colors.white24 : Colors.black26,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status Badge
// ---------------------------------------------------------------------------

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  final String label;

  const _StatusBadge({required this.status, required this.label});

  Color _bg() {
    switch (status) {
      case OrderStatus.selesai:         return Colors.green.withOpacity(0.12);
      case OrderStatus.dibatalkan:      return Colors.red.withOpacity(0.12);
      case OrderStatus.dikonfirmasi:
      case OrderStatus.sedangDisiapkan: return Colors.orange.withOpacity(0.12);
      case OrderStatus.siapDiambil:     return Colors.blue.withOpacity(0.12);
      default:                          return Colors.grey.withOpacity(0.12);
    }
  }

  Color _fg() {
    switch (status) {
      case OrderStatus.selesai:         return Colors.green[700]!;
      case OrderStatus.dibatalkan:      return Colors.red[700]!;
      case OrderStatus.dikonfirmasi:
      case OrderStatus.sedangDisiapkan: return Colors.orange[800]!;
      case OrderStatus.siapDiambil:     return Colors.blue[700]!;
      default:                          return Colors.grey[600]!;
    }
  }

  IconData _icon() {
    switch (status) {
      case OrderStatus.selesai:            return Icons.check_circle_outline_rounded;
      case OrderStatus.dibatalkan:         return Icons.cancel_outlined;
      case OrderStatus.sedangDisiapkan:    return Icons.restaurant_rounded;
      case OrderStatus.siapDiambil:        return Icons.shopping_bag_outlined;
      case OrderStatus.dikonfirmasi:       return Icons.thumb_up_alt_outlined;
      case OrderStatus.menungguKonfirmasi: return Icons.schedule_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _bg(),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon(), size: 12, color: _fg()),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _fg(),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Initials Avatar
// ---------------------------------------------------------------------------

class _InitialsAvatar extends StatelessWidget {
  final String name;

  const _InitialsAvatar({required this.name});

  String get _initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: TColors.primary.withOpacity(0.12),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: TColors.primary,
        ),
      ),
    );
  }
}