import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../common/widgets/loaders/loaders.dart';
import '../../../../../common/widgets/loaders/loading_animations.dart';
import '../../../../../utils/constants/colors.dart';
import '../../../../../utils/helpers/helper_functions.dart';

class EditProfil extends StatefulWidget {
  const EditProfil({super.key});

  @override
  State<EditProfil> createState() => _EditProfilState();
}

class _EditProfilState extends State<EditProfil> {
  final _formKey = GlobalKey<FormState>();
  final _namaStanController = TextEditingController();
  final _namaPenjualController = TextEditingController();
  final _emailController = TextEditingController();

  File? _profileImage;
  String? _currentImageUrl;
  bool isLoadingPage = true;   // untuk loading awal halaman
  bool isSaving = false;       // untuk loading tombol simpan
  bool isGoogleUser = false;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => isLoadingPage = true);

    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      isGoogleUser = user.providerData
          .any((info) => info.providerId == 'google.com');

      DocumentSnapshot doc =
      await _firestore.collection('penjual').doc(user.uid).get();

      if (doc.exists) {
        Map<String, dynamic> userData = doc.data() as Map<String, dynamic>;
        setState(() {
          _namaStanController.text = userData['shopName'] ?? '';
          _namaPenjualController.text = userData['username'] ?? '';
          _emailController.text = userData['email'] ?? user.email ?? '';
          _currentImageUrl = userData['userImg'] ?? '';
        });
      }
    } catch (e) {
      Loaders.error('Gagal memuat data: $e');
    } finally {
      setState(() => isLoadingPage = false);
    }
  }

  Future<void> _pickProfileImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
      );
      if (pickedFile != null) {
        setState(() => _profileImage = File(pickedFile.path));
      }
    } catch (e) {
      Loaders.error('Gagal memilih gambar: $e');
    }
  }

  Future<String?> _uploadImage() async {
    if (_profileImage == null) return _currentImageUrl;

    try {
      User? user = _auth.currentUser;
      if (user == null) return null;

      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('${user.uid}.jpg');

      await ref.putFile(_profileImage!);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      User? user = _auth.currentUser;
      if (user == null) throw Exception('User tidak ditemukan');

      String? imageUrl = await _uploadImage();

      await _firestore.collection('penjual').doc(user.uid).update({
        'shopName': _namaStanController.text.trim(),
        'username': _namaPenjualController.text.trim(),
        if (imageUrl != null) 'userImg': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Tampilkan snackbar success DULU, baru navigasi
      Loaders.success('Profil berhasil diperbarui');

      // Kembali ke settings dan bawa result true agar settings refresh
      await Future.delayed(const Duration(milliseconds: 500));
      Get.back(result: true);
    } catch (e) {
      Loaders.error('Gagal menyimpan profil: $e');
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  void dispose() {
    _namaStanController.dispose();
    _namaPenjualController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    // Loading awal — tampilkan skeleton/loading page
    if (isLoadingPage) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Edit Profil'),
          leading: IconButton(
            icon: const Icon(Iconsax.arrow_left),
            onPressed: () => Get.back(),
          ),
        ),
        body: const Center(child: FoodLoadingAnimation()),
      );
    }

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      appBar: AppBar(
        title: const Text('Edit Profil'),
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          // Tombol back dinonaktifkan saat sedang menyimpan
          onPressed: isSaving ? null : () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // ── Profile Image ──────────────────────────────────
                Center(
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border:
                          Border.all(color: TColors.primary, width: 3),
                        ),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundImage: _profileImage != null
                              ? FileImage(_profileImage!) as ImageProvider
                              : (_currentImageUrl != null &&
                              _currentImageUrl!.isNotEmpty)
                              ? NetworkImage(_currentImageUrl!)
                          as ImageProvider
                              : null,
                          child: (_profileImage == null &&
                              (_currentImageUrl == null ||
                                  _currentImageUrl!.isEmpty))
                              ? const Icon(Iconsax.user, size: 50)
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: isSaving ? null : _pickProfileImage,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: TColors.primary,
                              shape: BoxShape.circle,
                              border:
                              Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Iconsax.camera,
                                color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ── Nama Stan ──────────────────────────────────────
                _buildTextField(
                  controller: _namaStanController,
                  label: 'Nama Stan',
                  hint: 'Masukkan nama stan',
                  icon: Iconsax.shop,
                  validator: (v) =>
                  (v == null || v.isEmpty) ? 'Nama stan tidak boleh kosong' : null,
                ),

                const SizedBox(height: 16),

                _buildTextField(
                  controller: _namaPenjualController,
                  label: 'Nama Penjual',
                  hint: 'Masukkan nama penjual',
                  icon: Iconsax.user,
                  validator: (v) =>
                  (v == null || v.isEmpty) ? 'Nama penjual tidak boleh kosong' : null,
                ),

                const SizedBox(height: 16),

                _buildTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'email@example.com',
                  icon: Iconsax.sms,
                  readOnly: true,
                  enabled: false,
                  suffixIcon: isGoogleUser
                      ? Padding(
                    padding: const EdgeInsets.all(12),
                    child: Icon(Icons.confirmation_num,
                        color: Colors.grey[600], size: 20),
                  )
                      : null,
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TColors.primary,
                      disabledBackgroundColor:
                      TColors.primary.withOpacity(0.7),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isSaving
                        ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Menyimpan...',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ],
                    )
                        : const Text(
                      'Simpan Perubahan',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool readOnly = false,
    bool enabled = true,
    Widget? suffixIcon,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: dark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          readOnly: readOnly,
          enabled: enabled && !isSaving, // nonaktifkan saat menyimpan
          style: TextStyle(color: dark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: dark ? Colors.grey[800] : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                  color: dark ? Colors.grey[700]! : Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                  color: dark ? Colors.grey[700]! : Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
              const BorderSide(color: TColors.primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}