import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../controllers/auth_controller.dart';
import '../controllers/order_controller.dart';
import '../theme/app_theme.dart';
import 'detail_order_view.dart';
import 'form_order_view.dart';

class OrderListView extends StatelessWidget {
  OrderListView({super.key});

  final OrderController controller = Get.isRegistered<OrderController>()
      ? Get.find<OrderController>()
      : Get.put(OrderController());

  final AuthController auth = Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController());

  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static const List<String> _filters = ['Semua', 'Selesai', 'Diproses'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceLight,
        centerTitle: false,
        title: Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Obx(() => Text(
                auth.isAdmin ? 'Kelola Pesanan' : 'Riwayat Pesanan',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textMain,
                ),
              )),
        ),
        actions: [
          IconButton(
            tooltip: 'Tambah Pesanan',
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppTheme.primary),
            onPressed: () => Get.to(() => const FormOrderView()),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Pill Filter Tabs matching Screen 5 (Semua | Selesai | Diproses)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
            child: Obx(() {
              final active = controller.selectedStatusFilter.value;
              return Row(
                children: _filters.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final label = entry.value;
                  final isSelected = active == label;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: idx < _filters.length - 1 ? 10 : 0),
                      child: GestureDetector(
                        onTap: () => controller.setFilter(label),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.primary : AppTheme.cardHighlight,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Center(
                            child: Text(
                              label,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: isSelected ? Colors.white : AppTheme.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),
          ),

          // Compact Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: TextField(
              onChanged: controller.setSearch,
              style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppTheme.textMain),
              decoration: InputDecoration(
                hintText: 'Cari nama pelanggan atau layanan...',
                hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: AppTheme.textSub),
                prefixIcon: const Icon(Icons.search_rounded, size: 19, color: AppTheme.textSub),
                filled: true,
                fillColor: AppTheme.bgLight,
                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.borderLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.primary),
                ),
              ),
            ),
          ),

          // Orders List matching Screen 5
          Expanded(
            child: RefreshIndicator(
              color: AppTheme.primary,
              onRefresh: () => controller.fetchOrders(),
              child: Obx(() {
                if (controller.isLoading.value && controller.orders.isEmpty) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
                }

                final list = controller.filteredOrders;
                if (list.isEmpty) {
                  return ListView(
                    children: [
                      const SizedBox(height: 80),
                      const Icon(Icons.receipt_long_outlined, size: 52, color: AppTheme.textSub),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          'Belum ada pesanan di kategori ini.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const Divider(color: AppTheme.borderLight, height: 1),
                  itemBuilder: (context, index) {
                    final order = list[index];
                    final isDone = order.isCompleted;
                    final badgeBg = isDone ? AppTheme.mintSoft : AppTheme.primarySoft;
                    final badgeFg = isDone ? AppTheme.mintAccent : AppTheme.primary;
                    final weightLabel = order.weight % 1 == 0
                        ? order.weight.toInt().toString()
                        : order.weight.toString();

                    return InkWell(
                      onTap: () {
                        if (order.id != null) {
                          Get.to(() => DetailOrderView(orderId: order.id!));
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppTheme.primarySoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isDone
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.local_laundry_service_rounded,
                                size: 22,
                                color: isDone ? AppTheme.mintAccent : AppTheme.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.customerName,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.textMain,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${order.service} | $weightLabel kg',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: AppTheme.textMuted,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    order.createdAt,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: AppTheme.textSub,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: badgeBg,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    order.displayStatusLabel,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: badgeFg,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      currencyFormat.format(order.totalPrice),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.textMain,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: AppTheme.textSub,
                                    ),
                                  ],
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
            ),
          ),
        ],
      ),
    );
  }
}
