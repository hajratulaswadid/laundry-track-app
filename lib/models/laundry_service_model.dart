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
