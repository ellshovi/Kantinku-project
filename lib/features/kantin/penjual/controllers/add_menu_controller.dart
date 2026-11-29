import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../data/models/menu_model.dart';
import '../../../../data/repositories/menu_repository.dart';
import '../../../../utils/constants/enums.dart';

class AddMenuController extends GetxController {
  static AddMenuController get instance => Get.find();

  //===========================================================================
  // TEXT CONTROLLERS
  //===========================================================================

  final namaMenuController  = TextEditingController();
  final hargaController     = TextEditingController();
  final stokController      = TextEditingController();
  final deskripsiController = TextEditingController();

  //===========================================================================
  // OBSERVABLE
  //===========================================================================

  final Rx<File?> menuImage   = Rx<File?>(null);
  final RxString menuImageUrl = ''.obs;

  final RxString selectedCategory = 'Makanan'.obs;
  final RxBool isAvailable        = true.obs;
  final RxBool isLoading          = false.obs;

  /// stanId penjual yang sedang login — diisi saat onInit atau setEditMenu
  final RxString _stanId = ''.obs;

  final MenuRepository _menuRepository = Get.find<MenuRepository>();

  //===========================================================================
  // EDIT MODE
  //===========================================================================

  MenuModel? editingMenu;

  bool   get isEdit       => editingMenu != null;
  String get pageTitle    => isEdit ? 'Edit Menu'                 : 'Tambah Menu';
  String get pageSubtitle => isEdit ? 'Perbarui informasi menu Anda' : 'Atur dan tambah menu kantin Anda';
  String get buttonText   => isEdit ? 'Update Menu'               : 'Simpan Menu';

  //===========================================================================
  // INIT — fetch stanId milik penjual yang sedang login
  //===========================================================================

  @override
  void onInit() {
    super.onInit();
    _fetchStanId();
  }

  /// Cari stan berdasarkan penjualId di collection 'stans'
  /// Sesuaikan nama field jika berbeda (misal 'penjual_id' bukan 'penjualId')
  Future<void> _fetchStanId() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('penjual')
          .doc(uid)
          .get();

      if (doc.exists) {
        _stanId.value = doc.id;

        debugPrint("Stan/Penjual ditemukan");
        debugPrint("ID = ${doc.id}");
      } else {
        debugPrint("Penjual tidak ditemukan");
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  //===========================================================================
  // SET EDIT MENU — panggil dari ManageMenuScreen sebelum navigasi
  //===========================================================================

  void setEditMenu(MenuModel menu) {
    editingMenu = menu;

    namaMenuController.text  = menu.namaMenu;
    hargaController.text     = menu.harga.toInt().toString();
    stokController.text      = menu.stok.toString();
    deskripsiController.text = menu.deskripsi;

    selectedCategory.value =
        menu.kategori[0].toUpperCase() + menu.kategori.substring(1);

    isAvailable.value  = menu.isAvailable;
    menuImageUrl.value = menu.fotoMenu;

    // Gunakan stanId dari menu yang diedit (tidak perlu query ulang)
    if (menu.stanId.isNotEmpty) {
      _stanId.value = menu.stanId;
    }
  }

  //===========================================================================
  // PICK IMAGE
  //===========================================================================

  Future<void> pickMenuImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        menuImage.value = File(pickedFile.path);
      }
    } catch (e) {
      Get.snackbar(
        'Error', 'Gagal memilih gambar: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  //===========================================================================
  // VALIDASI
  //===========================================================================

  bool _validateForm() {
    if (namaMenuController.text.trim().isEmpty) {
      _warn('Nama menu tidak boleh kosong'); return false;
    }
    if (hargaController.text.trim().isEmpty) {
      _warn('Harga tidak boleh kosong'); return false;
    }
    if (stokController.text.trim().isEmpty) {
      _warn('Stok tidak boleh kosong'); return false;
    }
    // Gambar wajib hanya saat tambah menu baru
    if (!isEdit && menuImage.value == null && menuImageUrl.value.isEmpty) {
      _warn('Silakan pilih gambar menu'); return false;
    }
    if (_stanId.value.isEmpty) {
      _warn('Stan tidak ditemukan. Pastikan akun Anda sudah terdaftar sebagai penjual.');
      return false;
    }
    return true;
  }

  void _warn(String msg) => Get.snackbar(
    'Peringatan', msg,
    snackPosition: SnackPosition.TOP,
    backgroundColor: Colors.orange,
    colorText: Colors.white,
    icon: const Icon(Iconsax.warning_2, color: Colors.white),
  );

  //===========================================================================
  // SAVE MENU
  //===========================================================================

  Future<void> saveMenu() async {
    try {
      if (!_validateForm()) return;

      isLoading.value = true;

      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) throw 'User belum login.';

      // ── EDIT ──────────────────────────────────────────────────────────────
      if (isEdit) {
        final updatedMenu = editingMenu!.copyWith(
          namaMenu:    namaMenuController.text.trim(),
          deskripsi:   deskripsiController.text.trim(),
          harga:       double.tryParse(hargaController.text.trim()) ?? 0,
          stok:        int.tryParse(stokController.text.trim()) ?? 0,
          kategori:    _parseKategori(selectedCategory.value).name,
          isAvailable: isAvailable.value,
          stanId: _stanId.value,
          updatedAt:   DateTime.now(),
        );

        await _menuRepository.updateMenu(updatedMenu, menuImage.value);

        Get.back();
        Get.snackbar(
          'Berhasil', 'Menu berhasil diperbarui',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          icon: const Icon(Iconsax.tick_circle, color: Colors.white),
        );
      }

      // ── TAMBAH ────────────────────────────────────────────────────────────
      else {
        final menu = MenuModel(
          menuId:      '',
          stanId:      _stanId.value,        // ← terisi dari Firestore
          namaMenu:    namaMenuController.text.trim(),
          deskripsi:   deskripsiController.text.trim(),
          fotoMenu:    '',
          harga:       double.tryParse(hargaController.text.trim()) ?? 0,
          kategori:    _parseKategori(selectedCategory.value).name,
          penjualId:   currentUser.uid,
          isAvailable: isAvailable.value,
          stok:        int.tryParse(stokController.text.trim()) ?? 0,
          createdAt:   DateTime.now(),
          updatedAt:   DateTime.now(),
        );

        await _menuRepository.addMenu(menu, menuImage.value);

        _resetForm();
        Get.back();
        Get.snackbar(
          'Berhasil', 'Menu berhasil ditambahkan',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          icon: const Icon(Iconsax.tick_circle, color: Colors.white),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error', e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      debugPrint('[AddMenuController] $e');
    } finally {
      isLoading.value = false;
    }
  }

  //===========================================================================
  // PARSE KATEGORI
  //===========================================================================

  KategoriMenu _parseKategori(String value) {
    switch (value.toLowerCase()) {
      case 'minuman': return KategoriMenu.minuman;
      case 'camilan': return KategoriMenu.camilan;
      default:        return KategoriMenu.makanan;
    }
  }

  //===========================================================================
  // RESET
  //===========================================================================

  void _resetForm() {
    editingMenu = null;

    namaMenuController.clear();
    hargaController.clear();
    stokController.clear();
    deskripsiController.clear();

    menuImage.value        = null;
    menuImageUrl.value     = '';
    selectedCategory.value = 'Makanan';
    isAvailable.value      = true;

    // Jangan reset _stanId agar tambah menu berikutnya tidak perlu fetch ulang
  }

  //===========================================================================
  // DISPOSE
  //===========================================================================

  @override
  void onClose() {
    namaMenuController.dispose();
    hargaController.dispose();
    stokController.dispose();
    deskripsiController.dispose();
    super.onClose();
  }
}