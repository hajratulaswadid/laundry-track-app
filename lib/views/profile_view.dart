import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';
import 'info_view.dart';
import 'main_navigation_view.dart';
import 'service_catalog_view.dart';

class ProfileView extends StatelessWidget {
  ProfileView({super.key});

  final AuthController auth = Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController());

  void _showSimpleSheet(BuildContext context, String title, String content) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.borderLight,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textMain,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              content,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppTheme.textMuted,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'Tutup',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppTheme.surfaceLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Keluar dari Akun?',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppTheme.textMain,
          ),
        ),
        content: Text(
          'Anda perlu masuk kembali untuk mengakses aplikasi Laundry Track.',
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppTheme.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Batal', style: GoogleFonts.plusJakartaSans(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              auth.logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.roseAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Keluar', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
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
            'Profil',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.textMain,
            ),
          ),
        ),
      ),
      body: Obx(() {
        final user = auth.currentUser.value;
        final name = user?.name ?? 'Pengguna LaundryTrack';
        final contact = user?.contactLabel ?? '-';
        final role = user?.role ?? 'Pelanggan';
        final isAdmin = auth.isAdmin;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User Header matching Screen 6 + Role Badge
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: isAdmin ? AppTheme.primarySoft : AppTheme.mintSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isAdmin ? Icons.admin_panel_settings_rounded : Icons.person_rounded,
                      size: 32,
                      color: isAdmin ? AppTheme.primary : AppTheme.mintAccent,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textMain,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: isAdmin ? AppTheme.primarySoft : AppTheme.mintSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                role,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: isAdmin ? AppTheme.primary : AppTheme.mintAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          contact,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: AppTheme.textMuted,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (isAdmin) ...[
                _buildMenuTile(
                  icon: Icons.sell_outlined,
                  title: 'Kelola Katalog Layanan',
                  onTap: () => Get.to(() => const ServiceCatalogView()),
                ),
                const Divider(color: AppTheme.borderLight, height: 1),
              ],

              // Menu List matching Screen 6
              _buildMenuTile(
                icon: Icons.person_outline_rounded,
                title: 'Data Diri',
                onTap: () => _showSimpleSheet(
                  context,
                  'Data Diri',
                  'Nama: $name\nKontak: $contact\nRole: $role',
                ),
              ),
              const Divider(color: AppTheme.borderLight, height: 1),
              _buildMenuTile(
                icon: Icons.location_on_outlined,
                title: 'Alamat Pengiriman',
                onTap: () => _showSimpleSheet(
                  context,
                  'Alamat Pengiriman & Outlet',
                  'Gratis antar-jemput dalam radius 5 km dari Outlet Laundry Track (Malang / Jember, Jawa Timur).',
                ),
              ),
              const Divider(color: AppTheme.borderLight, height: 1),
              _buildMenuTile(
                icon: Icons.credit_card_outlined,
                title: 'Metode Pembayaran',
                onTap: () => _showSimpleSheet(
                  context,
                  'Metode Pembayaran Tersedia',
                  '• Transfer Bank (BCA, BNI, Mandiri, BRI)\n• E-Wallet (GoPay, OVO, DANA, ShopeePay)\n• Kartu Debit/Kredit (Visa, Mastercard, JCB)\n• Bayar di Tempat (COD)',
                ),
              ),
              const Divider(color: AppTheme.borderLight, height: 1),
              _buildMenuTile(
                icon: Icons.notifications_none_rounded,
                title: 'Notifikasi',
                onTap: () {
                  if (Get.isRegistered<MainNavigationController>()) {
                    Get.find<MainNavigationController>().changeTab(2);
                  }
                },
              ),
              const Divider(color: AppTheme.borderLight, height: 1),
              _buildMenuTile(
                icon: Icons.help_outline_rounded,
                title: 'Bantuan & FAQ',
                onTap: () => _showSimpleSheet(
                  context,
                  'Bantuan & FAQ',
                  '1. Pesan layanan laundry langsung dari tombol "+ Pesan Layanan Laundry" di Beranda.\n'
                  '2. Pantau status cucian secara real-time (Diambil → Dicuci → Dikeringkan → Disetrika → Selesai).\n'
                  '3. Gunakan tombol Salin Struk WhatsApp di halaman Detail Pesanan untuk mengirim nota digital.',
                ),
              ),
              const Divider(color: AppTheme.borderLight, height: 1),
              _buildMenuTile(
                icon: Icons.info_outline_rounded,
                title: 'Tentang Aplikasi',
                onTap: () => Get.to(() => const InfoView()),
              ),
              const SizedBox(height: 28),

              // Soft Pink/Red Keluar Button matching Screen 6
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: () => _confirmLogout(context),
                  style: TextButton.styleFrom(
                    backgroundColor: AppTheme.roseSoft,
                    foregroundColor: AppTheme.roseAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Keluar',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.roseAccent,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: [
            Icon(icon, size: 21, color: AppTheme.textMuted),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textMain,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AppTheme.textSub),
          ],
        ),
      ),
    );
  }
}
