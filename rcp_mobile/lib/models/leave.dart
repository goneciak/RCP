class Leave {
  final String id;
  final String employeeId;
  final DateTime date;
  final double hours;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Optional employee details (when populated from API)
  final String? employeeFirstName;
  final String? employeeLastName;

  Leave({
    required this.id,
    required this.employeeId,
    required this.date,
    required this.hours,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
    this.employeeFirstName,
    this.employeeLastName,
  });

  factory Leave.fromJson(Map<String, dynamic> json) {
    return Leave(
      id: json['id'] as String,
      employeeId: json['employeeId'] as String? ?? json['employee']?['id'] as String,
      date: DateTime.parse(json['date'] as String),
      hours: (json['hours'] as num).toDouble(),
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
      'date': date.toIso8601String().split('T')[0], // Format as YYYY-MM-DD
      'hours': hours,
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

  Leave copyWith({
    String? id,
    String? employeeId,
    DateTime? date,
    double? hours,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? employeeFirstName,
    String? employeeLastName,
  }) {
    return Leave(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      date: date ?? this.date,
      hours: hours ?? this.hours,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      employeeFirstName: employeeFirstName ?? this.employeeFirstName,
      employeeLastName: employeeLastName ?? this.employeeLastName,
    );
  }
}

class RemainingLeave {
  final double usedHours;
  final double remainingHours;

  RemainingLeave({
    required this.usedHours,
    required this.remainingHours,
  });

  factory RemainingLeave.fromJson(Map<String, dynamic> json) {
    return RemainingLeave(
      usedHours: (json['usedHours'] as num).toDouble(),
      remainingHours: (json['remainingHours'] as num).toDouble(),
    );
  }

  double get totalHours => usedHours + remainingHours;
  double get usedPercentage => totalHours > 0 ? (usedHours / totalHours) * 100 : 0;
}
