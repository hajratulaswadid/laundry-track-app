class OrderModel {
  String? id;
  String customerName;
  String phone;
  String service;
  double weight;
  int pricePerUnit;
  int totalPrice;
  String status;
  String createdAt;
  String notes;

  OrderModel({
    this.id,
    required this.customerName,
    required this.phone,
    required this.service,
    required this.weight,
    required this.pricePerUnit,
    required this.totalPrice,
    this.status = 'Diterima',
    required this.createdAt,
    this.notes = '',
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']?.toString(),
      customerName: json['customerName']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      service: json['service']?.toString() ?? 'Cuci Komplit (Cuci + Setrika)',
      weight: (json['weight'] is num)
          ? (json['weight'] as num).toDouble()
          : double.tryParse(json['weight']?.toString() ?? '1.0') ?? 1.0,
      pricePerUnit: (json['pricePerUnit'] is num)
          ? (json['pricePerUnit'] as num).toInt()
          : int.tryParse(json['pricePerUnit']?.toString() ?? '7000') ?? 7000,
      totalPrice: (json['totalPrice'] is num)
          ? (json['totalPrice'] as num).toInt()
          : int.tryParse(json['totalPrice']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString() ?? 'Diterima',
      createdAt: json['createdAt']?.toString() ?? DateTime.now().toIso8601String().substring(0, 10),
      notes: json['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'customerName': customerName,
      'phone': phone,
      'service': service,
      'weight': weight,
      'pricePerUnit': pricePerUnit,
      'totalPrice': totalPrice,
      'status': status,
      'createdAt': createdAt,
      'notes': notes,
    };
    if (id != null && id!.isNotEmpty) {
      data['id'] = id;
    }
    return data;
  }

  OrderModel copyWith({
    String? id,
    String? customerName,
    String? phone,
    String? service,
    double? weight,
    int? pricePerUnit,
    int? totalPrice,
    String? status,
    String? createdAt,
    String? notes,
  }) {
    return OrderModel(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      phone: phone ?? this.phone,
      service: service ?? this.service,
      weight: weight ?? this.weight,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }
}
