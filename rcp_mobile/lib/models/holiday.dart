class Holiday {
  final String? id;
  final String name;
  final DateTime date;
  final bool isFixed;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Holiday({
    this.id,
    required this.name,
    required this.date,
    required this.isFixed,
    this.createdAt,
    this.updatedAt,
  });

  factory Holiday.fromJson(Map<String, dynamic> json) {
    return Holiday(
      id: json['id'] as String?,
      name: json['name'] as String,
      date: DateTime.parse(json['date'] as String),
      isFixed: json['isFixed'] as bool,
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'date': date.toIso8601String().split('T')[0],
      'isFixed': isFixed,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  String get formattedDate {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  Holiday copyWith({
    String? id,
    String? name,
    DateTime? date,
    bool? isFixed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Holiday(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      isFixed: isFixed ?? this.isFixed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
