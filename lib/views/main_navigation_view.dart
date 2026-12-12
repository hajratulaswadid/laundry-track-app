import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';
import 'home_view.dart';
import 'service_catalog_view.dart';
import 'order_list_view.dart';
import 'info_view.dart';
import 'form_order_view.dart';

class MainNavigationController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }
}

class MainNavigationView extends StatelessWidget {
  MainNavigationView({super.key});

  final MainNavigationController navController = Get.put(MainNavigationController());

  final List<Widget> pages = [
    HomeView(),
    const ServiceCatalogView(),
    OrderListView(),
    const InfoView(),
  ];

  @override
  Widget build(BuildContext context) {
    return ResponsiveMobileFrame(
      child: Scaffold(
        backgroundColor: AppTheme.bgLight,
        body: Obx(() => IndexedStack(
          index: navController.currentIndex.value,
          children: pages,
        )),
        bottomNavigationBar: _buildFloatingNavBar(),
        floatingActionButton: _buildFab(),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  // WIDGET: FLOATING NAV BAR (LIGHT MODE)
  Widget _buildFloatingNavBar() {
    return Container(
      margin: const EdgeInsets.only(left: 18, right: 18, bottom: 18),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Obx(() {
        final current = navController.currentIndex.value;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.home_rounded, 'Beranda', current == 0),
            _buildNavItem(1, Icons.local_offer_rounded, 'Layanan', current == 1),
            _buildNavItem(2, Icons.receipt_long_rounded, 'Pesanan', current == 2),
            _buildNavItem(3, Icons.store_rounded, 'Outlet', current == 3),
          ],
        );
      }),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, bool isSelected) {
    return InkWell(
      onTap: () => navController.changeTab(index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? AppTheme.primary : AppTheme.textMuted,
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // WIDGET: FAB
  Widget _buildFab() {
    return Container(
      margin: const EdgeInsets.only(bottom: 72),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () => Get.to(() => FormOrderView()),
        backgroundColor: Colors.transparent,
        elevation: 0,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}
