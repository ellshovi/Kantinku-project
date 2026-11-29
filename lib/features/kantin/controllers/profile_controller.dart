import 'dart:io';
import 'package:canteen/common/widgets/loaders/snackbars/custom_snackbar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:canteen/data/services/cloudinary_service.dart';

class ProfileController extends GetxController {
  static ProfileController get instance => Get.find();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final Rx<File?> profileImageFile = Rx<File?>(null);
  final RxString profileImageUrl = ''.obs;
  final RxString userName = ''.obs;
  final RxString namaStan = ''.obs;
  final RxString userEmail = ''.obs;
  final RxBool isStanActive = true.obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  Future<void> loadUserData() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) return;

      DocumentSnapshot? userDoc;

      final penjualDoc =
      await _firestore.collection('penjual').doc(user.uid).get();
      final pembeliDoc =
      await _firestore.collection('pembeli').doc(user.uid).get();

      if (penjualDoc.exists) {
        userDoc = penjualDoc;
      } else if (pembeliDoc.exists) {
        userDoc = pembeliDoc;
      }

      if (userDoc != null && userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>;
        userName.value = data['username'] ?? user.displayName ?? 'Pengguna';
        namaStan.value = data['nama_stan'] ?? 'Stan Penjual';
        profileImageUrl.value =
            data['profile_image_url'] ?? user.photoURL ?? '';
        userEmail.value = user.email ?? data['email'] ?? '';
        isStanActive.value = data['is_stan_active'] ?? true;
      } else {
        userName.value = user.displayName ?? 'Pengguna';
        profileImageUrl.value = user.photoURL ?? '';
        userEmail.value = user.email ?? '';
      }
    } catch (_) {
      // Gagal load data — tampilan tetap default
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
      profileImageFile.value = file;

      CustomSnackbar.custom(
        title: 'Mengupload...',
        message: 'Sedang menyimpan foto profil',
        backgroundColor: Colors.blue,
        icon: Icons.cloud_upload,
      );

      final user = _auth.currentUser;
      if (user == null) return;

      final penjualRef = _firestore.collection('penjual').doc(user.uid);
      final pembeliRef = _firestore.collection('pembeli').doc(user.uid);
      final penjualDoc = await penjualRef.get();
      final pembeliDoc = await pembeliRef.get();
      final userType = penjualDoc.exists ? 'penjual' : 'pembeli';

      // ✅ Pakai uploadProfileImage() bukan uploadImage()
      final downloadUrl = await CloudinaryService.uploadProfileImage(
        file,
        userId: user.uid,
        username: userName.value,
        userType: userType,
      );

      if (downloadUrl == null) throw Exception('Upload gagal');

      profileImageUrl.value = downloadUrl;

      // Update Firestore di collection yang sesuai
      final batch = _firestore.batch();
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
    } catch (_) {
      Get.snackbar(
        'Gagal',
        'Foto profil gagal diperbarui',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
