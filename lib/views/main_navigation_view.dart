import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'home_view.dart';
import 'order_list_view.dart';
import 'notification_view.dart';
import 'profile_view.dart';

class MainNavigationController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }
}

class MainNavigationView extends StatelessWidget {
  MainNavigationView({super.key});

  final MainNavigationController navController = Get.isRegistered<MainNavigationController>()
      ? Get.find<MainNavigationController>()
      : Get.put(MainNavigationController());

  final List<Widget> pages = [
    HomeView(),
    OrderListView(),
    NotificationView(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return ResponsiveMobileFrame(
      child: Scaffold(
        backgroundColor: AppTheme.surfaceLight,
        body: Obx(() => IndexedStack(
              index: navController.currentIndex.value,
              children: pages,
            )),
        bottomNavigationBar: _buildBottomNavBar(),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        border: const Border(top: BorderSide(color: AppTheme.borderLight)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Obx(() {
            final current = navController.currentIndex.value;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_rounded, Icons.home_outlined, 'Beranda', current == 0),
                _buildNavItem(
                    1, Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'Pesanan', current == 1),
                _buildNavItem(2, Icons.notifications_rounded, Icons.notifications_none_rounded,
                    'Notifikasi', current == 2),
                _buildNavItem(3, Icons.person_rounded, Icons.person_outline_rounded, 'Profil', current == 3),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData activeIcon,
    IconData inactiveIcon,
    String label,
    bool isSelected,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () => navController.changeTab(index),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? activeIcon : inactiveIcon,
                size: 24,
                color: isSelected ? AppTheme.primary : AppTheme.textSub,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? AppTheme.primary : AppTheme.textSub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
