import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/order_model.dart';
import '../models/laundry_service_model.dart';
import '../services/order_service.dart';

class OrderController extends GetxController {
  final OrderService _service = OrderService();

  // Reactive state
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Filter & Search
  final RxString searchQuery = ''.obs;
  final RxString selectedStatusFilter = 'Semua'.obs;

  // Layanan Laundry yang tersedia
  final List<LaundryService> availableServices = LaundryService.defaultServices;

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  // Filtered List berdasarkan pencarian dan filter status
  List<OrderModel> get filteredOrders {
    return orders.where((order) {
      final matchesSearch = order.customerName.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          order.phone.contains(searchQuery.value) ||
          order.service.toLowerCase().contains(searchQuery.value.toLowerCase());

      final matchesStatus = selectedStatusFilter.value == 'Semua' ||
          order.status.toLowerCase() == selectedStatusFilter.value.toLowerCase();

      return matchesSearch && matchesStatus;
    }).toList();
  }

  // Ringkasan Statistik Order
  int get totalOrdersCount => orders.length;
  int get inProgressCount => orders.where((o) => o.status == 'Diterima' || o.status == 'Dicuci').length;
  int get completedCount => orders.where((o) => o.status == 'Selesai' || o.status == 'Diambil').length;
  int get totalRevenue => orders.fold<int>(0, (sum, item) => sum + item.totalPrice);

  // FETCH ORDERS (READ ALL)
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
        'Tidak dapat terhubung ke REST API, memeriksa data lokal...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // CREATE ORDER
  Future<bool> createOrder(OrderModel newOrder) async {
    try {
      isLoading.value = true;
      final created = await _service.createOrder(newOrder);
      orders.insert(0, created);
      Get.snackbar(
        'Berhasil',
        'Order untuk ${created.customerName} berhasil disimpan!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF2BA8C4),
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Gagal menambahkan order: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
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
        'Data order ${result.customerName} berhasil diperbarui!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF2BA8C4),
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Gagal memperbarui order: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // UPDATE STATUS ALUR LAUNDRY (Diterima -> Dicuci -> Selesai -> Diambil)
  Future<bool> updateOrderStatus(String id, String newStatus) async {
    final existing = orders.firstWhereOrNull((o) => o.id == id);
    if (existing == null) return false;

    final updated = existing.copyWith(status: newStatus);
    final success = await updateOrder(id, updated);
    return success;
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
          'Order berhasil dihapus dari sistem.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.grey.shade800,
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
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Helper filter & search
  void setSearch(String query) {
    searchQuery.value = query;
  }

  void setFilter(String status) {
    selectedStatusFilter.value = status;
  }
}
