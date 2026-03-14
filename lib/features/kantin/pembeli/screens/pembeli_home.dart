import 'package:canteen/features/kantin/pembeli/screens/history/history_page_buyer.dart';
import 'package:canteen/features/kantin/pembeli/screens/home/homepage_buyer.dart';
import 'package:canteen/features/kantin/pembeli/screens/notifications/notifications_page_buyer.dart';
import 'package:canteen/features/kantin/pembeli/screens/settings/settings_page_buyer.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class BuyerNavigationScreen extends StatefulWidget {
  const BuyerNavigationScreen({super.key});

  @override
  State<BuyerNavigationScreen> createState() => _BuyerNavigationScreenState();
}

class _BuyerNavigationScreenState extends State<BuyerNavigationScreen> {
  int currentTab = 0;
  Widget currentScreen = const HomepageBuyer();
  final PageStorageBucket bucket = PageStorageBucket();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageStorage(
        bucket: bucket,
        child: currentScreen,
      ),
      extendBody: true,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color.fromRGBO(28, 28, 28, 1)
              : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).brightness == Brightness.dark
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
                  onTap: () => setState(() {
                    currentScreen = const HomepageBuyer();
                    currentTab = 0;
                  }),
                ),
                _buildNavItem(
                  icon: CupertinoIcons.time,
                  activeIcon: CupertinoIcons.time_solid,
                  label: 'Riwayat',
                  index: 1,
                  onTap: () => setState(() {
                    currentScreen = const HistoryPageBuyer();
                    currentTab = 1;
                  }),
                ),
                _buildNavItem(
                  icon: Iconsax.notification,
                  activeIcon: Iconsax.notification5,
                  label: 'Notifikasi',
                  index: 2,
                  onTap: () => setState(() {
                    currentScreen = const NotificationsPageBuyer();
                    currentTab = 2;
                  }),
                ),
                _buildNavItem(
                  icon: Iconsax.setting_4,
                  activeIcon: Iconsax.setting_45,
                  label: 'Pengaturan',
                  index: 3,
                  onTap: () => setState(() {
                    currentScreen = const SettingsPageBuyer(userType: 'Pembeli');
                    currentTab = 3;
                  }),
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