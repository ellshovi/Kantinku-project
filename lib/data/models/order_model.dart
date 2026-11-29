import 'package:cloud_firestore/cloud_firestore.dart';

enum OrderStatus {
  menungguKonfirmasi,
  dikonfirmasi,
  sedangDisiapkan,
  siapDiambil,
  selesai,
  dibatalkan
}

enum PaymentMethod { tunai, saldo }

enum PaymentStatus { belumDibayar, sudahDibayar }

class OrderItemModel {
  final String menuId;
  final String namaMenu;
  final double harga;
  final int jumlah;
  final String? fotoMenu;
  final String? catatan;

  OrderItemModel({
    required this.menuId,
    required this.namaMenu,
    required this.harga,
    required this.jumlah,
    this.fotoMenu,
    this.catatan,
  });

  double get subtotal => harga * jumlah;

  Map<String, dynamic> toJson() {
    return {
      'menu_id': menuId,
      'nama_menu': namaMenu,
      'harga': harga,
      'jumlah': jumlah,
      'foto_menu': fotoMenu,
      'catatan': catatan,
    };
  }

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      menuId: json['menu_id'] ?? '',
      namaMenu: json['nama_menu'] ?? '',
      harga: json['harga'] ?? 0,
      jumlah: json['jumlah'] ?? 0,
      fotoMenu: json['foto_menu'],
      catatan: json['catatan'],
    );
  }
}

class OrderModel {
  final String id;
  final String orderNumber; // Format: ORD-YYYYMMDD-XXXX
  final String pembeliId;
  final String pembeliName;
  final String stanId;
  final String namaStan;
  final String penjualId;
  final List<OrderItemModel> items;
  final double totalHarga;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String? catatan;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? confirmedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? cancelReason;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.pembeliId,
    required this.pembeliName,
    required this.stanId,
    required this.namaStan,
    required this.penjualId,
    required this.items,
    required this.totalHarga,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    this.catatan,
    required this.createdAt,
    required this.updatedAt,
    this.confirmedAt,
    this.completedAt,
    this.cancelledAt,
    this.cancelReason,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'pembeli_id': pembeliId,
      'pembeli_name': pembeliName,
      'stan_id': stanId,
      'nama_stan': namaStan,
      'penjual_id': penjualId,
      'items': items.map((item) => item.toJson()).toList(),
      'total_harga': totalHarga,
      'status': status.name,
      'payment_method': paymentMethod.name,
      'payment_status': paymentStatus.name,
      'catatan': catatan,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
      'confirmed_at': confirmedAt != null ? Timestamp.fromDate(confirmedAt!) : null,
      'completed_at': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'cancelled_at': cancelledAt != null ? Timestamp.fromDate(cancelledAt!) : null,
      'cancel_reason': cancelReason,
    };
  }

  // Create from Firestore Document
  factory OrderModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;

    // Parse status
    OrderStatus parseStatus(String? s) => OrderStatus.values.firstWhere(
          (e) => e.name == s,
      orElse: () => OrderStatus.menungguKonfirmasi,
    );

    // Parse payment method
    PaymentMethod parsePaymentMethod(String? s) => PaymentMethod.values.firstWhere(
          (e) => e.name == s,
      orElse: () => PaymentMethod.tunai,
    );

    // Parse payment status
    PaymentStatus parsePaymentStatus(String? s) => PaymentStatus.values.firstWhere(
          (e) => e.name == s,
      orElse: () => PaymentStatus.belumDibayar,
    );

    return OrderModel(
      id: snapshot.id,
      orderNumber: data['order_number'] ?? '',
      pembeliId: data['pembeli_id'] ?? '',
      pembeliName: data['pembeli_name'] ?? '',
      stanId: data['stan_id'] ?? '',
      namaStan: data['nama_stan'] ?? '',
      penjualId: data['penjual_id'] ?? '',
      items: (data['items'] as List<dynamic>?)
          ?.map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      totalHarga: (data["total_harga"] as num?)?.toDouble() ?? 0.0,
      status: parseStatus(data['status']),
      paymentMethod: parsePaymentMethod(data['payment_method']),
      paymentStatus: parsePaymentStatus(data['payment_status']),
      catatan: data['catatan'],
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      confirmedAt: (data['confirmed_at'] as Timestamp?)?.toDate(),
      completedAt: (data['completed_at'] as Timestamp?)?.toDate(),
      cancelledAt: (data['cancelled_at'] as Timestamp?)?.toDate(),
      cancelReason: data['cancel_reason'],
    );
  }

  // Generate order number
  static String generateOrderNumber() {
    final now = DateTime.now();
    final dateStr = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final randomNum = DateTime.now().millisecondsSinceEpoch % 10000;
    return 'ORD-$dateStr-${randomNum.toString().padLeft(4, '0')}';
  }

  // Copy with method
  OrderModel copyWith({
    OrderStatus? status,
    PaymentStatus? paymentStatus,
    DateTime? updatedAt,
    DateTime? confirmedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    String? cancelReason,
  }) {
    return OrderModel(
      id: id,
      orderNumber: orderNumber,
      pembeliId: pembeliId,
      pembeliName: pembeliName,
      stanId: stanId,
      namaStan: namaStan,
      penjualId: penjualId,
      items: items,
      totalHarga: totalHarga,
      status: status ?? this.status,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      catatan: catatan,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      confirmedAt: confirmedAt ?? this.confirmedAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancelReason: cancelReason ?? this.cancelReason,
    );
  }
}