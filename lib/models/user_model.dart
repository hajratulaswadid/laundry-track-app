class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String password;
  final String role;

  const UserModel({
    required this.id,
    required this.name,
    this.email = '',
    this.phone = '',
    required this.password,
    this.role = 'Pelanggan',
  });

  bool get isAdmin => role.toLowerCase().contains('admin');

  String get contactLabel {
    if (email.isNotEmpty && phone.isNotEmpty) return '$email • $phone';
    if (email.isNotEmpty) return email;
    if (phone.isNotEmpty) return phone;
    return '-';
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      role: json['role']?.toString() ?? 'Pelanggan',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
      'role': role,
    };
  }
}
