import 'package:canteen/data/models/order_model.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class NotificationItem {
  final String id;           // = OrderModel.id
  final String orderNumber;  // = OrderModel.orderNumber
  final String stanName;     // = OrderModel.stanName
  final OrderStatus status;  // pakai enum yang sudah ada
  final int totalHarga;      // = OrderModel.totalHarga
  final String? catatan;
  final DateTime timestamp;  // = OrderModel.updatedAt (waktu perubahan status)
  bool isRead;

  NotificationItem({
    required this.id,
    required this.orderNumber,
    required this.stanName,
    required this.status,
    required this.totalHarga,
    required this.timestamp,
    this.catatan,
    this.isRead = false,
  });

  /// Factory: buat NotificationItem langsung dari OrderModel
  factory NotificationItem.fromOrder(OrderModel order, {bool isRead = false}) {
    return NotificationItem(
      id: order.id,
      orderNumber: order.orderNumber,
      stanName: order.stanName,
      status: order.status,
      totalHarga: order.totalHarga,
      timestamp: order.updatedAt,
      catatan: order.catatan,
      isRead: isRead,
    );
  }

  Color get statusColor {
    switch (status) {
      case OrderStatus.menungguKonfirmasi: return Colors.orange;
      case OrderStatus.dikonfirmasi:       return Colors.blue;
      case OrderStatus.sedangDisiapkan:    return Colors.purple;
      case OrderStatus.siapDiambil:        return Colors.green;
      case OrderStatus.selesai:            return Colors.grey;
      case OrderStatus.dibatalkan:         return Colors.red;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case OrderStatus.menungguKonfirmasi: return Iconsax.clock;
      case OrderStatus.dikonfirmasi:       return Iconsax.tick_circle;
      case OrderStatus.sedangDisiapkan:    return Iconsax.shop;
      case OrderStatus.siapDiambil:        return Iconsax.bag_tick;
      case OrderStatus.selesai:            return Iconsax.tick_square;
      case OrderStatus.dibatalkan:         return Iconsax.close_circle;
    }
  }

  String get statusLabel {
    switch (status) {
      case OrderStatus.menungguKonfirmasi: return 'Menunggu Dikonfirmasi';
      case OrderStatus.dikonfirmasi:       return 'Dikonfirmasi';
      case OrderStatus.sedangDisiapkan:    return 'Sedang Disiapkan';
      case OrderStatus.siapDiambil:        return 'Siap Diambil!';
      case OrderStatus.selesai:            return 'Selesai';
      case OrderStatus.dibatalkan:         return 'Dibatalkan';
    }
  }

  // Helper static
  static String groupKey(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inDays == 0)  return 'Hari Ini';
    if (diff.inDays == 1)  return 'Kemarin';
    if (diff.inDays < 7)   return 'Minggu Ini';
    if (diff.inDays < 30)  return 'Bulan Ini';
    return 'Lebih Lama';
  }

  String get timeAgo {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 1)  return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24)   return '${diff.inHours} jam lalu';
    if (diff.inDays == 1)    return 'Kemarin';  // konsisten dengan groupKey
    if (diff.inDays < 7)     return '${diff.inDays} hari lalu';
    if (diff.inDays < 30)    return '${(diff.inDays / 7).floor()} minggu lalu';
    return '${(diff.inDays / 30).floor()} bulan lalu';
  }
}