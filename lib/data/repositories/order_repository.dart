import 'package:canteen/data/models/order_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class OrderRepository extends GetxController {
  static OrderRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Buat pesanan baru & kurangi stok menu secara otomatis
  Future<String> createOrder(OrderModel order) async {
    try {
      final docRef = await _db.collection('orders').add(order.toJson());
      await docRef.update({'id': docRef.id});

      for (var item in order.items) {
        await _reduceStock(item.menuId, item.jumlah);
      }

      return docRef.id;
    } catch (e) {
      throw 'Gagal membuat pesanan: $e';
    }
  }

  /// Ambil semua pesanan milik pembeli yang sedang login
  Future<List<OrderModel>> getOrdersByPembeli() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return [];

      final snapshot = await _db
          .collection('orders')
          .where('pembeli_id', isEqualTo: uid)
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw 'Gagal memuat riwayat pesanan: $e';
    }
  }

  /// Ambil pesanan pembeli berdasarkan bulan & tahun
  Future<List<OrderModel>> getOrdersByPembeliAndMonth(
      int month, int year) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return [];

      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 1);

      final snapshot = await _db
          .collection('orders')
          .where('pembeli_id', isEqualTo: uid)
          .where('created_at',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('created_at', isLessThan: Timestamp.fromDate(endDate))
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw 'Gagal memuat riwayat pesanan: $e';
    }
  }

  /// Stream pesanan real-time untuk pembeli
  Stream<List<OrderModel>> streamOrdersByPembeli(String pembeliId) {
    return _db
        .collection('orders')
        .where('pembeli_id', isEqualTo: pembeliId)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList());
  }

  /// Ambil semua pesanan milik penjual yang sedang login
  Future<List<OrderModel>> getOrdersByPenjual() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return [];

      final snapshot = await _db
          .collection('orders')
          .where('penjual_id', isEqualTo: uid)
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw 'Gagal memuat pesanan penjual: $e';
    }
  }

  /// Ambil pesanan penjual berdasarkan bulan & tahun
  Future<List<OrderModel>> getOrdersByPenjualAndMonth(
      int month, int year) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return [];

      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 1);

      final snapshot = await _db
          .collection('orders')
          .where('penjual_id', isEqualTo: uid)
          .where('created_at',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('created_at', isLessThan: Timestamp.fromDate(endDate))
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw 'Gagal memuat pesanan penjual: $e';
    }
  }

  /// Stream pesanan real-time untuk penjual, opsional filter by status
  Stream<List<OrderModel>> streamOrdersByPenjual(String penjualId,
      {OrderStatus? status}) {
    Query query =
    _db.collection('orders').where('penjual_id', isEqualTo: penjualId);

    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }

    return query
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) => (snapshot as QuerySnapshot)
        .docs
        .map((doc) => OrderModel.fromSnapshot(doc))
        .toList());
  }

  /// Ambil satu pesanan berdasarkan ID
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final doc = await _db.collection('orders').doc(orderId).get();
      if (doc.exists) return OrderModel.fromSnapshot(doc);
      return null;
    } catch (e) {
      throw 'Gagal mengambil pesanan: $e';
    }
  }

  /// Update status pesanan beserta timestamp otomatis
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      final Map<String, dynamic> updateData = {
        'status': status.name,
        'updated_at': Timestamp.now(),
      };

      if (status == OrderStatus.dikonfirmasi) {
        updateData['confirmed_at'] = Timestamp.now();
      } else if (status == OrderStatus.selesai) {
        updateData['completed_at'] = Timestamp.now();
      } else if (status == OrderStatus.dibatalkan) {
        updateData['cancelled_at'] = Timestamp.now();
      }

      await _db.collection('orders').doc(orderId).update(updateData);
    } catch (e) {
      throw 'Gagal update status pesanan: $e';
    }
  }

  /// Batalkan pesanan dengan alasan pembatalan
  Future<void> cancelOrder(String orderId, String reason) async {
    try {
      await _db.collection('orders').doc(orderId).update({
        'status': OrderStatus.dibatalkan.name,
        'cancel_reason': reason,
        'cancelled_at': Timestamp.now(),
        'updated_at': Timestamp.now(),
      });
    } catch (e) {
      throw 'Gagal membatalkan pesanan: $e';
    }
  }

  /// Kurangi stok menu setelah order dibuat
  Future<void> _reduceStock(String menuId, int quantity) async {
    try {
      final menuDoc = await _db.collection('menus').doc(menuId).get();
      if (menuDoc.exists) {
        final currentStock = menuDoc.data()?['stok'] ?? 0;
        final newStock = (currentStock - quantity).clamp(0, currentStock);

        await _db.collection('menus').doc(menuId).update({
          'stok': newStock,
          'updated_at': Timestamp.now(),
        });
      }
    } catch (e) {
      throw 'Gagal mengurangi stok menu: $e';
    }
  }
}