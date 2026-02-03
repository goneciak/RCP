import 'employee.dart';

class Card {
  final String id;
  final String key;
  final String employeeId;
  final String tenantId;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Opcjonalnie pełne dane pracownika jeśli są w odpowiedzi
  final Employee? employee;

  Card({
    required this.id,
    required this.key,
    required this.employeeId,
    required this.tenantId,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
    this.employee,
  });

  factory Card.fromJson(Map<String, dynamic> json) {
    return Card(
      id: json['id'] as String? ?? '',
      key: json['key'] as String? ?? '',
      employeeId: json['employeeId'] as String? ?? '',
      tenantId: json['tenantId'] as String? ?? '',
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: json['createdAt'] != null && json['createdAt'] is String
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null && json['updatedAt'] is String
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
      employee: json['employee'] != null && json['employee'] is Map
          ? Employee.fromJson(json['employee'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'key': key,
      'employeeId': employeeId,
      'tenantId': tenantId,
      if (metadata != null) 'metadata': metadata,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String get employeeName {
    if (employee != null) {
      return employee!.fullName;
    }
    return 'Nieznany pracownik';
  }
}
