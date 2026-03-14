import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ProfileController extends GetxController {
  static ProfileController get instance => Get.find();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final Rx<File?> profileImageFile = Rx<File?>(null);
  final RxString profileImageUrl = ''.obs;
  final RxString userName = ''.obs;
  final RxString namaStan = ''.obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  Future<void> loadUserData() async {
    try {
      isLoading.value = true;
      User? user = _auth.currentUser;
      if (user == null) return;

      DocumentSnapshot? userDoc;

      DocumentSnapshot penjualDoc =
      await _firestore.collection('penjual').doc(user.uid).get();
      DocumentSnapshot pembeliDoc =
      await _firestore.collection('pembeli').doc(user.uid).get();

      if (penjualDoc.exists) {
        userDoc = penjualDoc;
      } else if (pembeliDoc.exists) {
        userDoc = pembeliDoc;
      }

      if (userDoc != null && userDoc.exists) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;

        userName.value = data['username'] ?? user.displayName ?? 'Pengguna';
        namaStan.value = data['shop_name'] ?? 'Stan Penjual';
        profileImageUrl.value = data['profile_image_url'] ?? user.photoURL ?? '';
      } else {
        userName.value = user.displayName ?? 'Pengguna';
        profileImageUrl.value = user.photoURL ?? '';
      }
    } catch (e) {
      debugPrint('Error loadUserData: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickAndUploadImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 800,
      );

      if (pickedFile == null) return;

      final file = File(pickedFile.path);
      profileImageFile.value = file; // tampilkan lokal dulu (responsif)

      User? user = _auth.currentUser;
      if (user == null) return;

      /// Upload ke Firebase Storage
      final ref = _storage
          .ref()
          .child('profile_images')
          .child('${user.uid}.jpg');

      await ref.putFile(file);
      final downloadUrl = await ref.getDownloadURL();

      /// Update Firestore di kedua collection (jaga-jaga)
      profileImageUrl.value = downloadUrl;

      final batch = _firestore.batch();

      final penjualRef =
      _firestore.collection('penjual').doc(user.uid);
      final pembeliRef =
      _firestore.collection('pembeli').doc(user.uid);

      DocumentSnapshot penjualDoc = await penjualRef.get();
      DocumentSnapshot pembeliDoc = await pembeliRef.get();

      if (penjualDoc.exists) {
        batch.update(penjualRef, {'profile_image_url': downloadUrl});
      }
      if (pembeliDoc.exists) {
        batch.update(pembeliRef, {'profile_image_url': downloadUrl});
      }

      await batch.commit();

      Get.snackbar(
        'Berhasil',
        'Foto profil berhasil diperbarui',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('Error pickAndUploadImage: $e');
      Get.snackbar(
        'Gagal',
        'Foto profil gagal diperbarui: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}