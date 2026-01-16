class Admin {
  final String id;
  final String email;
  final String name;
  final String? role;
  final DateTime createdAt;

  Admin({
    required this.id,
    required this.email,
    required this.name,
    this.role,
    required this.createdAt,
  });

  factory Admin.fromJson(Map<String, dynamic> json) {
    return Admin(
      id: json['_id'] ?? json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      role: json['role'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'name': name,
      'password': '', // Will be set separately
    };
  }
}