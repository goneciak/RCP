class WorkdayAdjustment {
  final String id;
  final DateTime date;
  final String time; // Format: "HH:mm"
  final String type; // "EARLY_START", "LATE_START", "EARLY_END", "LATE_END"
  final String? reason;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  WorkdayAdjustment({
    required this.id,
    required this.date,
    required this.time,
    required this.type,
    this.reason,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WorkdayAdjustment.fromJson(Map<String, dynamic> json) {
    return WorkdayAdjustment(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      time: json['time'] as String,
      type: json['type'] as String,
      reason: json['reason'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String().split('T')[0],
      'time': time,
      'type': type,
      if (reason != null) 'reason': reason,
      if (metadata != null) 'metadata': metadata,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String get typeDisplayName {
    switch (type) {
      case 'EARLY_START':
        return 'Wcześniejszy początek';
      case 'LATE_START':
        return 'Późniejszy początek';
      case 'EARLY_END':
        return 'Wcześniejszy koniec';
      case 'LATE_END':
        return 'Późniejszy koniec';
      default:
        return type;
    }
  }

  String get formattedDate {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  WorkdayAdjustment copyWith({
    String? id,
    DateTime? date,
    String? time,
    String? type,
    String? reason,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WorkdayAdjustment(
      id: id ?? this.id,
      date: date ?? this.date,
      time: time ?? this.time,
      type: type ?? this.type,
      reason: reason ?? this.reason,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
