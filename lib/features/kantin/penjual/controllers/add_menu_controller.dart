import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../data/models/menu_model.dart';
import '../../../../data/repositories/menu_repository.dart';

class AddMenuController extends GetxController {
  static AddMenuController get instance => Get.find();

  // Text Controllers
  final namaMenuController = TextEditingController();
  final hargaController = TextEditingController();
  final stokController = TextEditingController();
  final deskripsiController = TextEditingController();

  // Observable variables
  final Rx<File?> menuImage = Rx<File?>(null);
  final RxString selectedCategory = 'Makanan'.obs;
  final RxBool isAvailable = true.obs;
  final RxBool isLoading = false.obs;

  final MenuRepository _menuRepository = Get.find<MenuRepository>();

  /// Pilih gambar dari galeri
  Future<void> pickMenuImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        menuImage.value = File(pickedFile.path);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memilih gambar: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Validasi input form
  bool _validateForm() {
    if (namaMenuController.text.trim().isEmpty) {
      Get.snackbar(
        'Peringatan',
        'Nama menu tidak boleh kosong',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        icon: const Icon(Iconsax.warning_2, color: Colors.white),
      );
      return false;
    }

    if (hargaController.text.trim().isEmpty) {
      Get.snackbar(
        'Peringatan',
        'Harga tidak boleh kosong',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        icon: const Icon(Iconsax.warning_2, color: Colors.white),
      );
      return false;
    }

    if (stokController.text.trim().isEmpty) {
      Get.snackbar(
        'Peringatan',
        'Stok tidak boleh kosong',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        icon: const Icon(Iconsax.warning_2, color: Colors.white),
      );
      return false;
    }

    if (menuImage.value == null) {
      Get.snackbar(
        'Peringatan',
        'Silakan pilih gambar menu',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        icon: const Icon(Iconsax.warning_2, color: Colors.white),
      );
      return false;
    }

    return true;
  }

  /// Simpan menu ke Firebase
  Future<void> saveMenu() async {
    try {
      // Validasi form
      if (!_validateForm()) return;

      // Set loading
      isLoading.value = true;

      // ✅ GUNAKAN USER YANG SEDANG LOGIN
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw 'User tidak terautentikasi. Silakan login terlebih dahulu.';
      }

      // Generate unique ID
      final menuId = DateTime.now().millisecondsSinceEpoch.toString();

      // Buat MenuModel
      final menu = MenuModel(
        id: menuId,
        namaMenu: namaMenuController.text.trim(),
        kategori: _parseKategori(selectedCategory.value),
        harga: int.parse(hargaController.text.trim()),
        stok: int.parse(stokController.text.trim()),
        deskripsi: deskripsiController.text.trim(),
        imageUrl: '', // Akan diisi setelah upload
        isAvailable: isAvailable.value,
        penjualId: currentUser.uid, // ✅ Gunakan UID user yang login
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        stanId: '',
      );

      /// Simpan ke Firebase
      await _menuRepository.addMenu(menu, menuImage.value);

      /// Reset form
      _resetForm();

      /// Tampilkan success message
      Get.back();
      Get.snackbar(
        'Berhasil',
        'Menu "${menu.namaMenu}" berhasil ditambahkan',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        icon: const Icon(Iconsax.tick_circle, color: Colors.white),
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
      print('Error detail: $e'); // Untuk debugging
    } finally {
      isLoading.value = false;
    }
  }

  KategoriMenu _parseKategori(String value) {
    switch (value.toLowerCase()) {
      case 'minuman': return KategoriMenu.minuman;
      case 'camilan': return KategoriMenu.camilan;
      default: return KategoriMenu.makanan;
    }
  }

  /// Reset form setelah berhasil simpan
  void _resetForm() {
    namaMenuController.clear();
    hargaController.clear();
    stokController.clear();
    deskripsiController.clear();
    menuImage.value = null;
    selectedCategory.value = 'Makanan';
    isAvailable.value = true;
  }

  @override
  void onClose() {
    namaMenuController.dispose();
    hargaController.dispose();
    stokController.dispose();
    deskripsiController.dispose();
    super.onClose();
  }
}