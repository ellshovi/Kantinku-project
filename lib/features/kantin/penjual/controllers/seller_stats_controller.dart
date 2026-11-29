import 'package:canteen/data/models/order_model.dart';
import 'package:canteen/data/repositories/menu_repository.dart';
import 'package:canteen/data/repositories/order_repository.dart';
import 'package:canteen/utils/logging/logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class SellerStatsController extends GetxController {
  static SellerStatsController get instance => Get.find();

  final OrderRepository _orderRepo = Get.find<OrderRepository>();
  final MenuRepository _menuRepo = Get.find<MenuRepository>();

  final RxDouble totalPenjualanHariIni = 0.0.obs;
  final RxInt jumlahPesananPending = 0.obs;
  final RxInt jumlahMenuTersedia = 0.obs;
  final RxList<OrderModel> pesananTerbaru = <OrderModel>[].obs;
  final RxList<MenuStat> menuTerlaris = <MenuStat>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    try {
      isLoading.value = true;
      await Future.wait([
        _loadStatsHariIni(),
        _loadMenuStats(),
      ]);
    } catch (e) {
      LoggerHelper.error('Error loading seller stats', e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadStatsHariIni() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await FirebaseFirestore.instance
        .collection('orders')
        .where('penjual_id', isEqualTo: uid)
        .where('created_at', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('created_at', isLessThan: Timestamp.fromDate(endOfDay))
        .orderBy('created_at', descending: true)
        .get();

    final orders = snapshot.docs.map((d) => OrderModel.fromSnapshot(d)).toList();

    totalPenjualanHariIni.value = orders
        .where((o) => o.status == OrderStatus.selesai)
        .fold(0, (sum, o) => sum + o.totalHarga);

    jumlahPesananPending.value = orders
        .where((o) => o.status == OrderStatus.menungguKonfirmasi)
        .length;

    pesananTerbaru.value = orders.take(5).toList();
  }

  Future<void> _loadMenuStats() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final menus = await _menuRepo.getMenusByPenjualId(uid);
    jumlahMenuTersedia.value = menus.where((m) => m.isAvailable).length;

    final allOrders = await _orderRepo.getOrdersByPenjual();
    final selesaiOrders = allOrders.where((o) => o.status == OrderStatus.selesai);

    final Map<String, int> terjualMap = {};
    final Map<String, String> namaMap = {};

    for (final order in selesaiOrders) {
      for (final item in order.items) {
        terjualMap[item.menuId] = (terjualMap[item.menuId] ?? 0) + item.jumlah;
        namaMap[item.menuId] = item.namaMenu;
      }
    }

    final sorted = terjualMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    menuTerlaris.value = sorted.take(3).map((e) {
      final menu = menus.firstWhereOrNull((m) => m.menuId == e.key);
      return MenuStat(
        id: e.key,
        nama: namaMap[e.key] ?? '-',
        harga: menu?.harga ?? 0.0,
        stok: menu?.stok ?? 0,
        terjual: e.value,
        fotoMenu: menu?.fotoMenu ?? '',
      );
    }).toList();
  }
}

class MenuStat {
  final String id;
  final String nama;
  final double harga;
  final int stok;
  final int terjual;
  final String fotoMenu;

  MenuStat({
    required this.id,
    required this.nama,
    required this.harga,
    required this.stok,
    required this.terjual,
    required this.fotoMenu,
  });
}
