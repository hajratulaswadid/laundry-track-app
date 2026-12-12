import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/order_controller.dart';
import '../models/laundry_service_model.dart';
import '../theme/app_theme.dart';

class FormServiceView extends StatefulWidget {
  final LaundryService? service;

  const FormServiceView({super.key, this.service});

  @override
  State<FormServiceView> createState() => _FormServiceViewState();
}

class _FormServiceViewState extends State<FormServiceView> {
  final _formKey = GlobalKey<FormState>();
  final OrderController controller = Get.isRegistered<OrderController>()
      ? Get.find<OrderController>()
      : Get.put(OrderController());

  static const List<String> _unitOptions = ['kg', 'pasang', 'potong', 'pcs', 'meter'];

  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _durationController;
  late TextEditingController _descriptionController;

  late String _selectedUnit;
  late String _selectedIcon;
  late bool _isPopular;

  bool get _isEdit => widget.service != null;

  @override
  void initState() {
    super.initState();
    final s = widget.service;
    _nameController = TextEditingController(text: s?.name ?? '');
    _priceController = TextEditingController(text: s != null ? s.price.toString() : '');
    _durationController = TextEditingController(text: s?.duration ?? '');
    _descriptionController = TextEditingController(text: s?.description ?? '');

    _selectedUnit = (s != null && _unitOptions.contains(s.unit)) ? s.unit : _unitOptions.first;
    _selectedIcon = (s != null && LaundryService.availableIcons.containsKey(s.iconName))
        ? s.iconName
        : 'local_laundry_service';
    _isPopular = s?.isPopular ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final parsedPrice = int.tryParse(_priceController.text.trim()) ?? 0;
    final serviceData = LaundryService(
      id: _isEdit ? widget.service!.id : 'srv_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      price: parsedPrice,
      unit: _selectedUnit,
      duration: _durationController.text.trim(),
      description: _descriptionController.text.trim(),
      iconName: _selectedIcon,
      isPopular: _isPopular,
    );

    if (_isEdit) {
      controller.updateService(widget.service!.id, serviceData);
    } else {
      controller.createService(serviceData);
    }

    Navigator.of(context).pop();
  }

  InputDecoration _buildInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(color: AppTheme.textSub, fontSize: 13),
      prefixIcon: Icon(icon, size: 18, color: AppTheme.textMuted),
      filled: true,
      fillColor: AppTheme.bgLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveMobileFrame(
      child: Scaffold(
        backgroundColor: AppTheme.bgLight,
        appBar: AppBar(
          backgroundColor: AppTheme.surfaceLight,
          title: Text(
            _isEdit ? 'Edit Layanan' : 'Tambah Layanan Baru',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          iconTheme: const IconThemeData(color: AppTheme.textMain),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18.0),
          child: Form(
            key: _formKey,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nama Layanan *',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    style: GoogleFonts.plusJakartaSans(color: AppTheme.textMain, fontSize: 13),
                    decoration: _buildInputDecoration('Contoh: Cuci Karpet', Icons.local_laundry_service_outlined),
                    validator: (val) => (val == null || val.trim().isEmpty) ? 'Nama layanan wajib diisi' : null,
                  ),
                  const SizedBox(height: 14),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Harga (Rp) *',
                              style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _priceController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              style: GoogleFonts.plusJakartaSans(color: AppTheme.textMain, fontSize: 13),
                              decoration: _buildInputDecoration('Contoh: 15000', Icons.payments_outlined),
                              validator: (val) {
                                final parsed = int.tryParse(val?.trim() ?? '');
                                if (parsed == null || parsed <= 0) return 'Masukkan harga valid';
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Satuan *',
                              style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedUnit,
                              isExpanded: true,
                              dropdownColor: AppTheme.surfaceLight,
                              style: GoogleFonts.plusJakartaSans(color: AppTheme.textMain, fontSize: 13),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppTheme.bgLight,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppTheme.borderLight),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppTheme.borderLight),
                                ),
                              ),
                              items: _unitOptions
                                  .map((u) => DropdownMenuItem(value: u, child: Text('/$u')))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedUnit = val);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Text(
                    'Estimasi Durasi *',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _durationController,
                    style: GoogleFonts.plusJakartaSans(color: AppTheme.textMain, fontSize: 13),
                    decoration: _buildInputDecoration('Contoh: Selesai 2 hari', Icons.schedule_outlined),
                    validator: (val) => (val == null || val.trim().isEmpty) ? 'Estimasi durasi wajib diisi' : null,
                  ),
                  const SizedBox(height: 14),

                  Text(
                    'Deskripsi Layanan *',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    style: GoogleFonts.plusJakartaSans(color: AppTheme.textMain, fontSize: 13),
                    decoration: _buildInputDecoration('Jelaskan detail layanan...', Icons.notes_outlined),
                    validator: (val) => (val == null || val.trim().isEmpty) ? 'Deskripsi wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Pilih Ikon Layanan',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: LaundryService.availableIcons.entries.map((entry) {
                      final isSelected = _selectedIcon == entry.key;
                      return InkWell(
                        onTap: () => setState(() => _selectedIcon = entry.key),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.primarySoft : AppTheme.bgLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? AppTheme.primary : AppTheme.borderLight,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LaundryService.iconForName(entry.key),
                                size: 16,
                                color: isSelected ? AppTheme.primary : AppTheme.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                entry.value,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  color: isSelected ? AppTheme.primary : AppTheme.textMain,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _isPopular ? AppTheme.amberSoft : AppTheme.bgLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _isPopular ? AppTheme.amberAccent.withValues(alpha: 0.4) : AppTheme.borderLight,
                      ),
                    ),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Tandai sebagai Populer',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textMain,
                        ),
                      ),
                      subtitle: Text(
                        'Tampilkan badge Populer & sorotan warna amber',
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppTheme.textMuted),
                      ),
                      value: _isPopular,
                      activeThumbColor: AppTheme.amberAccent,
                      onChanged: (val) => setState(() => _isPopular = val),
                    ),
                  ),
                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _submit,
                      icon: Icon(_isEdit ? Icons.save_outlined : Icons.add_rounded, size: 18),
                      label: Text(
                        _isEdit ? 'Perbarui Layanan' : 'Simpan Layanan',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
