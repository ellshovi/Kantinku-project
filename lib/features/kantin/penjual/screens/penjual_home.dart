import 'package:canteen/data/repositories/user_repository.dart';
import 'package:canteen/features/kantin/penjual/screens/history/history_page_seller.dart';
import 'package:canteen/features/kantin/penjual/screens/home/homepage_seller.dart';
import 'package:canteen/features/kantin/penjual/screens/notifications/notifications_page_seller.dart';
import 'package:canteen/features/kantin/penjual/screens/settings/settings_page_seller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/helpers/helper_functions.dart';

class SellerNavigationScreen extends StatefulWidget {
  const SellerNavigationScreen({super.key});

  @override
  State<SellerNavigationScreen> createState() => _SellerNavigationScreenState();
}

class _SellerNavigationScreenState extends State<SellerNavigationScreen> {
  final UserRepository userRepository = Get.put(UserRepository());
  int currentTab = 0;
  final screens = [
    HomepageSeller(),
    const NotificationsPageSeller(),
    const HistoryPageSeller(),
    SettingsPageSeller(userType: '')
  ];
  final PageStorageBucket bucket = PageStorageBucket();
  Widget currentScreen = HomepageSeller();

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      body: PageStorage(
        bucket: bucket,
        child: currentScreen,
      ),
      extendBody: true,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: dark
            ? const Color.fromRGBO(28, 28, 28, 1)
            : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: dark
                  ? Colors.black.withOpacity(0.3)
                  : Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BottomAppBar(
            elevation: 0,
            color: Colors.transparent,
            height: 70,
            padding: EdgeInsets.zero,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(
                  icon: Iconsax.home_15,
                  activeIcon: Iconsax.home_15,
                  label: 'Beranda',
                  index: 0,
                  onTap: () {
                    setState(() {
                      currentScreen = HomepageSeller();
                      currentTab = 0;
                    });
                  },
                ),
                _buildNavItem(
                  icon: CupertinoIcons.time,
                  activeIcon: CupertinoIcons.time_solid,
                  label: 'Riwayat',
                  index: 1,
                  onTap: () {
                    setState(() {
                      currentScreen = const HistoryPageSeller();
                      currentTab = 1;
                    });
                  },
                ),
                _buildNavItem(
                  icon: Iconsax.notification,
                  activeIcon: Iconsax.notification5,
                  label: 'Notifikasi',
                  index: 2,
                  onTap: () {
                    setState(() {
                      currentScreen = const NotificationsPageSeller();
                      currentTab = 2;
                    });
                  },
                ),
                _buildNavItem(
                  icon: Iconsax.setting_4,
                  activeIcon: Iconsax.setting_45,
                  label: 'Pengaturan',
                  index: 3,
                  onTap: () {
                    setState(() {
                      currentScreen = SettingsPageSeller(userType: '');
                      currentTab = 3;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    required VoidCallback onTap,
  }) {
    final isActive = currentTab == index;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: EdgeInsets.all(isActive ? 6 : 4),
                decoration: BoxDecoration(
                  color: isActive ? TColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isActive ? activeIcon : icon,
                  color: isActive ? Colors.white : Colors.grey[600],
                  size: 20,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: isActive
                      ? TColors.primary
                      : (dark ? Colors.grey[400] : Colors.grey[600]),
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}