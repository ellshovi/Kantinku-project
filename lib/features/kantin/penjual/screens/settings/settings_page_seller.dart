import 'package:canteen/features/authentication/controllers/signin/auth_controller.dart';
import 'package:canteen/features/authentication/screens/onboarding/onboarding.dart';
import 'package:canteen/features/kantin/controllers/profile_controller.dart';
import 'package:canteen/features/kantin/penjual/screens/settings/rekomendasi_pesanan.dart';
import 'package:canteen/features/kantin/penjual/screens/settings/tentang.dart';
import 'package:canteen/features/kantin/penjual/screens/settings/ubah_email_dan_kata_sandi.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/constants/image_strings.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../common/widgets/custom_shapes/curved_edges/curved_edges_widget.dart';
import '../../../../../utils/constants/text_strings.dart';
import '../../../../../utils/helpers/helper_functions.dart';
import 'edit_profil_seller.dart';

class SettingsPageSeller extends StatefulWidget {
  final String userType;
  SettingsPageSeller({super.key, required this.userType});

  @override
  State<SettingsPageSeller> createState() => _SettingsPageSellerState();
  final ProfileController profileController = Get.find<ProfileController>();
}

class _SettingsPageSellerState extends State<SettingsPageSeller> {
  final AuthController authController = Get.put(AuthController());
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final ProfileController profileController = Get.find<ProfileController>();

  String? _userName;
  String? _userEmail;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    getUserInfo();
  }

  Future<void> getUserInfo() async {
    await profileController.loadUserData(); // delegasi ke controller
    setState(() {
      _userName = profileController.userName.value;
      _userEmail = FirebaseAuth.instance.currentUser?.email ?? '';
      _isLoading = false;
    });
  }

  Widget _buildImageSourceOption(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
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

  void signOutAkunAlert(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(
            TTexts.alertLogoutTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          content: const Text(TTexts.alertLogoutSubTitle),
          actions: [
            CupertinoDialogAction(
              child: Text(
                TTexts.alertLogoutActionsNo,
                style: Theme.of(context).textTheme.labelSmall,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              child: Text(
                TTexts.alertLogoutActionsYes,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                _showLoadingDialog();

                GoogleSignIn googleSignIn = GoogleSignIn();
                FirebaseAuth auth = FirebaseAuth.instance;
                await auth.signOut();
                await googleSignIn.signOut();
                await authController.clearUserType();
                Get.back();
                Get.offAll(() => const OnBoardingScreen());
              },
            ),
          ],
        );
      },
    );
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 15),
              Text('Signing out...'),
            ],
          ),
        ),
      ),
    );
  }

  void _showImageSourcePicker() {
    final profileCtrl = Get.find<ProfileController>();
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
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text('Pilih Foto Profil',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageSourceOption(context,
                    icon: Iconsax.camera, label: 'Kamera',
                    onTap: () async {
                      Navigator.pop(context);
                      await profileCtrl.pickAndUploadImage(ImageSource.camera);
                    }),
                _buildImageSourceOption(context,
                    icon: Iconsax.gallery, label: 'Galeri',
                    onTap: () async {
                      Navigator.pop(context);
                      await profileCtrl.pickAndUploadImage(ImageSource.gallery);
                    }),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),
            _buildBody(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return CurvedEdgesWidget(
      child: Container(
        width: MediaQuery.of(context).size.width,
        height: 230,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              TColors.primary,
              TColors.primary.withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                Stack(
                  children: [
                    Obx(() {
                      ImageProvider imageProvider;
                      if (profileController.profileImageFile.value != null) {
                        imageProvider = FileImage(profileController.profileImageFile.value!);
                      } else if (profileController.profileImageUrl.value.isNotEmpty) {
                        imageProvider = NetworkImage(profileController.profileImageUrl.value);
                      } else {
                        imageProvider = const AssetImage(TImages.profilePict);
                      }

                      return Stack(
                        children: [
                          CircleAvatar(
                            maxRadius: 45,
                            backgroundColor: Colors.white,
                            child: CircleAvatar(
                              maxRadius: 42,
                              backgroundImage: imageProvider,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _showImageSourcePicker,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.15),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Iconsax.camera,
                                  size: 16,
                                  color: TColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _userName ?? 'Pengguna',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    widget.userType,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          const SizedBox(height: 10),
          _buildSection(
            context,
            title: 'Profil',
            items: [
              _SettingItem(
                icon: Iconsax.user_edit,
                title: 'Edit Profil',
                onTap: () async {
                  await Get.to(() => const EditProfil());
                  getUserInfo();
                },
              ),
              _SettingItem(
                icon: Iconsax.key,
                title: 'Ubah E-mail & Kata Sandi',
                onTap: () => Get.to(() => const UbahEmailDanKataSandi()),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildSection(
            context,
            title: 'Lainnya',
            items: [
              _SettingItem(
                icon: Iconsax.star,
                title: 'Rekomendasi Pesanan',
                onTap: () => Get.to(() => const RekomendasiPesanan()),
              ),
              _SettingItem(
                icon: Iconsax.info_circle,
                title: 'Tentang',
                onTap: () => Get.to(() => const Tentang()),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildLogoutCard(context),
          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required String title, required List<_SettingItem> items}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 5, bottom: 10),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.grey[300] : Colors.grey[700],
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[850] : Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  _buildSettingTile(
                    context,
                    icon: item.icon,
                    title: item.title,
                    onTap: item.onTap,
                  ),
                  if (index < items.length - 1)
                    Divider(
                        height: 1,
                        indent: 60,
                        color: isDark ? Colors.grey[700] : Colors.grey[200]
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingTile(BuildContext context, {required IconData icon, required String title, required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: TColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 24, color: TColors.primary),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[500]
                      : Colors.grey[400]
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.red[900]!.withOpacity(0.2) : Colors.red[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
            color: isDark ? Colors.red[700]! : Colors.red[200]!
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => signOutAkunAlert(context),
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.red[800]!.withOpacity(0.3)
                        : Colors.red[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                      Iconsax.logout,
                      size: 24,
                      color: isDark ? Colors.red[400] : Colors.red
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    'Sign Out',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.red[300] : Colors.red[700],
                    ),
                  ),
                ),
                Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: isDark ? Colors.red[400] : Colors.red[300]
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  _SettingItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });
}