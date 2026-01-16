class Poly {
  final int id;
  final String name;
  final String? description;
  final DateTime createdAt;

  Poly({
    required this.id,
    required this.name,
    this.description,
    required this.createdAt,
  });

  factory Poly.fromJson(Map<String, dynamic> json) {
    return Poly(
      id: json['id'] as int,
      name: json['name'] ?? '',
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description ?? '',
    };
  }
}