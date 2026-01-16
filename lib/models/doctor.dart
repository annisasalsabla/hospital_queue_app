class Doctor {
  final int id;
  final String name;
  final String specialty;
  final String poly;
  final String? phone;
  final String? email;
  final DateTime createdAt;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.poly,
    this.phone,
    this.email,
    required this.createdAt,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'] as int,
      name: json['name'] ?? '',
      specialty: json['specialty'] ?? '',
      poly: json['poly'] ?? '',
      phone: json['phone'],
      email: json['email'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'specialty': specialty,
      'poly': poly,
      'phone': phone,
      'email': email,
    };
  }
}