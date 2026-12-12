import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../controllers/order_controller.dart';
import '../theme/app_theme.dart';
import 'detail_order_view.dart';

class OrderListView extends StatelessWidget {
  OrderListView({super.key});

  final OrderController controller = Get.find<OrderController>();
  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'diterima':
        return AppTheme.cyanAccent;
      case 'dicuci':
        return AppTheme.amberAccent;
      case 'selesai':
        return AppTheme.mintAccent;
      case 'diambil':
        return AppTheme.textMuted;
      default:
        return AppTheme.primary;
    }
  }

  Color _getStatusBg(String status) {
    switch (status.toLowerCase()) {
      case 'diterima':
        return AppTheme.cyanSoft;
      case 'dicuci':
        return AppTheme.amberSoft;
      case 'selesai':
        return AppTheme.mintSoft;
      case 'diambil':
        return AppTheme.cardHighlight;
      default:
        return AppTheme.primarySoft;
    }
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'diterima':
        return 'Diterima';
      case 'dicuci':
        return 'Sedang Dicuci';
      case 'selesai':
        return 'Siap Diambil';
      case 'diambil':
        return 'Sudah Diambil';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveMobileFrame(
      child: Scaffold(
        backgroundColor: AppTheme.bgLight,
        appBar: AppBar(
          backgroundColor: AppTheme.surfaceLight,
          title: Text(
            'Daftar & Status Pesanan',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: AppTheme.primary),
              onPressed: () => controller.fetchOrders(),
            ),
          ],
        ),
        body: RefreshIndicator(
          color: AppTheme.primary,
          backgroundColor: AppTheme.surfaceLight,
          onRefresh: () => controller.fetchOrders(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (val) => controller.setSearch(val),
                    style: GoogleFonts.plusJakartaSans(color: AppTheme.textMain, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Cari nama pelanggan, no. HP, layanan...',
                      hintStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppTheme.textSub),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary, size: 20),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Filter Chips
                _buildStatusFilter(),
                const SizedBox(height: 16),

                // Header Count
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daftar Pesanan',
                      style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textMain),
                    ),
                    Obx(() => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primarySoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${controller.filteredOrders.length} Pesanan',
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.bold),
                      ),
                    )),
                  ],
                ),
                const SizedBox(height: 10),

                // Orders List
                Obx(() {
                  if (controller.isLoading.value && controller.orders.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40.0),
                        child: CircularProgressIndicator(color: AppTheme.primary),
                      ),
                    );
                  }

                  final list = controller.filteredOrders;
                  if (list.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderLight),
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(Icons.search_off_rounded, size: 40, color: AppTheme.textSub),
                            const SizedBox(height: 10),
                            Text(
                              'Tidak ada pesanan yang sesuai filter.',
                              style: GoogleFonts.plusJakartaSans(color: AppTheme.textMuted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final order = list[index];
                      final statusColor = _getStatusColor(order.status);
                      final statusBg = _getStatusBg(order.status);
                      final statusLabel = _getStatusLabel(order.status);

                      return InkWell(
                        onTap: () => Get.to(() => DetailOrderView(orderId: order.id ?? '')),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.borderLight),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      order.customerName,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textMain,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: statusBg,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                                    ),
                                    child: Text(
                                      statusLabel,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Text(
                                    order.service,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                  Text(' • ', style: TextStyle(color: AppTheme.textMuted)),
                                  Text(
                                    '${order.weight} kg/unit',
                                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppTheme.textMuted),
                                  ),
                                ],
                              ),
                              const Divider(color: AppTheme.borderLight, height: 18),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.phone_iphone_rounded, size: 12, color: AppTheme.textSub),
                                      const SizedBox(width: 4),
                                      Text(order.phone, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppTheme.textSub)),
                                    ],
                                  ),
                                  Text(
                                    currencyFormat.format(order.totalPrice),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.mintAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusFilter() {
    final filters = ['Semua', 'Diterima', 'Dicuci', 'Selesai', 'Diambil'];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          return Obx(() {
            final isSelected = controller.selectedStatusFilter.value == filter;
            return ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (_) => controller.setFilter(filter),
              selectedColor: AppTheme.primary,
              backgroundColor: AppTheme.surfaceLight,
              labelStyle: GoogleFonts.plusJakartaSans(
                color: isSelected ? Colors.white : AppTheme.textMuted,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isSelected ? AppTheme.primary : AppTheme.borderLight,
                ),
              ),
            );
          });
        },
      ),
    );
  }
}
