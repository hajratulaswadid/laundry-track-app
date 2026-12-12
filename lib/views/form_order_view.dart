import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../controllers/auth_controller.dart';
import '../controllers/order_controller.dart';
import '../models/laundry_service_model.dart';
import '../models/order_model.dart';
import '../theme/app_theme.dart';
import '../widgets/laundry_illustrations.dart';
import 'payment_method_view.dart';

class FormOrderView extends StatefulWidget {
  final OrderModel? order;
  final LaundryService? initialService;

  const FormOrderView({super.key, this.order, this.initialService});

  @override
  State<FormOrderView> createState() => _FormOrderViewState();
}

class _FormOrderViewState extends State<FormOrderView> {
  final _formKey = GlobalKey<FormState>();
  final OrderController controller = Get.isRegistered<OrderController>()
      ? Get.find<OrderController>()
      : Get.put(OrderController());

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _weightController;
  late TextEditingController _notesController;

  late LaundryService _selectedService;
  late String _status;
  late String _createdAt;
  late String _paymentMethod;
  int _calculatedTotalPrice = 0;

  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  bool get _isEdit => widget.order != null;

  @override
  void initState() {
    super.initState();
    final authUser = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>().currentUser.value
        : null;

    _nameController = TextEditingController(
      text: _isEdit ? widget.order!.customerName : (authUser?.name ?? ''),
    );
    _phoneController = TextEditingController(
      text: _isEdit
          ? widget.order!.phone
          : (authUser != null && authUser.phone.isNotEmpty ? authUser.phone : '081234567890'),
    );
    _weightController = TextEditingController(
      text: _isEdit ? _formatWeight(widget.order!.weight) : '2',
    );
    _notesController = TextEditingController(text: _isEdit ? widget.order!.notes : '');
    _status = _isEdit ? widget.order!.status : 'Diambil';
    _createdAt =
        _isEdit ? widget.order!.createdAt : DateTime.now().toIso8601String().substring(0, 10);
    _paymentMethod = _isEdit ? widget.order!.paymentMethod : 'Transfer Bank';

    if (_isEdit) {
      _selectedService = controller.availableServices.firstWhere(
        (s) => s.name == widget.order!.service,
        orElse: () => controller.availableServices.first,
      );
    } else if (widget.initialService != null &&
        controller.availableServices.contains(widget.initialService)) {
      _selectedService = widget.initialService!;
    } else {
      _selectedService = controller.availableServices.first;
    }

    _recalculateTotal();
    _weightController.addListener(_recalculateTotal);
  }

  String _formatWeight(double w) {
    return w % 1 == 0 ? w.toInt().toString() : w.toStringAsFixed(1);
  }

  void _recalculateTotal() {
    final weight = double.tryParse(_weightController.text) ?? 0.0;
    setState(() {
      _calculatedTotalPrice = (weight * _selectedService.price).round();
    });
  }

  void _adjustWeight(double delta) {
    final current = double.tryParse(_weightController.text) ?? 1.0;
    final next = (current + delta).clamp(0.5, 100.0);
    _weightController.text = _formatWeight(next);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final weight = double.tryParse(_weightController.text) ?? 1.0;
    final now = DateTime.now().add(const Duration(hours: 6));
    final estTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final authUser = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>().currentUser.value
        : null;

    final orderData = OrderModel(
      id: _isEdit ? widget.order!.id : null,
      customerName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      service: _selectedService.name,
      weight: weight,
      pricePerUnit: _selectedService.price,
      totalPrice: _calculatedTotalPrice,
      status: _status,
      createdAt: _createdAt,
      notes: _notesController.text.trim(),
      paymentMethod: _paymentMethod,
      estimatedTime: _isEdit ? widget.order!.estimatedTime : estTime,
      ownerId: _isEdit ? widget.order!.ownerId : (authUser?.id ?? ''),
    );

    if (_isEdit) {
      final success = await controller.updateOrder(widget.order!.id!, orderData);
      if (success && mounted) {
        Navigator.of(context).pop();
      }
    } else {
      // Lanjut ke halaman Metode Pembayaran (Screen 9)
      Get.to(() => PaymentMethodView(draftOrder: orderData));
    }
  }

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
          title: Text(_isEdit ? 'Edit Pesanan' : 'Pesan Laundry'),
        ),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Section: Pilih Layanan (matching Screen 3)
                      Text(
                        'Pilih Layanan',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textMain,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(() {
                        final services = controller.availableServices;
                        return Column(
                          children: services.map((service) {
                            final isSelected = _selectedService.id == service.id;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedService = service;
                                    _recalculateTotal();
                                  });
                                },
                                borderRadius: BorderRadius.circular(16),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppTheme.primarySoft
                                        : AppTheme.surfaceLight,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSelected ? AppTheme.primary : AppTheme.borderLight,
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? Colors.white
                                              : AppTheme.cardHighlight,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: LaundryIllustration(
                                          iconName: service.iconName,
                                          size: 32,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              service.name,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppTheme.textMain,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              service.description,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 11.5,
                                                color: AppTheme.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            '${currencyFormat.format(service.price)}/${service.unit}',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: isSelected
                                                  ? AppTheme.primary
                                                  : AppTheme.textMain,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Container(
                                            width: 18,
                                            height: 18,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: isSelected
                                                    ? AppTheme.primary
                                                    : AppTheme.borderLight,
                                                width: isSelected ? 5 : 1.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      }),
                      const SizedBox(height: 16),

                      // Section: Detail Pesanan (matching Screen 3)
                      Text(
                        'Detail Pesanan',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textMain,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Weight Stepper Row
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppTheme.bgLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.scale_outlined, size: 19, color: AppTheme.textMuted),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Berat Pakaian',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textMain,
                                ),
                              ),
                            ),
                            _buildStepCircle(Icons.remove_rounded, () => _adjustWeight(-1)),
                            SizedBox(
                              width: 48,
                              child: TextFormField(
                                controller: _weightController,
                                textAlign: TextAlign.center,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textMain,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                validator: (v) {
                                  final parsed = double.tryParse(v ?? '');
                                  if (parsed == null || parsed <= 0) return '!';
                                  return null;
                                },
                              ),
                            ),
                            _buildStepCircle(Icons.add_rounded, () => _adjustWeight(1)),
                            const SizedBox(width: 8),
                            Text(
                              _selectedService.unit,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Customer Name & Phone (compact & editable)
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _nameController,
                              style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppTheme.textMain),
                              decoration: _fieldDecoration('Nama Pelanggan', Icons.person_outline_rounded),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppTheme.textMain),
                              decoration: _fieldDecoration('No. HP / WA', Icons.phone_outlined),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Catatan (opsional) matching Screen 3
                      Text(
                        'Catatan (opsional)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textMain,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 3,
                        style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppTheme.textMain),
                        decoration: InputDecoration(
                          hintText: 'Misal: pakaian bayi, jangan pakai pewangi',
                          hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: AppTheme.textSub),
                          filled: true,
                          fillColor: AppTheme.bgLight,
                          contentPadding: const EdgeInsets.all(14),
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
                    ],
                  ),
                ),
              ),

              // Bottom Total + Lanjutkan Pill Button
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                decoration: const BoxDecoration(
                  color: AppTheme.surfaceLight,
                  border: Border(top: BorderSide(color: AppTheme.borderLight)),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Estimasi Total',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: AppTheme.textMuted,
                            ),
                          ),
                          Text(
                            currencyFormat.format(_calculatedTotalPrice),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: Text(
                            _isEdit ? 'Simpan Perubahan' : 'Lanjutkan',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepCircle(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Icon(icon, size: 16, color: AppTheme.textMain),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppTheme.textSub),
      prefixIcon: Icon(icon, size: 17, color: AppTheme.textMuted),
      filled: true,
      fillColor: AppTheme.bgLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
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
    );
  }
}
