import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/order_model.dart';
import '../models/laundry_service_model.dart';
import '../services/order_service.dart';
import '../theme/app_theme.dart';
import 'auth_controller.dart';

class OrderController extends GetxController {
  final OrderService _service = OrderService();

  static const List<String> trackingSteps = [
    'Diambil',
    'Dicuci',
    'Dikeringkan',
    'Disetrika',
    'Selesai',
  ];

  // Reactive state
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Filter & Search
  final RxString searchQuery = ''.obs;
  final RxString selectedStatusFilter = 'Semua'.obs;

  // Layanan Laundry yang tersedia (Reactive & Persisted)
  final RxList<LaundryService> availableServices =
      LaundryService.defaultServices.toList().obs;

  @override
  void onInit() {
    super.onInit();
    fetchServices();
    fetchOrders();
  }

  Future<void> fetchServices() async {
    final loaded = await _service.getServices();
    availableServices.assignAll(loaded);
  }

  int stepIndexForStatus(String status) {
    final lower = status.toLowerCase();
    if (lower == 'diterima' || lower == 'diambil') return 0;
    if (lower == 'dicuci') return 1;
    if (lower == 'dikeringkan') return 2;
    if (lower == 'disetrika') return 3;
    if (lower == 'selesai') return 4;
    return 0;
  }

  // Daftar pesanan sesuai role: Admin melihat semua, Pelanggan hanya melihat miliknya sendiri
  List<OrderModel> get visibleOrders {
    if (!Get.isRegistered<AuthController>()) return orders.toList();
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;
    if (user == null || user.isAdmin) {
      return orders.toList();
    }

    final userNameLower = user.name.trim().toLowerCase();
    final userPhoneNorm = user.phone.isNotEmpty ? AuthController.normalizePhone(user.phone) : '';

    return orders.where((order) {
      if (order.ownerId.isNotEmpty) {
        return order.ownerId == user.id;
      }
      final matchName = order.customerName.trim().toLowerCase() == userNameLower;
      final matchPhone = userPhoneNorm.isNotEmpty &&
          AuthController.normalizePhone(order.phone) == userPhoneNorm;
      return matchName || matchPhone;
    }).toList();
  }

  // Filtered List berdasarkan pencarian dan filter status (Semua / Selesai / Diproses)
  List<OrderModel> get filteredOrders {
    return visibleOrders.where((order) {
      final q = searchQuery.value.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          order.customerName.toLowerCase().contains(q) ||
          order.phone.contains(q) ||
          order.service.toLowerCase().contains(q) ||
          order.formattedCode.toLowerCase().contains(q);

      final filter = selectedStatusFilter.value;
      bool matchesStatus = true;
      if (filter == 'Selesai') {
        matchesStatus = order.isCompleted;
      } else if (filter == 'Diproses') {
        matchesStatus = !order.isCompleted;
      } else if (filter != 'Semua') {
        matchesStatus = order.status.toLowerCase() == filter.toLowerCase();
      }

      return matchesSearch && matchesStatus;
    }).toList();
  }

  // Ringkasan Statistik Order (berdasarkan pesanan yang terlihat)
  int get totalOrdersCount => visibleOrders.length;
  int get inProgressCount => visibleOrders.where((o) => !o.isCompleted).length;
  int get completedCount => visibleOrders.where((o) => o.isCompleted).length;
  int get totalRevenue => visibleOrders.fold<int>(0, (sum, item) => sum + item.totalPrice);

  OrderModel? get latestActiveOrder {
    final list = visibleOrders;
    final active = list.firstWhereOrNull((o) => !o.isCompleted);
    return active ?? (list.isNotEmpty ? list.first : null);
  }

  // FETCH ORDERS
  Future<void> fetchOrders() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final result = await _service.getOrders();
      orders.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Gagal memuat data order: $e';
      Get.snackbar(
        'Gagal Memuat',
        'Tidak dapat memuat data pesanan.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.roseAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // CREATE ORDER & RETURN CREATED MODEL
  Future<OrderModel?> createOrderAndReturn(OrderModel newOrder) async {
    try {
      isLoading.value = true;
      final created = await _service.createOrder(newOrder);
      orders.insert(0, created);
      return created;
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Gagal menambahkan order: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.roseAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  // CREATE ORDER (boolean wrapper)
  Future<bool> createOrder(OrderModel newOrder) async {
    final created = await createOrderAndReturn(newOrder);
    if (created != null) {
      Get.snackbar(
        'Berhasil',
        'Pesanan untuk ${created.customerName} berhasil disimpan!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.primary,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return true;
    }
    return false;
  }

  // UPDATE ORDER
  Future<bool> updateOrder(String id, OrderModel updatedOrder) async {
    try {
      isLoading.value = true;
      final result = await _service.updateOrder(id, updatedOrder);
      final index = orders.indexWhere((o) => o.id == id);
      if (index != -1) {
        orders[index] = result;
      }
      Get.snackbar(
        'Berhasil',
        'Data pesanan ${result.customerName} berhasil diperbarui!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.primary,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Gagal memperbarui order: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.roseAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // UPDATE STATUS ALUR LAUNDRY (Diambil -> Dicuci -> Dikeringkan -> Disetrika -> Selesai)
  Future<bool> updateOrderStatus(String id, String newStatus) async {
    final existing = orders.firstWhereOrNull((o) => o.id == id);
    if (existing == null) return false;

    final updated = existing.copyWith(status: newStatus);
    return updateOrder(id, updated);
  }

  // DELETE ORDER
  Future<bool> deleteOrder(String id) async {
    try {
      isLoading.value = true;
      final success = await _service.deleteOrder(id);
      if (success) {
        orders.removeWhere((o) => o.id == id);
        Get.snackbar(
          'Dihapus',
          'Pesanan berhasil dihapus dari sistem.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppTheme.textMain,
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
        );
      }
      return success;
    } catch (e) {
      Get.snackbar(
        'Gagal Menghapus',
        'Gagal menghapus order: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.roseAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // CRUD KATALOG LAYANAN
  void createService(LaundryService newService) {
    availableServices.add(newService);
    _service.saveServices(availableServices.toList());
    Get.snackbar(
      'Berhasil',
      'Layanan "${newService.name}" berhasil ditambahkan!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.primary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
    );
  }

  void updateService(String id, LaundryService updatedService) {
    final index = availableServices.indexWhere((s) => s.id == id);
    if (index != -1) {
      availableServices[index] = updatedService;
      _service.saveServices(availableServices.toList());
      Get.snackbar(
        'Berhasil',
        'Layanan "${updatedService.name}" berhasil diperbarui!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.primary,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    }
  }

  bool deleteService(String id) {
    if (availableServices.length <= 1) {
      Get.snackbar(
        'Tidak Dapat Menghapus',
        'Minimal harus ada 1 layanan aktif di katalog.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.amberAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return false;
    }

    final target = availableServices.firstWhereOrNull((s) => s.id == id);
    if (target == null) return false;

    availableServices.removeWhere((s) => s.id == id);
    _service.saveServices(availableServices.toList());
    Get.snackbar(
      'Dihapus',
      'Layanan "${target.name}" berhasil dihapus.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.textMain,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
    );
    return true;
  }

  void setSearch(String query) {
    searchQuery.value = query;
  }

  void setFilter(String status) {
    selectedStatusFilter.value = status;
  }

  String iconNameForService(String serviceName) {
    final match = availableServices.firstWhereOrNull(
      (s) => s.name.toLowerCase() == serviceName.toLowerCase(),
    );
    if (match != null) return match.iconName;
    final lower = serviceName.toLowerCase();
    if (lower.contains('express')) return 'bolt';
    if (lower.contains('setrika')) return 'iron';
    if (lower.contains('sepatu')) return 'footwear';
    if (lower.contains('jas') || lower.contains('dry')) return 'checkroom';
    if (lower.contains('selimut') || lower.contains('bed')) return 'bed';
    return 'local_laundry_service';
  }
}
