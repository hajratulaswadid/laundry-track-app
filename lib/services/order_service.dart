import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/laundry_service_model.dart';
import '../models/order_model.dart';

class OrderService {
  static const String baseUrl = 'https://674092b3d0b592a8b3706461.mockapi.io/api/v1/orders';
  static const String _ordersStorageKey = 'laundry_track_orders_v1';
  static const String _servicesStorageKey = 'laundry_track_services_v1';

  static final List<OrderModel> _defaultOrders = [
    OrderModel(
      id: '0423',
      customerName: 'Andi Pratama',
      phone: '081234567890',
      service: 'Kiloan Express',
      weight: 2.0,
      pricePerUnit: 7000,
      totalPrice: 14000,
      status: 'Dicuci',
      createdAt: '2026-12-12',
      notes: 'Selesai 6 jam, pisahkan pakaian putih',
      paymentMethod: 'Transfer Bank',
      estimatedTime: '12:30',
      ownerId: 'usr_customer',
    ),
    OrderModel(
      id: '0419',
      customerName: 'Siti Rahmawati',
      phone: '085712349988',
      service: 'Kiloan Reguler',
      weight: 3.0,
      pricePerUnit: 4000,
      totalPrice: 12000,
      status: 'Selesai',
      createdAt: '2026-12-11',
      notes: 'Deterjen ramah kulit, pewangi lavender',
      paymentMethod: 'E-Wallet',
      estimatedTime: '15:00',
      ownerId: 'usr_siti',
    ),
    OrderModel(
      id: '0415',
      customerName: 'Andi Pratama',
      phone: '081234567890',
      service: 'Setrika Saja',
      weight: 2.0,
      pricePerUnit: 3000,
      totalPrice: 6000,
      status: 'Selesai',
      createdAt: '2026-12-10',
      notes: 'Setrika uap rapi',
      paymentMethod: 'Bayar di Tempat (COD)',
      estimatedTime: '17:00',
      ownerId: 'usr_customer',
    ),
    OrderModel(
      id: '0408',
      customerName: 'Dewi Lestari',
      phone: '081344556677',
      service: 'Dry Clean Jas',
      weight: 1.0,
      pricePerUnit: 35000,
      totalPrice: 35000,
      status: 'Disetrika',
      createdAt: '2026-12-09',
      notes: 'Jas hitam formal + hanger',
      paymentMethod: 'Kartu Debit/Kredit',
      estimatedTime: '16:00',
      ownerId: 'usr_dewi',
    ),
  ];

  // --- Local Storage Helpers (SharedPreferences) ---

  Future<List<OrderModel>?> _readOrdersFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_ordersStorageKey);
    if (raw == null) return null;
    try {
      final List<dynamic> decoded = json.decode(raw);
      return decoded
          .map((item) => OrderModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveOrdersToPrefs(List<OrderModel> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(orders.map((o) => o.toJson()).toList());
    await prefs.setString(_ordersStorageKey, encoded);
  }

  // --- Services Catalog Persistence ---

  Future<List<LaundryService>> getServices() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_servicesStorageKey);
    if (raw != null) {
      try {
        final List<dynamic> decoded = json.decode(raw);
        final list = decoded
            .map((item) => LaundryService.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList();
        if (list.isNotEmpty) return list;
      } catch (_) {}
    }
    final defaults = LaundryService.defaultServices.toList();
    await saveServices(defaults);
    return defaults;
  }

  Future<void> saveServices(List<LaundryService> services) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(services.map((s) => s.toJson()).toList());
    await prefs.setString(_servicesStorageKey, encoded);
  }

  // --- Orders CRUD (Persistent in SharedPreferences + Best-Effort API Sync) ---

  Future<List<OrderModel>> getOrders() async {
    final localOrders = await _readOrdersFromPrefs();
    if (localOrders != null) {
      return localOrders;
    }

    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> decoded = json.decode(response.body);
        final list = decoded.map((item) => OrderModel.fromJson(item)).toList();
        if (list.isNotEmpty) {
          await _saveOrdersToPrefs(list);
          return list;
        }
      }
    } catch (_) {}

    final seeded = List<OrderModel>.from(_defaultOrders);
    await _saveOrdersToPrefs(seeded);
    return seeded;
  }

  Future<OrderModel> getOrderById(String id) async {
    final orders = await getOrders();
    return orders.firstWhere(
      (o) => o.id == id,
      orElse: () => throw Exception('Order tidak ditemukan'),
    );
  }

  Future<OrderModel> createOrder(OrderModel order) async {
    final orders = await getOrders();
    OrderModel created;

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(order.toJson()),
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 201 || response.statusCode == 200) {
        created = OrderModel.fromJson(json.decode(response.body));
      } else {
        created = order.copyWith(id: _generateLocalId(orders));
      }
    } catch (_) {
      created = order.copyWith(id: _generateLocalId(orders));
    }

    orders.insert(0, created);
    await _saveOrdersToPrefs(orders);
    return created;
  }

  Future<OrderModel> updateOrder(String id, OrderModel order) async {
    final orders = await getOrders();
    OrderModel updated = order.copyWith(id: id);

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updated.toJson()),
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        updated = OrderModel.fromJson(json.decode(response.body));
      }
    } catch (_) {}

    final index = orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      orders[index] = updated;
    } else {
      orders.insert(0, updated);
    }
    await _saveOrdersToPrefs(orders);
    return updated;
  }

  Future<bool> deleteOrder(String id) async {
    final orders = await getOrders();

    try {
      await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 4));
    } catch (_) {}

    orders.removeWhere((o) => o.id == id);
    await _saveOrdersToPrefs(orders);
    return true;
  }

  String _generateLocalId(List<OrderModel> existing) {
    final numericIds = existing
        .map((o) => int.tryParse((o.id ?? '').replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    final maxId = numericIds.isEmpty ? 423 : numericIds.reduce((a, b) => a > b ? a : b);
    return (maxId + 1).toString().padLeft(4, '0');
  }
}
