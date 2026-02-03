class Tenant {
  final int id;
  final String name;
  final String? description;
  final bool isActive;

  Tenant({
    required this.id,
    required this.name,
    this.description,
    required this.isActive,
  });

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      isActive: json['isActive'] ?? true,
    );
  }
}
