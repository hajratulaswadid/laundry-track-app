import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/order_model.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/laundry_illustrations.dart';
import 'detail_order_view.dart';
import 'main_navigation_view.dart';

class OrderSuccessView extends StatelessWidget {
  final OrderModel order;

  const OrderSuccessView({super.key, required this.order});

  void _goHome() {
    if (Get.isRegistered<MainNavigationController>()) {
      Get.find<MainNavigationController>().changeTab(0);
    }
    Get.offAllNamed(AppRoutes.home);
  }

  void _viewStatus() {
    if (Get.isRegistered<MainNavigationController>()) {
      Get.find<MainNavigationController>().changeTab(1);
    }
    Get.offAllNamed(AppRoutes.home);
    if (order.id != null) {
      Get.to(() => DetailOrderView(orderId: order.id!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveMobileFrame(
      child: Scaffold(
        backgroundColor: AppTheme.surfaceLight,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                const OrderSuccessIllustration(size: 132),
                const SizedBox(height: 28),
                Text(
                  'Pesanan Berhasil!',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textMain,
                  ),
                ),
                const SizedBox(height: 12),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: AppTheme.textMuted,
                      height: 1.55,
                    ),
                    children: [
                      const TextSpan(
                        text: 'Terima kasih telah menggunakan Laundry Track. Pesanan atas nama ',
                      ),
                      TextSpan(
                        text: order.customerName,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),
                      TextSpan(text: ' (${order.service}) sedang diproses.'),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _viewStatus,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      'Lihat Status Pesanan',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: _goHome,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: BorderSide(color: AppTheme.primary.withValues(alpha: 0.45)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      'Kembali ke Beranda',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
