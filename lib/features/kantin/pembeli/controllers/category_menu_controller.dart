import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../../data/models/menu_model.dart';
import '../../../../data/repositories/stan_repository.dart';

class CategoryMenuController extends GetxController {
  static CategoryMenuController get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final RxList<MenuModel> menus = <MenuModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final StanRepository _stanRepository = Get.find();
  final RxString searchQuery = ''.obs;
  final RxString activeFilter = 'semua'.obs;

  final RxMap<String, String> shopNames = <String, String>{}.obs;

  /// Panggil ini dari halaman kategori
  Future<void> fetchMenusByKategori(String kategori) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final snapshot = await _db
          .collection('menus')
          .where('kategori', isEqualTo: kategori)
          .where('is_available', isEqualTo: true)
          .get();

      menus.value = snapshot.docs
          .map((doc) => MenuModel.fromQuerySnapshot(doc))
          .toList();
      shopNames.assignAll(
        await _stanRepository.getShopNames(),
      );

    } catch (e) {
      errorMessage.value = 'Gagal memuat menu: $e';
    } finally {
      isLoading.value = false;
    }
  }
}