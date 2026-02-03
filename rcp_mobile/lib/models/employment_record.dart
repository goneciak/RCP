import 'employment_type.dart';

class EmploymentRecord {
  final String id;
  final String employeeId;
  final EmploymentType employmentType;
  final DateTime startDate;
  final DateTime? endDate;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Optional employee details
  final String? employeeFirstName;
  final String? employeeLastName;

  EmploymentRecord({
    required this.id,
    required this.employeeId,
    required this.employmentType,
    required this.startDate,
    this.endDate,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
    this.employeeFirstName,
    this.employeeLastName,
  });

  factory EmploymentRecord.fromJson(Map<String, dynamic> json) {
    return EmploymentRecord(
      id: json['id'] as String,
      employeeId: json['employeeId'] as String? ?? json['employee']?['id'] as String,
      employmentType: EmploymentType.fromJson(json['employmentType'] as Map<String, dynamic>),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate'] as String) : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      employeeFirstName: json['employee']?['firstName'] as String?,
      employeeLastName: json['employee']?['lastName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employeeId': employeeId,
      'employmentType': employmentType.toJson(),
      'startDate': startDate.toIso8601String().split('T')[0],
      if (endDate != null) 'endDate': endDate!.toIso8601String().split('T')[0],
      if (metadata != null) 'metadata': metadata,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String get employeeName {
    if (employeeFirstName != null && employeeLastName != null) {
      return '$employeeFirstName $employeeLastName';
    }
    return 'Nieznany pracownik';
  }

  bool get isActive {
    final now = DateTime.now();
    return startDate.isBefore(now) && (endDate == null || endDate!.isAfter(now));
  }

  EmploymentRecord copyWith({
    String? id,
    String? employeeId,
    EmploymentType? employmentType,
    DateTime? startDate,
    DateTime? endDate,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? employeeFirstName,
    String? employeeLastName,
  }) {
    return EmploymentRecord(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employmentType: employmentType ?? this.employmentType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      employeeFirstName: employeeFirstName ?? this.employeeFirstName,
      employeeLastName: employeeLastName ?? this.employeeLastName,
    );
  }
}
