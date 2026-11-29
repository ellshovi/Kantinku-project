import 'package:get/get.dart';
import '../../../data/models/stan_model.dart';
import '../../../data/repositories/stan_repository.dart';

class StanController extends GetxController {
  static StanController get instance => Get.find();

  final stanRepository = Get.put(StanRepository());

  final RxList<StanModel> allStan = <StanModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllStan();
  }

  // Fetch all stan
  Future<void> fetchAllStan() async {
    try {
      isLoading.value = true;

      final stans = await stanRepository.getAllStan();

      print('Jumlah stan: ${stans.length}');
      print('Data stan: $stans');

      allStan.assignAll(stans);
    } catch (e) {
      print('ERROR FETCH STAN: $e');

      Get.snackbar(
        'Error',
        'Gagal memuat data stan: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Get stan by ID
  Future<StanModel?> getStanById(String penjualId) async {
    try {
      return await stanRepository.getStanById(penjualId);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat detail stan: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }
  }

  // Refresh stan list
  Future<void> refreshStan() async {
    await fetchAllStan();
  }
}