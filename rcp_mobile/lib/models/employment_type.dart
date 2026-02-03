class EmploymentType {
  final String id;
  final String name;
  final double workingHours;
  final int breakTimeMinutes;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  EmploymentType({
    required this.id,
    required this.name,
    required this.workingHours,
    required this.breakTimeMinutes,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EmploymentType.fromJson(Map<String, dynamic> json) {
    return EmploymentType(
      id: json['id'] as String,
      name: json['name'] as String,
      workingHours: (json['workingHours'] as num).toDouble(),
      breakTimeMinutes: json['breakTimeMinutes'] as int,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'workingHours': workingHours,
      'breakTimeMinutes': breakTimeMinutes,
      if (metadata != null) 'metadata': metadata,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String get breakTimeFormatted {
    final hours = breakTimeMinutes ~/ 60;
    final minutes = breakTimeMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}min';
    }
    return '${minutes}min';
  }

  EmploymentType copyWith({
    String? id,
    String? name,
    double? workingHours,
    int? breakTimeMinutes,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EmploymentType(
      id: id ?? this.id,
      name: name ?? this.name,
      workingHours: workingHours ?? this.workingHours,
      breakTimeMinutes: breakTimeMinutes ?? this.breakTimeMinutes,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
