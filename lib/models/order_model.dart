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
  String paymentMethod;
  String estimatedTime;
  String ownerId;

  OrderModel({
    this.id,
    required this.customerName,
    required this.phone,
    required this.service,
    required this.weight,
    required this.pricePerUnit,
    required this.totalPrice,
    this.status = 'Diambil',
    required this.createdAt,
    this.notes = '',
    this.paymentMethod = 'Transfer Bank',
    this.estimatedTime = '12:30',
    this.ownerId = '',
  });

  String get formattedCode {
    final raw = (id ?? '0000').trim();
    if (raw.toUpperCase().startsWith('LT-')) return '#$raw';
    if (raw.toUpperCase().startsWith('#LT-')) return raw;
    return '#LT-${raw.padLeft(4, '0')}';
  }

  bool get isCompleted => status.toLowerCase() == 'selesai';

  String get displayStatusLabel {
    switch (status.toLowerCase()) {
      case 'diterima':
      case 'diambil':
        return 'Diambil';
      case 'dicuci':
        return 'Sedang Dicuci';
      case 'dikeringkan':
        return 'Dikeringkan';
      case 'disetrika':
        return 'Sedang Disetrika';
      case 'selesai':
        return 'Selesai';
      default:
        return status;
    }
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']?.toString(),
      customerName: json['customerName']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      service: json['service']?.toString() ?? 'Cuci + Setrika',
      weight: (json['weight'] is num)
          ? (json['weight'] as num).toDouble()
          : double.tryParse(json['weight']?.toString() ?? '1.0') ?? 1.0,
      pricePerUnit: (json['pricePerUnit'] is num)
          ? (json['pricePerUnit'] as num).toInt()
          : int.tryParse(json['pricePerUnit']?.toString() ?? '8000') ?? 8000,
      totalPrice: (json['totalPrice'] is num)
          ? (json['totalPrice'] as num).toInt()
          : int.tryParse(json['totalPrice']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString() ?? 'Diambil',
      createdAt: json['createdAt']?.toString() ?? DateTime.now().toIso8601String().substring(0, 10),
      notes: json['notes']?.toString() ?? '',
      paymentMethod: json['paymentMethod']?.toString() ?? 'Transfer Bank',
      estimatedTime: json['estimatedTime']?.toString() ?? '12:30',
      ownerId: json['ownerId']?.toString() ?? '',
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
      'paymentMethod': paymentMethod,
      'estimatedTime': estimatedTime,
      'ownerId': ownerId,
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
    String? paymentMethod,
    String? estimatedTime,
    String? ownerId,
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
      paymentMethod: paymentMethod ?? this.paymentMethod,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      ownerId: ownerId ?? this.ownerId,
    );
  }
}
