import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../views/main_navigation_view.dart';

class AuthController extends GetxController {
  static const String _usersStorageKey = 'laundry_track_users_v1';
  static const String _sessionStorageKey = 'laundry_track_current_user_v1';

  static const UserModel defaultAdmin = UserModel(
    id: 'usr_admin',
    name: 'Admin LaundryTrack',
    email: 'admin@laundrytrack.id',
    phone: '081111111111',
    password: 'admin123',
    role: 'Admin Outlet',
  );

  static const UserModel defaultCustomer = UserModel(
    id: 'usr_customer',
    name: 'Andi Pratama',
    email: 'andi@laundrytrack.id',
    phone: '081234567890',
    password: 'customer123',
    role: 'Pelanggan',
  );

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxBool isLoading = false.obs;

  bool get isLoggedIn => currentUser.value != null;
  bool get isAdmin => currentUser.value?.isAdmin ?? false;

  static String normalizePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.startsWith('+62')) {
      digits = '0${digits.substring(3)}';
    } else if (digits.startsWith('62') && digits.length >= 11) {
      digits = '0${digits.substring(2)}';
    }
    return digits;
  }

  static bool isValidEmail(String value) {
    final trimmed = value.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
  }

  static bool isValidPhone(String value) {
    final cleaned = value.trim();
    if (!RegExp(r'^[0-9+\-\s()]+$').hasMatch(cleaned)) return false;
    final normalized = normalizePhone(cleaned);
    return RegExp(r'^[0-9]{10,15}$').hasMatch(normalized);
  }

  Future<void> initSession() async {
    await _ensureDefaultUsers();
    final prefs = await SharedPreferences.getInstance();
    final rawSession = prefs.getString(_sessionStorageKey);
    if (rawSession != null) {
      try {
        final decoded = Map<String, dynamic>.from(json.decode(rawSession) as Map);
        currentUser.value = UserModel.fromJson(decoded);
      } catch (_) {
        currentUser.value = null;
      }
    }
  }

  Future<List<UserModel>> _ensureDefaultUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersStorageKey);
    List<UserModel> list = [];
    if (raw != null) {
      try {
        final List<dynamic> decoded = json.decode(raw);
        list = decoded
            .map((item) => UserModel.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList();
      } catch (_) {}
    }

    bool changed = false;
    if (!list.any((u) => u.id == defaultAdmin.id || u.email == defaultAdmin.email)) {
      list.insert(0, defaultAdmin);
      changed = true;
    }
    if (!list.any((u) => u.id == defaultCustomer.id || u.email == defaultCustomer.email)) {
      list.add(defaultCustomer);
      changed = true;
    }

    if (changed) {
      await _saveUsers(list);
    }
    return list;
  }

  Future<void> _saveUsers(List<UserModel> users) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(users.map((u) => u.toJson()).toList());
    await prefs.setString(_usersStorageKey, encoded);
  }

  Future<void> _saveSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionStorageKey, json.encode(user.toJson()));
    currentUser.value = user;
  }

  Future<String?> login(String identifier, String password) async {
    isLoading.value = true;
    try {
      final users = await _ensureDefaultUsers();
      final input = identifier.trim().toLowerCase();
      final normalizedInputPhone = normalizePhone(identifier.trim());

      final matched = users.firstWhereOrNull((u) {
        final emailLower = u.email.toLowerCase();
        final usernamePart = emailLower.isNotEmpty ? emailLower.split('@').first : '';
        final userPhone = u.phone.isNotEmpty ? normalizePhone(u.phone) : '';

        final matchesEmail = emailLower.isNotEmpty &&
            (emailLower == input || usernamePart == input);
        final matchesPhone = userPhone.isNotEmpty &&
            normalizedInputPhone.isNotEmpty &&
            userPhone == normalizedInputPhone;

        return (matchesEmail || matchesPhone) && u.password == password;
      });

      if (matched == null) {
        return 'Email/nomor HP atau password salah.';
      }

      await _saveSession(matched);

      if (Get.isRegistered<MainNavigationController>()) {
        Get.find<MainNavigationController>().changeTab(0);
      }
      Get.offAllNamed(AppRoutes.home);
      Get.snackbar(
        'Selamat Datang!',
        'Berhasil masuk sebagai ${matched.name}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.primary,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> register({
    required String name,
    required String contact,
    required String password,
  }) async {
    isLoading.value = true;
    try {
      final users = await _ensureDefaultUsers();
      final trimmed = contact.trim();
      final isEmail = isValidEmail(trimmed);
      final isPhone = !isEmail && isValidPhone(trimmed);

      if (!isEmail && !isPhone) {
        return 'Masukkan alamat email atau nomor HP yang valid.';
      }

      final normalizedEmail = isEmail ? trimmed.toLowerCase() : '';
      final normalizedPhone = isPhone ? normalizePhone(trimmed) : '';

      final exists = users.any((u) {
        if (isEmail && u.email.isNotEmpty) {
          return u.email.toLowerCase() == normalizedEmail;
        }
        if (isPhone && u.phone.isNotEmpty) {
          return normalizePhone(u.phone) == normalizedPhone;
        }
        return false;
      });

      if (exists) {
        return isEmail
            ? 'Email sudah terdaftar. Silakan masuk atau gunakan email lain.'
            : 'Nomor HP sudah terdaftar. Silakan masuk atau gunakan nomor lain.';
      }

      final newUser = UserModel(
        id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        email: normalizedEmail,
        phone: normalizedPhone,
        password: password,
        role: 'Pelanggan',
      );

      users.add(newUser);
      await _saveUsers(users);
      await _saveSession(newUser);

      if (Get.isRegistered<MainNavigationController>()) {
        Get.find<MainNavigationController>().changeTab(0);
      }
      Get.offAllNamed(AppRoutes.home);
      Get.snackbar(
        'Akun Berhasil Dibuat!',
        'Selamat datang di LaundryTrack, ${newUser.name}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.mintAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionStorageKey);
    currentUser.value = null;

    if (Get.isRegistered<MainNavigationController>()) {
      Get.find<MainNavigationController>().changeTab(0);
    }
    Get.offAllNamed(AppRoutes.login);
    Get.snackbar(
      'Berhasil Keluar',
      'Sesi akun Anda telah diakhiri.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.textMain,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
    );
  }
}
