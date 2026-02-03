class PreferredWorkingHours {
  final String id;
  final String employeeId;
  final String startTime; // Format: "HH:mm"
  final DateTime startDate;
  final DateTime? endDate;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Optional employee details
  final String? employeeFirstName;
  final String? employeeLastName;

  PreferredWorkingHours({
    required this.id,
    required this.employeeId,
    required this.startTime,
    required this.startDate,
    this.endDate,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
    this.employeeFirstName,
    this.employeeLastName,
  });

  factory PreferredWorkingHours.fromJson(Map<String, dynamic> json) {
    return PreferredWorkingHours(
      id: json['id'] as String,
      employeeId: json['employeeId'] as String? ?? json['employee']?['id'] as String,
      startTime: json['startTime'] as String,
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
      'startTime': startTime,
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

  PreferredWorkingHours copyWith({
    String? id,
    String? employeeId,
    String? startTime,
    DateTime? startDate,
    DateTime? endDate,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? employeeFirstName,
    String? employeeLastName,
  }) {
    return PreferredWorkingHours(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      startTime: startTime ?? this.startTime,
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
