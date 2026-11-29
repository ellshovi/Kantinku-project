import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../data/models/menu_model.dart';
import '../../../../../data/models/order_model.dart';

class MenuRekomendasi {
  final String menuId;
  final String namaMenu;
  final String kategori;
  final double harga;
  final String fotoMenu;
  final int sales;

  MenuRekomendasi({
    required this.menuId,
    required this.namaMenu,
    required this.kategori,
    required this.harga,
    required this.fotoMenu,
    required this.sales,
  });

  String get hargaFormatted => NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  ).format(harga);
}

class RekomendasiPesananController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final RxList<MenuRekomendasi> allRekomendasi = <MenuRekomendasi>[].obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchRekomendasi();
  }

  Future<void> fetchRekomendasi() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // 1. Ambil semua menu
      final menuSnapshot = await _db.collection('menus').get();
      final menus = menuSnapshot.docs
          .map((doc) => MenuModel.fromQuerySnapshot(doc))
          .toList();

      // 2. Ambil semua order yang sudah selesai
      final orderSnapshot = await _db
          .collection('orders')
          .where('status', isEqualTo: 'selesai')
          .get();

      // 3. Hitung jumlah terjual per menuId
      final Map<String, int> salesCount = {};
      for (final doc in orderSnapshot.docs) {
        final order = OrderModel.fromSnapshot(doc);
        for (final item in order.items) {
          salesCount[item.menuId] = (salesCount[item.menuId] ?? 0) + item.jumlah;
        }
      }

      // 4. Gabungkan & buat list rekomendasi
      final result = menus.map((menu) {
        return MenuRekomendasi(
          menuId: menu.menuId,
          namaMenu: menu.namaMenu,
          kategori: menu.kategori,
          harga: menu.harga,
          fotoMenu: menu.fotoMenu,
          sales: salesCount[menu.menuId] ?? 0,
        );
      }).toList();

      // Default sort: terlaris
      result.sort((a, b) => b.sales.compareTo(a.sales));
      allRekomendasi.assignAll(result);

    } catch (e) {
      errorMessage.value = 'Gagal memuat data: $e';
    } finally {
      isLoading.value = false;
    }
  }
}