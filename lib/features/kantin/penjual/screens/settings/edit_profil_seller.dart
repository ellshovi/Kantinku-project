import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../common/widgets/loaders/loaders.dart';
import '../../../../../common/widgets/loaders/loading_animations.dart';
import '../../../../../data/services/cloudinary_service.dart';
import '../../../../../utils/constants/colors.dart';
import '../../../../../utils/helpers/helper_functions.dart';
import '../../../controllers/profile_controller.dart';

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
  final ProfileController profileController = Get.find<ProfileController>();

  File? _profileImage;
  String? _currentImageUrl;
  bool isLoadingPage = true;
  bool isSaving = false;
  bool isGoogleUser = false;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Widget _buildImageSourceOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: TColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: TColors.primary.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: TColors.primary),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  Future<void> _loadUserData() async {
    setState(() => isLoadingPage = true);

    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      isGoogleUser =
          user.providerData.any((info) => info.providerId == 'google.com');

      DocumentSnapshot doc =
          await _firestore.collection('penjual').doc(user.uid).get();

      if (doc.exists) {
        Map<String, dynamic> userData = doc.data() as Map<String, dynamic>;
        setState(() {
          _namaStanController.text =
              userData['nama_stan'] ?? userData['shopName'] ?? '';
          _namaPenjualController.text = userData['username'] ?? '';
          _emailController.text = userData['email'] ?? user.email ?? '';
          _currentImageUrl = userData['profile_seller'] ?? '';
        });
      }
    } catch (e) {
      Loaders.error('Gagal memuat data: $e');
    } finally {
      setState(() => isLoadingPage = false);
    }
  }

  Future<void> _showImageSourcePicker() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text('Pilih Foto Profil',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageSourceOption(context,
                    icon: Iconsax.camera, label: 'Kamera', onTap: () async {
                  Navigator.pop(context);
                  await profileController
                      .pickAndUploadImage(ImageSource.camera);
                }),
                _buildImageSourceOption(context,
                    icon: Iconsax.gallery, label: 'Galeri', onTap: () async {
                  Navigator.pop(context);
                  await profileController
                      .pickAndUploadImage(ImageSource.gallery);
                }),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<String?> _uploadImage() async {
    if (_profileImage == null) return _currentImageUrl;

    try {
      User? user = _auth.currentUser;
      if (user == null) return null;

      final url = await CloudinaryService.uploadProfileImage(
        _profileImage!,
        userId: user.uid,
        username: _namaPenjualController.text.trim(),
        userType: 'penjual',
      );
      return url ?? _currentImageUrl;
    } catch (e) {
      return null;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      User? user = _auth.currentUser;
      if (user == null) throw Exception('User tidak ditemukan');

      String? profileSeller = await _uploadImage();

      await _firestore.collection('penjual').doc(user.uid).update({
        'nama_stan': _namaStanController.text.trim(),
        'username': _namaPenjualController.text.trim(),
        if (profileSeller != null) 'profile_seller': profileSeller,
        'updated_at': FieldValue.serverTimestamp(),
      });

      Loaders.success('Profil berhasil diperbarui');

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

    if (isLoadingPage) {
      return Scaffold(
        backgroundColor: dark ? TColors.black : Colors.grey[50],
        body: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [TColors.primary, TColors.primary.withOpacity(0.8)],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: isSaving ? null : () => Get.back(),
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                            size: 20,
                          ),
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Edit Profil',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Perbarui informasi profil Anda',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      )),
                    ],
                  ),
                ),
              ),
            ),
            const Expanded(
                child: Center(
              child: FoodLoadingAnimation(),
            )),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [TColors.primary, TColors.primary.withOpacity(0.8)],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 30, 16, 35),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: isSaving ? null : () => Get.back(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20,
                        ),
                        padding: const EdgeInsets.all(8),
                        constraints: const BoxConstraints(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Edit Profil',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Perbarui informasi profilmu',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Profile Image
                      Center(
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: TColors.primary, width: 3),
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
                                onTap: isSaving ? null : _showImageSourcePicker,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: TColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 2),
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

                      // Nama Stan
                      _buildTextField(
                        controller: _namaStanController,
                        label: 'Nama Stan',
                        hint: 'Masukkan nama stan',
                        icon: Iconsax.shop,
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Nama stan tidak boleh kosong'
                            : null,
                      ),

                      const SizedBox(height: 16),

                      _buildTextField(
                        controller: _namaPenjualController,
                        label: 'Nama Penjual',
                        hint: 'Masukkan nama penjual',
                        icon: Iconsax.user,
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Nama penjual tidak boleh kosong'
                            : null,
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
                                          color: Colors.white,
                                          strokeWidth: 2.5),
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
          ),
        ],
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
          enabled: enabled && !isSaving,
          // nonaktifkan saat menyimpan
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
              borderSide: const BorderSide(color: TColors.primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
