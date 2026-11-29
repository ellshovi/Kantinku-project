import 'dart:io';
import 'package:canteen/data/services/cloudinary_service.dart';
import 'package:canteen/utils/logging/logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:canteen/data/models/menu_model.dart';

class MenuRepository extends GetxController {
  static MenuRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------------------------------------------------------------------------
  // IMAGE
  // ---------------------------------------------------------------------------

  Future<String> uploadMenuImage(File imageFile, String menuId, String penjualId) async {
    final url = await CloudinaryService.uploadMenuImage(
      imageFile,
      menuId: menuId,
      penjualId: penjualId,
    );
    if (url == null) throw 'Gagal upload foto menu ke Cloudinary';
    return url;
  }

  // ---------------------------------------------------------------------------
  // CRUD
  // ---------------------------------------------------------------------------

  Future<String> addMenu(MenuModel menu, File? imageFile) async {
    try {
      final docRef = _db.collection('menus').doc();
      final menuId = docRef.id;

      String fotoMenu = '';
      if (imageFile != null) {
        fotoMenu = await uploadMenuImage(imageFile, menuId, menu.penjualId);
      }

      await docRef.set(menu.copyWith(menuId: menuId, fotoMenu: fotoMenu).toMap());
      return menuId;
    } catch (e) {
      throw 'Gagal menambahkan menu: $e';
    }
  }

  Future<void> updateMenu(MenuModel menu, File? newImageFile) async {
    try {
      String fotoMenu = menu.fotoMenu;

      if (newImageFile != null) {
        // Cloudinary: upload baru saja, public_id sama → otomatis overwrite
        // karena kita pakai publicId: 'menu_${penjualId}_${menuId}' yang konsisten
        fotoMenu = await uploadMenuImage(newImageFile, menu.menuId, menu.penjualId);
      }

      await _db
          .collection('menus')
          .doc(menu.menuId)
          .update(menu.copyWith(fotoMenu: fotoMenu, updatedAt: DateTime.now()).toMap());
    } catch (e) {
      throw 'Gagal update menu: $e';
    }
  }

  Future<void> deleteMenu(String menuId) async {
    try {
      await _db.collection('menus').doc(menuId).delete();
      // Catatan: foto di Cloudinary tidak otomatis terhapus.
      // Untuk hapus dari Cloudinary butuh signed request (API key + secret).
      // Untuk skripsi ini cukup hapus dari Firestore saja.
    } catch (e) {
      throw 'Gagal menghapus menu: $e';
    }
  }

  // ---------------------------------------------------------------------------
  // QUERIES - One-time fetch
  // ---------------------------------------------------------------------------

  Future<List<MenuModel>> getMenusByPenjualId(String penjualId) async {
    final snapshot = await _db
        .collection('menus')
        .where('penjual_id', isEqualTo: penjualId)
        .get();
    return snapshot.docs.map((doc) => MenuModel.fromSnapshot(doc)).toList();
  }

  Future<MenuModel?> getMenuById(String menuId) async {
    try {
      final doc = await _db.collection('menus').doc(menuId).get();
      return doc.exists ? MenuModel.fromSnapshot(doc) : null;
    } catch (e) {
      LoggerHelper.error('Gagal mengambil data menu: $menuId', e);
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // QUERIES - Realtime stream
  // ---------------------------------------------------------------------------

  Stream<List<MenuModel>> watchMenusByPenjualId(String penjualId) {
    return _db
        .collection('menus')
        .where('penjual_id', isEqualTo: penjualId)
        .snapshots()
        .map((s) => s.docs.map((doc) => MenuModel.fromSnapshot(doc)).toList());
  }

  Stream<List<MenuModel>> getMenusByStanId(String stanId) {
    return _db
        .collection('menus')
        .where('stan_id', isEqualTo: stanId)
        .snapshots()
        .map((s) => s.docs.map((doc) => MenuModel.fromSnapshot(doc)).toList());
  }

  Stream<List<MenuModel>> getMenusByStanIdAndKategori(String stanId, String kategori) {
    return _db
        .collection('menus')
        .where('stan_id', isEqualTo: stanId)
        .where('kategori', isEqualTo: kategori)
        .snapshots()
        .map((s) => s.docs.map((doc) => MenuModel.fromSnapshot(doc)).toList());
  }

  Stream<List<MenuModel>> getAllMenus() {
    return _db
        .collection('menus')
        .snapshots()
        .map((s) => s.docs.map((doc) => MenuModel.fromSnapshot(doc)).toList());
  }

  Stream<List<MenuModel>> getAvailableMenus() {
    return _db
        .collection('menus')
        .where('is_available', isEqualTo: true)
        .snapshots()
        .map((s) => s.docs.map((doc) => MenuModel.fromSnapshot(doc)).toList());
  }

  // ---------------------------------------------------------------------------
  // STOK
  // ---------------------------------------------------------------------------

  Future<void> updateStok(String menuId, int newStok) async {
    try {
      await _db.collection('menus').doc(menuId).update({
        'stok': newStok,
        'updated_at': Timestamp.now(),
      });
    } catch (e) {
      throw 'Gagal update stok: $e';
    }
  }

  Future<void> reduceStok(String menuId, int quantity) async {
    try {
      final doc = await _db.collection('menus').doc(menuId).get();
      if (doc.exists) {
        final currentStok = (doc.data()?['stok'] as num?)?.toInt() ?? 0;
        await updateStok(menuId, (currentStok - quantity).clamp(0, currentStok));
      }
    } catch (e) {
      throw 'Gagal mengurangi stok: $e';
    }
  }


  Future<void> toggleAvailability(String menuId, bool isAvailable) async {
    try {
      await _db.collection('menus').doc(menuId).update({
        'is_available': isAvailable,
        'updated_at': Timestamp.now(),
      });
    } catch (e) {
      throw 'Gagal update ketersediaan: $e';
    }
  }
}