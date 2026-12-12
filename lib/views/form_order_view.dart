import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../controllers/order_controller.dart';
import '../models/order_model.dart';
import '../models/laundry_service_model.dart';
import '../theme/app_theme.dart';

class FormOrderView extends StatefulWidget {
  final OrderModel? order;

  const FormOrderView({super.key, this.order});

  @override
  State<FormOrderView> createState() => _FormOrderViewState();
}

class _FormOrderViewState extends State<FormOrderView> {
  final _formKey = GlobalKey<FormState>();
  final OrderController controller = Get.find<OrderController>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _weightController;
  late TextEditingController _notesController;

  late LaundryService _selectedService;
  late String _status;
  late String _createdAt;
  int _calculatedTotalPrice = 0;

  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    final isEdit = widget.order != null;

    _nameController = TextEditingController(text: isEdit ? widget.order!.customerName : '');
    _phoneController = TextEditingController(text: isEdit ? widget.order!.phone : '');
    _weightController = TextEditingController(text: isEdit ? widget.order!.weight.toString() : '2.0');
    _notesController = TextEditingController(text: isEdit ? widget.order!.notes : '');
    _status = isEdit ? widget.order!.status : 'Diterima';
    _createdAt = isEdit ? widget.order!.createdAt : DateTime.now().toIso8601String().substring(0, 10);

    if (isEdit) {
      _selectedService = controller.availableServices.firstWhere(
        (s) => s.name == widget.order!.service,
        orElse: () => controller.availableServices.first,
      );
    } else {
      _selectedService = controller.availableServices.first;
    }

    _calculateTotal();
  }

  void _calculateTotal() {
    final weight = double.tryParse(_weightController.text) ?? 0.0;
    setState(() {
      _calculatedTotalPrice = (weight * _selectedService.price).round();
    });
  }

  void _changeWeight(double delta) {
    double current = double.tryParse(_weightController.text) ?? 1.0;
    current = (current + delta).clamp(0.5, 99.0);
    setState(() {
      _weightController.text = current.toStringAsFixed(1);
    });
    _calculateTotal();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final double weight = double.parse(_weightController.text);
    final isEdit = widget.order != null;

    final orderData = OrderModel(
      id: isEdit ? widget.order!.id : null,
      customerName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      service: _selectedService.name,
      weight: weight,
      pricePerUnit: _selectedService.price,
      totalPrice: _calculatedTotalPrice,
      status: _status,
      createdAt: _createdAt,
      notes: _notesController.text.trim(),
    );

    bool success;
    if (isEdit) {
      success = await controller.updateOrder(widget.order!.id!, orderData);
    } else {
      success = await controller.createOrder(orderData);
    }

    if (success) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.order != null;

    return ResponsiveMobileFrame(
      child: Scaffold(
        backgroundColor: AppTheme.bgLight,
        appBar: AppBar(
          backgroundColor: AppTheme.surfaceLight,
          title: Text(
            isEdit ? 'Edit Data Pesanan' : 'Form Pesanan Baru',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          iconTheme: const IconThemeData(color: AppTheme.textMain),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.primarySoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 20, color: AppTheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Cucian ditimbang transparan, total biaya dihitung otomatis realtime.',
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Form Container
                Container(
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
                      // Nama Pelanggan
                      Text('Nama Pelanggan *', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        style: GoogleFonts.plusJakartaSans(color: AppTheme.textMain, fontSize: 13),
                        decoration: _buildInputDecoration('Contoh: Ahmad Fauzi', Icons.person_outline_rounded),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Nama wajib diisi ya';
                          if (val.trim().length < 3) return 'Minimal 3 karakter';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // No HP
                      Text('No. WhatsApp / HP *', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: GoogleFonts.plusJakartaSans(color: AppTheme.textMain, fontSize: 13),
                        decoration: _buildInputDecoration('Contoh: 081234567890', Icons.phone_iphone_rounded),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'No. HP wajib diisi';
                          if (!RegExp(r'^[0-9]+$').hasMatch(val.trim())) return 'Harus berupa angka';
                          if (val.trim().length < 9) return 'Minimal 9 digit';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Layanan
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Pilih Layanan *', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                          Text(
                            _selectedService.duration,
                            style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<LaundryService>(
                        initialValue: _selectedService,
                        isExpanded: true,
                        dropdownColor: AppTheme.surfaceLight,
                        style: GoogleFonts.plusJakartaSans(color: AppTheme.textMain, fontSize: 13),
                        decoration: _buildInputDecoration('', Icons.local_laundry_service_outlined),
                        items: controller.availableServices.map((service) {
                          return DropdownMenuItem<LaundryService>(
                            value: service,
                            child: Text(
                              '${service.name} (${currencyFormat.format(service.price)}/${service.unit})',
                              style: GoogleFonts.plusJakartaSans(fontSize: 12),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedService = val);
                            _calculateTotal();
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Weight with Stepper
                      Text('Berat / Kuantitas (${_selectedService.unit}) *', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _buildStepButton(Icons.remove, () => _changeWeight(-0.5)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _weightController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(color: AppTheme.textMain, fontSize: 15, fontWeight: FontWeight.bold),
                              decoration: _buildInputDecoration('', Icons.scale_rounded, suffix: _selectedService.unit),
                              onChanged: (_) => _calculateTotal(),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) return 'Wajib diisi';
                                final p = double.tryParse(val.trim());
                                if (p == null || p <= 0) return '> 0';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildStepButton(Icons.add, () => _changeWeight(0.5)),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Catatan
                      Text('Catatan Tambahan (Opsional)', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        style: GoogleFonts.plusJakartaSans(color: AppTheme.textMain, fontSize: 13),
                        decoration: _buildInputDecoration('Contoh: Pisah pakaian luntur, deterjen lavender', Icons.note_alt_outlined),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Live Total Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Estimasi Biaya:', style: GoogleFonts.plusJakartaSans(color: AppTheme.textMuted, fontSize: 11)),
                          Text('Tarif Transparan', style: GoogleFonts.plusJakartaSans(color: AppTheme.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Text(
                        currencyFormat.format(_calculatedTotalPrice),
                        style: GoogleFonts.plusJakartaSans(
                          color: AppTheme.mintAccent,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Submit Button
                Obx(() => SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: controller.isLoading.value
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(
                            isEdit ? 'Simpan Perubahan' : 'Simpan Pesanan',
                            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                  ),
                )),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepButton(IconData icon, VoidCallback onTap) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppTheme.cardHighlight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: IconButton(
        icon: Icon(icon, color: AppTheme.primary, size: 18),
        onPressed: onTap,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, IconData icon, {String? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(color: AppTheme.textSub, fontSize: 12),
      prefixIcon: Icon(icon, color: AppTheme.primary, size: 18),
      suffixText: suffix,
      suffixStyle: GoogleFonts.plusJakartaSans(color: AppTheme.primary, fontWeight: FontWeight.bold),
      filled: true,
      fillColor: AppTheme.bgLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.roseAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.roseAccent, width: 1.5),
      ),
    );
  }
}
