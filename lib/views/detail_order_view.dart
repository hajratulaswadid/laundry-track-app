import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../controllers/auth_controller.dart';
import '../controllers/order_controller.dart';
import '../models/order_model.dart';
import '../theme/app_theme.dart';
import 'form_order_view.dart';

class DetailOrderView extends StatelessWidget {
  final String orderId;

  DetailOrderView({super.key, required this.orderId});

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

  @override
  Widget build(BuildContext context) {
    return ResponsiveMobileFrame(
      child: Scaffold(
        backgroundColor: AppTheme.surfaceLight,
        appBar: AppBar(
          backgroundColor: AppTheme.surfaceLight,
          leading: IconButton(
            icon: const Icon(Icons.chevron_left_rounded, size: 28),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text('Detail Pesanan'),
          actions: [
            Obx(() {
              final order = controller.orders.firstWhereOrNull((o) => o.id == orderId);
              if (order == null || !auth.isAdmin) return const SizedBox.shrink();
              return Row(
                children: [
                  IconButton(
                    tooltip: 'Edit Pesanan',
                    icon: const Icon(Icons.edit_outlined, size: 20, color: AppTheme.primary),
                    onPressed: () => Get.to(() => FormOrderView(order: order)),
                  ),
                  IconButton(
                    tooltip: 'Hapus Pesanan',
                    icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppTheme.roseAccent),
                    onPressed: () => _confirmDelete(context),
                  ),
                ],
              );
            }),
          ],
        ),
        body: Obx(() {
          final order = controller.orders.firstWhereOrNull((o) => o.id == orderId);
          if (order == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.receipt_long_outlined, size: 48, color: AppTheme.textSub),
                  const SizedBox(height: 12),
                  Text(
                    'Data pesanan tidak ditemukan.',
                    style: GoogleFonts.plusJakartaSans(color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Kembali'),
                  ),
                ],
              ),
            );
          }

          final isDone = order.isCompleted;
          final currentStep = controller.stepIndexForStatus(order.status);
          final accentColor = isDone ? AppTheme.mintAccent : AppTheme.primary;
          final softBg = isDone ? AppTheme.mintSoft : AppTheme.primarySoft;
          final weightLabel = order.weight % 1 == 0
              ? order.weight.toInt().toString()
              : order.weight.toString();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order Header (matching Screen 4 & 8)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.customerName,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textMain,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${order.service} | $weightLabel kg',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: softBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        order.displayStatusLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),

                // 5-Step Horizontal Progress Stepper (Screen 4 blue / Screen 8 green)
                _buildFiveStepTracker(currentStep, accentColor, isDone),
                const SizedBox(height: 24),

                // Estimasi Selesai Row
                if (!isDone) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.bgLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.access_time_rounded,
                                size: 18, color: AppTheme.textMuted),
                            const SizedBox(width: 8),
                            Text(
                              'Estimasi selesai',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          order.estimatedTime,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textMain,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Ringkasan Pesanan (matching Screen 4 & 8)
                Text(
                  'Ringkasan Pesanan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textMain,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.bgLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Column(
                    children: [
                      _buildSummaryRow('Pelanggan', order.customerName),
                      const SizedBox(height: 10),
                      _buildSummaryRow('No. HP / WA', order.phone),
                      const SizedBox(height: 10),
                      _buildSummaryRow('Layanan', order.service),
                      const SizedBox(height: 10),
                      _buildSummaryRow('Berat', '$weightLabel kg'),
                      const SizedBox(height: 10),
                      _buildSummaryRow('Pembayaran', order.paymentMethod),
                      if (order.notes.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _buildSummaryRow('Catatan', order.notes),
                      ],
                      const Divider(color: AppTheme.borderLight, height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Harga',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textMain,
                            ),
                          ),
                          Text(
                            currencyFormat.format(order.totalPrice),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textMain,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Action Buttons (Admin dapat update status; Pelanggan read-only tracking + Pesan Lagi)
                if (auth.isAdmin &&
                    !isDone &&
                    currentStep < OrderController.trackingSteps.length - 1) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        final nextStatus = OrderController.trackingSteps[currentStep + 1];
                        controller.updateOrderStatus(order.id!, nextStatus);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: Text(
                        'Update Status ke "${OrderController.trackingSteps[currentStep + 1]}"',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                // Pesan Lagi Button (matching Screen 8)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      final matchedService = controller.availableServices.firstWhereOrNull(
                        (s) => s.name.toLowerCase() == order.service.toLowerCase(),
                      );
                      Get.to(() => FormOrderView(initialService: matchedService));
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: BorderSide(color: AppTheme.primary.withValues(alpha: 0.45)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      'Pesan Lagi',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Copy WhatsApp Receipt Button (with real Clipboard copy)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => _copyReceipt(order),
                    icon: const Icon(Icons.copy_rounded, size: 17, color: AppTheme.mintAccent),
                    label: Text(
                      'Salin Struk untuk WhatsApp',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.mintAccent,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppTheme.mintSoft,
                      side: BorderSide(color: AppTheme.mintAccent.withValues(alpha: 0.35)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildFiveStepTracker(int currentStep, Color activeColor, bool isAllDone) {
    const steps = OrderController.trackingSteps;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          final stepBefore = i ~/ 2;
          final isLineActive = stepBefore < currentStep || isAllDone;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 13),
              height: 2.5,
              color: isLineActive ? activeColor : AppTheme.borderLight,
            ),
          );
        }

        final idx = i ~/ 2;
        final isReached = idx <= currentStep || isAllDone;
        final isCurrent = idx == currentStep && !isAllDone;

        return Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isReached ? activeColor : AppTheme.cardHighlight,
                shape: BoxShape.circle,
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: activeColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                isReached ? Icons.check_rounded : Icons.circle,
                size: isReached ? 16 : 7,
                color: isReached ? Colors.white : AppTheme.textSub,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: 58,
              child: Text(
                steps[idx],
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: isReached ? FontWeight.w700 : FontWeight.w500,
                  color: isReached ? AppTheme.textMain : AppTheme.textSub,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppTheme.textMuted),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMain,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _copyReceipt(OrderModel order) async {
    final notesLine = order.notes.isNotEmpty ? 'Catatan: ${order.notes}\n' : '';
    final receiptText = '*Nota Digital Laundry Track*\n'
        'Pelanggan: ${order.customerName}\n'
        'No. HP/WA: ${order.phone}\n'
        'Tanggal: ${order.createdAt}\n'
        'Layanan: ${order.service}\n'
        'Berat / Kuantitas: ${order.weight} kg\n'
        'Pembayaran: ${order.paymentMethod}\n'
        '$notesLine'
        'Status: ${order.displayStatusLabel}\n'
        'Total Harga: ${currencyFormat.format(order.totalPrice)}';

    await Clipboard.setData(ClipboardData(text: receiptText));
    Get.snackbar(
      'Struk Disalin!',
      'Ringkasan struk pesanan ${order.customerName} sudah disalin ke clipboard.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.mintAccent,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
    );
  }

  void _confirmDelete(BuildContext context) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppTheme.surfaceLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Hapus Pesanan?',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppTheme.textMain,
          ),
        ),
        content: Text(
          'Pesanan ini akan dihapus secara permanen dari riwayat.',
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppTheme.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Batal', style: GoogleFonts.plusJakartaSans(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final ok = await controller.deleteOrder(orderId);
              if (ok && context.mounted) {
                Navigator.of(context).pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.roseAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Hapus', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
