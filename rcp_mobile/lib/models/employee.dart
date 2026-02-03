import 'leave.dart';

class Employee {
  final String id;
  final String firstName;
  final String? middleName;
  final String lastName;
  final String tenantId;
  final Map<String, dynamic>? metadata;
  final List<EmployeeCard>? cards;
  final List<EmploymentRecord>? employmentRecords;
  final List<PreferredWorkingHours>? preferredWorkingHours;
  final List<Leave>? leaves;
  final DateTime createdAt;
  final DateTime updatedAt;

  Employee({
    required this.id,
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.tenantId,
    this.metadata,
    this.cards,
    this.employmentRecords,
    this.preferredWorkingHours,
    this.leaves,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      middleName: json['middleName'] as String?,
      lastName: json['lastName'] as String? ?? '',
      tenantId: json['tenantId'] as String? ?? '',
      metadata: json['metadata'] as Map<String, dynamic>?,
      cards: json['cards'] != null
          ? (json['cards'] as List).map((c) => EmployeeCard.fromJson(c)).toList()
          : null,
      employmentRecords: json['employmentRecords'] != null
          ? (json['employmentRecords'] as List)
              .map((e) => EmploymentRecord.fromJson(e))
              .toList()
          : null,
      preferredWorkingHours: json['preferredWorkingHours'] != null
          ? (json['preferredWorkingHours'] as List)
              .map((p) => PreferredWorkingHours.fromJson(p))
              .toList()
          : null,
      leaves: json['leaves'] != null
          ? (json['leaves'] as List).map((l) => Leave.fromJson(l)).toList()
          : null,
      createdAt: json['createdAt'] != null && json['createdAt'] is String
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null && json['updatedAt'] is String
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  String get fullName => middleName != null
      ? '$firstName $middleName $lastName'
      : '$firstName $lastName';

  EmploymentRecord? get currentEmployment {
    if (employmentRecords == null || employmentRecords!.isEmpty) return null;
    
    final now = DateTime.now();
    return employmentRecords!.firstWhere(
      (record) =>
          record.startDate.isBefore(now) &&
          (record.endDate == null || record.endDate!.isAfter(now)),
      orElse: () => employmentRecords!.first,
    );
  }
}

class EmployeeCard {
  final String id;
  final String key;
  final String employeeId;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  EmployeeCard({
    required this.id,
    required this.key,
    required this.employeeId,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EmployeeCard.fromJson(Map<String, dynamic> json) {
    return EmployeeCard(
      id: json['id'] as String? ?? '',
      key: json['key'] as String? ?? '',
      employeeId: json['employeeId'] as String? ?? '',
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: json['createdAt'] != null && json['createdAt'] is String
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null && json['updatedAt'] is String
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }
}

class EmploymentRecord {
  final String id;
  final String employeeId;
  final String employmentTypeId;
  final DateTime startDate;
  final DateTime? endDate;
  final Map<String, dynamic>? metadata;
  final EmploymentType? employmentType;

  EmploymentRecord({
    required this.id,
    required this.employeeId,
    required this.employmentTypeId,
    required this.startDate,
    this.endDate,
    this.metadata,
    this.employmentType,
  });

  factory EmploymentRecord.fromJson(Map<String, dynamic> json) {
    return EmploymentRecord(
      id: json['id'] as String? ?? '',
      employeeId: json['employeeId'] as String? ?? '',
      employmentTypeId: json['employmentTypeId'] as String? ?? '',
      startDate: json['startDate'] != null && json['startDate'] is String
          ? DateTime.parse(json['startDate'] as String)
          : DateTime.now(),
      endDate: json['endDate'] != null && json['endDate'] is String
          ? DateTime.parse(json['endDate'] as String)
          : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
      employmentType: json['employmentType'] != null && json['employmentType'] is Map
          ? EmploymentType.fromJson(json['employmentType'] as Map<String, dynamic>)
          : null,
    );
  }
}

class EmploymentType {
  final String id;
  final String name;
  final double workingHours;
  final Map<String, dynamic>? metadata;

  EmploymentType({
    required this.id,
    required this.name,
    required this.workingHours,
    this.metadata,
  });

  factory EmploymentType.fromJson(Map<String, dynamic> json) {
    return EmploymentType(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      workingHours: (json['workingHours'] as num?)?.toDouble() ?? 8.0,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }
}

class PreferredWorkingHours {
  final String id;
  final String employeeId;
  final DateTime startDate;
  final DateTime? endDate;
  final String startTime;
  final Map<String, dynamic>? metadata;

  PreferredWorkingHours({
    required this.id,
    required this.employeeId,
    required this.startDate,
    this.endDate,
    required this.startTime,
    this.metadata,
  });

  factory PreferredWorkingHours.fromJson(Map<String, dynamic> json) {
    return PreferredWorkingHours(
      id: json['id'] as String? ?? '',
      employeeId: json['employeeId'] as String? ?? '',
      startDate: json['startDate'] != null && json['startDate'] is String
          ? DateTime.parse(json['startDate'] as String)
          : DateTime.now(),
      endDate: json['endDate'] != null && json['endDate'] is String
          ? DateTime.parse(json['endDate'] as String)
          : null,
      startTime: json['startTime'] as String? ?? '08:00',
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }
}
