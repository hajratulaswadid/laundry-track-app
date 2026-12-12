import 'package:flutter/material.dart';

class LaundryService {
  final String id;
  final String name;
  final int price;
  final String unit; // 'kg' or 'pasang' or 'potong'
  final String duration;
  final String description;
  final String iconName;
  final bool isPopular;

  const LaundryService({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    required this.duration,
    required this.description,
    required this.iconName,
    this.isPopular = false,
  });

  LaundryService copyWith({
    String? id,
    String? name,
    int? price,
    String? unit,
    String? duration,
    String? description,
    String? iconName,
    bool? isPopular,
  }) {
    return LaundryService(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      duration: duration ?? this.duration,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      isPopular: isPopular ?? this.isPopular,
    );
  }

  factory LaundryService.fromJson(Map<String, dynamic> json) {
    return LaundryService(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: (json['price'] is num)
          ? (json['price'] as num).toInt()
          : int.tryParse(json['price']?.toString() ?? '0') ?? 0,
      unit: json['unit']?.toString() ?? 'kg',
      duration: json['duration']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      iconName: json['iconName']?.toString() ?? 'local_laundry_service',
      isPopular: json['isPopular'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'unit': unit,
      'duration': duration,
      'description': description,
      'iconName': iconName,
      'isPopular': isPopular,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LaundryService && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  static IconData iconForName(String iconName) {
    switch (iconName) {
      case 'bolt':
        return Icons.bolt_rounded;
      case 'iron':
        return Icons.iron_outlined;
      case 'footwear':
        return Icons.cleaning_services_outlined;
      case 'checkroom':
        return Icons.dry_cleaning_outlined;
      case 'bed':
        return Icons.bed_outlined;
      case 'local_laundry_service':
      default:
        return Icons.local_laundry_service_outlined;
    }
  }

  static const Map<String, String> availableIcons = {
    'local_laundry_service': 'Cuci',
    'bolt': 'Express',
    'iron': 'Setrika',
    'footwear': 'Sepatu',
    'checkroom': 'Jas/Dry Clean',
    'bed': 'Bed Cover',
  };

  static const List<LaundryService> defaultServices = [
    LaundryService(
      id: 'srv_reguler',
      name: 'Kiloan Reguler',
      price: 4000,
      unit: 'kg',
      duration: 'Selesai 2 hari',
      description: 'Cuci, kering, lipat. Bersih dan wangi ekonomis.',
      iconName: 'local_laundry_service',
      isPopular: false,
    ),
    LaundryService(
      id: 'srv_express',
      name: 'Kiloan Express',
      price: 7000,
      unit: 'kg',
      duration: 'Selesai 6 jam',
      description: 'Cuci, kering, lipat kilat. Diantar hari ini juga.',
      iconName: 'bolt',
      isPopular: true,
    ),
    LaundryService(
      id: 'srv_setrika',
      name: 'Setrika Saja',
      price: 3000,
      unit: 'kg',
      duration: 'Selesai 1 hari',
      description: 'Cucian sudah bersih, tinggal disetrika rapi & wangi.',
      iconName: 'iron',
      isPopular: false,
    ),
    LaundryService(
      id: 'srv_sepatu',
      name: 'Cuci Sepatu',
      price: 25000,
      unit: 'pasang',
      duration: 'Selesai 2 hari',
      description: 'Deep clean, termasuk pembersihan sol dan tali.',
      iconName: 'footwear',
      isPopular: false,
    ),
    LaundryService(
      id: 'srv_jas',
      name: 'Dry Clean Jas',
      price: 35000,
      unit: 'potong',
      duration: 'Selesai 3 hari',
      description: 'Untuk jas, blazer, gaun, dan bahan halus lainnya.',
      iconName: 'checkroom',
      isPopular: false,
    ),
    LaundryService(
      id: 'srv_bedcover',
      name: 'Cuci Selimut / Bed Cover',
      price: 20000,
      unit: 'potong',
      duration: 'Selesai 2 hari',
      description: 'Ukuran besar, dicuci higienis terpisah per pelanggan.',
      iconName: 'bed',
      isPopular: false,
    ),
  ];
}
