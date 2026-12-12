import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../controllers/order_controller.dart';
import '../models/order_model.dart';
import '../theme/app_theme.dart';
import 'form_order_view.dart';

class DetailOrderView extends StatelessWidget {
  final String orderId;

  DetailOrderView({super.key, required this.orderId});

  final OrderController controller = Get.find<OrderController>();
  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  final List<String> statusSteps = ['Diterima', 'Dicuci', 'Selesai', 'Diambil'];

  @override
  Widget build(BuildContext context) {
    return ResponsiveMobileFrame(
      child: Scaffold(
        backgroundColor: AppTheme.bgLight,
        appBar: AppBar(
          backgroundColor: AppTheme.surfaceLight,
          title: Text(
            'Detail Pesanan',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          iconTheme: const IconThemeData(color: AppTheme.textMain),
          actions: [
            IconButton(
              tooltip: 'Hapus Pesanan',
              icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.roseAccent),
              onPressed: () => _confirmDelete(context),
            ),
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
                  Text('Data pesanan tidak ditemukan.', style: GoogleFonts.plusJakartaSans(color: AppTheme.textMuted)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Kembali ke Beranda'),
                  ),
                ],
              ),
            );
          }

          final currentStepIndex = statusSteps.indexOf(order.status);

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. STEPPER STATUS
                _buildStatusStepper(currentStepIndex),
                const SizedBox(height: 16),

                // 2. RECEIPT CARD
                _buildReceiptCard(order),
                const SizedBox(height: 16),

                // 3. SHARE STRUK WHATSAPP
                _buildWhatsAppShareButton(order),
                const SizedBox(height: 20),

                // 4. ACTION BUTTONS
                _buildActionButtons(context, order),
                const SizedBox(height: 40),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStatusStepper(int currentIndex) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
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
              Text(
                'Status Proses Cucian',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMain,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Realtime',
                  style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppTheme.primary, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: List.generate(statusSteps.length * 2 - 1, (index) {
              if (index.isEven) {
                final stepIdx = index ~/ 2;
                final isCompleted = stepIdx <= currentIndex;
                final isCurrent = stepIdx == currentIndex;

                return Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: isCurrent ? 30 : 24,
                      height: isCurrent ? 30 : 24,
                      decoration: BoxDecoration(
                        color: isCompleted ? AppTheme.primary : AppTheme.cardHighlight,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isCompleted ? AppTheme.primary : AppTheme.borderLight,
                          width: 1.5,
                        ),
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color: AppTheme.primary.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ]
                            : null,
                      ),
                      child: Center(
                        child: Icon(
                          isCompleted ? Icons.check_rounded : Icons.circle,
                          size: isCurrent ? 16 : 8,
                          color: isCompleted ? Colors.white : AppTheme.textSub,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      statusSteps[stepIdx],
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                        color: isCompleted ? AppTheme.primary : AppTheme.textSub,
                      ),
                    ),
                  ],
                );
              } else {
                final stepIdx = index ~/ 2;
                final isPassed = stepIdx < currentIndex;
                return Expanded(
                  child: Container(
                    height: 2.5,
                    color: isPassed ? AppTheme.primary : AppTheme.borderLight,
                  ),
                );
              }
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptCard(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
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
              Text(
                'Nota Digital Laundry',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMain,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '#${order.id ?? "ORDER"}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const Divider(color: AppTheme.borderLight, height: 24),
          _buildRow('Pelanggan', order.customerName, isBold: true),
          const SizedBox(height: 8),
          _buildRow('No. Handphone / WA', order.phone),
          const SizedBox(height: 8),
          _buildRow('Tanggal Masuk', order.createdAt),
          const SizedBox(height: 8),
          _buildRow('Layanan', order.service, color: AppTheme.primary),
          const SizedBox(height: 8),
          _buildRow('Berat / Kuantitas', '${order.weight} kg/unit'),
          if (order.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildRow('Catatan Khusus', order.notes, color: AppTheme.amberAccent),
          ],
          const Divider(color: AppTheme.borderLight, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Pembayaran',
                style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textMain),
              ),
              Text(
                currencyFormat.format(order.totalPrice),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.mintAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppTheme.textMuted)),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color ?? AppTheme.textMain,
          ),
        ),
      ],
    );
  }

  Widget _buildWhatsAppShareButton(OrderModel order) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () {
          Get.snackbar(
            'Struk Disalin!',
            'Ringkasan struk pesanan #${order.id} siap dikirim ke WhatsApp ${order.phone}',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.surfaceLight,
            colorText: AppTheme.mintAccent,
            margin: const EdgeInsets.all(12),
          );
        },
        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: Colors.white),
        label: Text(
          'Kirim Struk ke WhatsApp Pelanggan',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.mintAccent,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, OrderModel order) {
    final currentIdx = statusSteps.indexOf(order.status);
    final hasNextStatus = currentIdx != -1 && currentIdx < statusSteps.length - 1;
    final nextStatus = hasNextStatus ? statusSteps[currentIdx + 1] : null;

    return Column(
      children: [
        if (hasNextStatus && nextStatus != null)
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                controller.updateOrderStatus(order.id ?? '', nextStatus);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'Lanjut ke Status "$nextStatus"',
                style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: () => _showChangeStatusDialog(context, order),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textMain,
                    side: const BorderSide(color: AppTheme.borderLight),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Pilih Status', style: GoogleFonts.plusJakartaSans(fontSize: 12)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Get.to(() => FormOrderView(order: order)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.cardHighlight,
                    foregroundColor: AppTheme.textMain,
                    elevation: 0,
                    side: const BorderSide(color: AppTheme.borderLight),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Edit Data', style: GoogleFonts.plusJakartaSans(fontSize: 12)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showChangeStatusDialog(BuildContext context, OrderModel order) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppTheme.surfaceLight,
        title: Text(
          'Ubah Status Pesanan',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textMain),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: statusSteps.map((status) {
            final isCurrent = order.status == status;
            return ListTile(
              leading: Icon(
                isCurrent ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: isCurrent ? AppTheme.primary : AppTheme.textSub,
              ),
              title: Text(
                status,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                  color: AppTheme.textMain,
                ),
              ),
              onTap: () {
                Get.back();
                controller.updateOrderStatus(order.id ?? '', status);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppTheme.surfaceLight,
        title: Text('Batalkan Pesanan?', style: GoogleFonts.plusJakartaSans(color: AppTheme.textMain, fontWeight: FontWeight.bold)),
        content: Text('Pesanan ini akan dihapus permanen dari sistem.', style: GoogleFonts.plusJakartaSans(color: AppTheme.textMuted)),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Batal', style: GoogleFonts.plusJakartaSans(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              final success = await controller.deleteOrder(orderId);
              if (success) {
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.roseAccent,
              elevation: 0,
            ),
            child: Text('Hapus', style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
