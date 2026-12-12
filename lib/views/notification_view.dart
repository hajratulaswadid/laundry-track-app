import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/order_controller.dart';
import '../models/order_model.dart';
import '../theme/app_theme.dart';
import 'detail_order_view.dart';

class NotificationView extends StatelessWidget {
  NotificationView({super.key});

  final OrderController controller = Get.isRegistered<OrderController>()
      ? Get.find<OrderController>()
      : Get.put(OrderController());

  String _notificationTitle(OrderModel order) {
    switch (order.status.toLowerCase()) {
      case 'selesai':
        return 'Pesanan ${order.customerName} telah selesai';
      case 'disetrika':
        return 'Pesanan ${order.customerName} sedang disetrika';
      case 'dikeringkan':
        return 'Pesanan ${order.customerName} sedang dikeringkan';
      case 'dicuci':
        return 'Pesanan ${order.customerName} sedang dicuci';
      default:
        return 'Pesanan ${order.customerName} telah diterima';
    }
  }

  String _notificationSubtitle(OrderModel order) {
    switch (order.status.toLowerCase()) {
      case 'selesai':
        return 'Pakaian sudah rapi, wangi, dan siap diambil.';
      case 'disetrika':
        return 'Proses setrika sedang berlangsung.';
      case 'dikeringkan':
        return 'Pakaian sedang dalam proses pengeringan.';
      case 'dicuci':
        return 'Proses pencucian sedang berlangsung.';
      default:
        return 'Pesanan ${order.service} telah masuk antrean outlet.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceLight,
        centerTitle: false,
        title: Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            'Notifikasi',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.textMain,
            ),
          ),
        ),
      ),
      body: Obx(() {
        final orders = controller.visibleOrders;

        final List<Widget> items = [];

        if (orders.isNotEmpty) {
          items.add(_buildOrderNotificationTile(orders.first));
          if (orders.length > 1) {
            items.add(_buildOrderNotificationTile(orders[1]));
          }
        }

        // Promo Spesial item matching mockup
        items.add(_buildPromoTile());

        if (orders.length > 2) {
          for (var i = 2; i < orders.length; i++) {
            items.add(_buildOrderNotificationTile(orders[i]));
          }
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(color: AppTheme.borderLight, height: 1),
          itemBuilder: (context, index) => items[index],
        );
      }),
    );
  }

  Widget _buildOrderNotificationTile(OrderModel order) {
    final isDone = order.isCompleted;
    final iconBg = isDone ? AppTheme.mintAccent : AppTheme.primary;
    final icon = isDone ? Icons.check_rounded : Icons.local_laundry_service_rounded;

    return InkWell(
      onTap: () {
        if (order.id != null) {
          Get.to(() => DetailOrderView(orderId: order.id!));
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 19),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _notificationTitle(order),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMain,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _notificationSubtitle(order),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${order.createdAt} • ${order.estimatedTime}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppTheme.textSub,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoTile() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFFFF6B7A),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.percent_rounded, color: Colors.white, size: 19),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Promo Spesial!',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMain,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Diskon 20% untuk layanan cuci + setrika dan antar jemput gratis radius 5 km.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Berlaku bulan ini',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppTheme.textSub,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
