import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:canteen/data/models/menu_model.dart';

// Digunakan oleh pembeli maupun penjual.
// Letakkan di: lib/data/repositories/menu_repository.dart

class MenuRepository extends GetxController {
  static MenuRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ---------------------------------------------------------------------------
  // IMAGE
  // ---------------------------------------------------------------------------

  /// Upload gambar menu ke Firebase Storage
  Future<String> uploadMenuImage(File imageFile, String menuId) async {
    try {
      final ref = _storage.ref().child('menu_images').child('$menuId.jpg');
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (e) {
      throw 'Gagal upload gambar: $e';
    }
  }

  // ---------------------------------------------------------------------------
  // CRUD
  // ---------------------------------------------------------------------------

  /// Tambah menu baru ke Firestore
  Future<String> addMenu(MenuModel menu, File? imageFile) async {
    try {
      final docRef = _db.collection('menus').doc();
      final menuId = docRef.id;

      String imageUrl = '';
      if (imageFile != null) {
        imageUrl = await uploadMenuImage(imageFile, menuId);
      }

      final updatedMenu = menu.copyWith(imageUrl: imageUrl);
      final menuData = updatedMenu.toMap();
      menuData['id'] = menuId;
      menuData['image_url'] = imageUrl;

      await docRef.set(menuData);
      return menuId;
    } catch (e) {
      throw 'Gagal menambahkan menu: $e';
    }
  }

  /// Update menu yang sudah ada
  Future<void> updateMenu(MenuModel menu, File? newImageFile) async {
    try {
      String? imageUrl = menu.imageUrl;

      if (newImageFile != null) {
        // Hapus gambar lama jika ada
        if (menu.imageUrl != null && menu.imageUrl!.isNotEmpty) {
          try {
            final oldRef = _storage.refFromURL(menu.imageUrl!);
            await oldRef.delete();
          } catch (e) {
            print('Gagal hapus gambar lama: $e');
          }
        }
        imageUrl = await uploadMenuImage(newImageFile, menu.id);
      }

      final updatedMenu = menu.copyWith(
        imageUrl: imageUrl,
        updatedAt: DateTime.now(),
      );

      await _db.collection('menus').doc(menu.id).update(updatedMenu.toMap());
    } catch (e) {
      throw 'Gagal update menu: $e';
    }
  }

  /// Hapus menu beserta gambarnya
  Future<void> deleteMenu(String menuId, String? imageUrl) async {
    try {
      if (imageUrl != null && imageUrl.isNotEmpty) {
        try {
          final ref = _storage.refFromURL(imageUrl);
          await ref.delete();
        } catch (e) {
          print('Gagal hapus gambar: $e');
        }
      }
      await _db.collection('menus').doc(menuId).delete();
    } catch (e) {
      throw 'Gagal menghapus menu: $e';
    }
  }

  // ---------------------------------------------------------------------------
  // QUERIES - One-time fetch
  // ---------------------------------------------------------------------------

  /// Get semua menu berdasarkan penjual ID (one-time fetch — dipakai pembeli)
  Future<List<MenuModel>> getMenusByPenjualId(String penjualId) async {
    final snapshot = await _db
        .collection('menus')
        .where('penjual_id', isEqualTo: penjualId)
        .get();
    return snapshot.docs.map((doc) => MenuModel.fromSnapshot(doc)).toList();
  }

  /// Get menu berdasarkan ID
  Future<MenuModel?> getMenuById(String menuId) async {
    try {
      final doc = await _db.collection('menus').doc(menuId).get();
      return doc.exists ? MenuModel.fromSnapshot(doc) : null;
    } catch (e) {
      print('Gagal mengambil data menu: $e');
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // QUERIES - Realtime stream
  // ---------------------------------------------------------------------------

  /// Get semua menu berdasarkan penjual ID (stream realtime — dipakai penjual)
  Stream<List<MenuModel>> watchMenusByPenjualId(String penjualId) {
    return _db
        .collection('menus')
        .where('penjual_id', isEqualTo: penjualId)
        .snapshots()
        .map((s) => s.docs.map((doc) => MenuModel.fromSnapshot(doc)).toList());
  }

  /// Get menu berdasarkan stan ID (stream realtime)
  Stream<List<MenuModel>> getMenusByStanId(String stanId) {
    return _db
        .collection('menus')
        .where('stanId', isEqualTo: stanId)
        .snapshots()
        .map((s) => s.docs.map((doc) => MenuModel.fromSnapshot(doc)).toList());
  }

  /// Get menu berdasarkan stan ID dan kategori (stream realtime)
  Stream<List<MenuModel>> getMenusByStanIdAndKategori(
    String stanId,
    KategoriMenu kategori,
  ) {
    return _db
        .collection('menus')
        .where('stanId', isEqualTo: stanId)
        .where('kategori', isEqualTo: kategori.name)
        .snapshots()
        .map((s) => s.docs.map((doc) => MenuModel.fromSnapshot(doc)).toList());
  }

  /// Get semua menu (stream realtime)
  Stream<List<MenuModel>> getAllMenus() {
    return _db
        .collection('menus')
        .snapshots()
        .map((s) => s.docs.map((doc) => MenuModel.fromSnapshot(doc)).toList());
  }

  /// Get menu yang available saja (stream realtime)
  Stream<List<MenuModel>> getAvailableMenus() {
    return _db
        .collection('menus')
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((s) => s.docs.map((doc) => MenuModel.fromSnapshot(doc)).toList());
  }

  // ---------------------------------------------------------------------------
  // STOK
  // ---------------------------------------------------------------------------

  /// Update stok menu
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

  /// Kurangi stok menu (untuk order)
  Future<void> reduceStok(String menuId, int quantity) async {
    try {
      final doc = await _db.collection('menus').doc(menuId).get();
      if (doc.exists) {
        final currentStok = doc.data()?['stok'] ?? 0;
        final newStok = currentStok - quantity;
        await updateStok(menuId, newStok >= 0 ? newStok : 0);
      }
    } catch (e) {
      throw 'Gagal mengurangi stok: $e';
    }
  }

  /// Toggle ketersediaan menu
  Future<void> toggleAvailability(String menuId, bool isAvailable) async {
    try {
      await _db.collection('menus').doc(menuId).update({
        'isAvailable': isAvailable,
        'updated_at': Timestamp.now(),
      });
    } catch (e) {
      throw 'Gagal update ketersediaan: $e';
    }
  }
}
