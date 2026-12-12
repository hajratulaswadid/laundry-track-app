import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/order_model.dart';

class OrderService {
  static const String baseUrl = 'https://674092b3d0b592a8b3706461.mockapi.io/api/v1/orders';
  
  static final List<OrderModel> _fallbackOrders = [
    OrderModel(
      id: '1',
      customerName: 'Ahmad Fauzi',
      phone: '081234567890',
      service: 'Kiloan Express',
      weight: 3.0,
      pricePerUnit: 7000,
      totalPrice: 21000,
      status: 'Dicuci',
      createdAt: '2026-11-22',
      notes: 'Selesai 6 jam, diantar ke rumah',
    ),
    OrderModel(
      id: '2',
      customerName: 'Siti Rahmawati',
      phone: '085712349988',
      service: 'Kiloan Reguler',
      weight: 4.5,
      pricePerUnit: 4000,
      totalPrice: 18000,
      status: 'Diterima',
      createdAt: '2026-11-22',
      notes: 'Deterjen ramah kulit, pewangi lavender',
    ),
    OrderModel(
      id: '3',
      customerName: 'Budi Santoso',
      phone: '082198765432',
      service: 'Cuci Sepatu',
      weight: 1.0,
      pricePerUnit: 25000,
      totalPrice: 25000,
      status: 'Selesai',
      createdAt: '2026-11-21',
      notes: 'Sneakers putih Adidas, deep clean',
    ),
    OrderModel(
      id: '4',
      customerName: 'Dewi Lestari',
      phone: '081344556677',
      service: 'Dry Clean Jas',
      weight: 1.0,
      pricePerUnit: 35000,
      totalPrice: 35000,
      status: 'Diambil',
      createdAt: '2026-11-20',
      notes: 'Jas hitam formal + hanger',
    ),
    OrderModel(
      id: '5',
      customerName: 'Rian Pratama',
      phone: '089677889900',
      service: 'Cuci Selimut / Bed Cover',
      weight: 2.0,
      pricePerUnit: 20000,
      totalPrice: 40000,
      status: 'Diterima',
      createdAt: '2026-11-22',
      notes: 'Bedcover king size floral dicuci terpisah',
    ),
  ];

  static bool _useMockFallback = false;

  Future<List<OrderModel>> getOrders() async {
    if (_useMockFallback) {
      await Future.delayed(const Duration(milliseconds: 300));
      return List<OrderModel>.from(_fallbackOrders);
    }

    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 7));

      if (response.statusCode == 200) {
        final List<dynamic> decoded = json.decode(response.body);
        final list = decoded.map((item) => OrderModel.fromJson(item)).toList();
        if (list.isEmpty) {
          return List<OrderModel>.from(_fallbackOrders);
        }
        return list;
      } else {
        _useMockFallback = true;
        return List<OrderModel>.from(_fallbackOrders);
      }
    } catch (e) {
      _useMockFallback = true;
      return List<OrderModel>.from(_fallbackOrders);
    }
  }

  Future<OrderModel> getOrderById(String id) async {
    if (_useMockFallback) {
      await Future.delayed(const Duration(milliseconds: 250));
      return _fallbackOrders.firstWhere(
        (o) => o.id == id,
        orElse: () => throw Exception('Order tidak ditemukan'),
      );
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 7));

      if (response.statusCode == 200) {
        return OrderModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Gagal memuat detail order');
      }
    } catch (e) {
      return _fallbackOrders.firstWhere(
        (o) => o.id == id,
        orElse: () => throw Exception('Order tidak ditemukan: $e'),
      );
    }
  }

  Future<OrderModel> createOrder(OrderModel order) async {
    if (_useMockFallback) {
      await Future.delayed(const Duration(milliseconds: 300));
      final newId = (DateTime.now().millisecondsSinceEpoch % 10000).toString();
      final created = order.copyWith(id: newId);
      _fallbackOrders.insert(0, created);
      return created;
    }

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(order.toJson()),
      ).timeout(const Duration(seconds: 7));

      if (response.statusCode == 201 || response.statusCode == 200) {
        return OrderModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Gagal membuat order');
      }
    } catch (e) {
      final newId = (DateTime.now().millisecondsSinceEpoch % 10000).toString();
      final created = order.copyWith(id: newId);
      _fallbackOrders.insert(0, created);
      return created;
    }
  }

  Future<OrderModel> updateOrder(String id, OrderModel order) async {
    if (_useMockFallback) {
      await Future.delayed(const Duration(milliseconds: 300));
      final index = _fallbackOrders.indexWhere((o) => o.id == id);
      if (index != -1) {
        _fallbackOrders[index] = order.copyWith(id: id);
        return _fallbackOrders[index];
      }
      throw Exception('Order tidak ditemukan');
    }

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(order.toJson()),
      ).timeout(const Duration(seconds: 7));

      if (response.statusCode == 200) {
        return OrderModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Gagal memperbarui order');
      }
    } catch (e) {
      final index = _fallbackOrders.indexWhere((o) => o.id == id);
      if (index != -1) {
        _fallbackOrders[index] = order.copyWith(id: id);
        return _fallbackOrders[index];
      }
      throw Exception('Gagal update: $e');
    }
  }

  Future<bool> deleteOrder(String id) async {
    if (_useMockFallback) {
      await Future.delayed(const Duration(milliseconds: 300));
      _fallbackOrders.removeWhere((o) => o.id == id);
      return true;
    }

    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 7));

      if (response.statusCode == 200 || response.statusCode == 204) {
        _fallbackOrders.removeWhere((o) => o.id == id);
        return true;
      } else {
        throw Exception('Gagal menghapus order');
      }
    } catch (e) {
      _fallbackOrders.removeWhere((o) => o.id == id);
      return true;
    }
  }
}
