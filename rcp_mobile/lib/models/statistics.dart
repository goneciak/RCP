class Statistics {
  final double totalHours;
  final int totalDays;
  final double averageHoursPerDay;
  final Map<String, double>? hoursByDay;

  Statistics({
    required this.totalHours,
    required this.totalDays,
    required this.averageHoursPerDay,
    this.hoursByDay,
  });

  factory Statistics.fromJson(Map<String, dynamic> json) {
    return Statistics(
      totalHours: (json['totalHours'] ?? 0).toDouble(),
      totalDays: json['totalDays'] ?? 0,
      averageHoursPerDay: (json['averageHoursPerDay'] ?? 0).toDouble(),
      hoursByDay: json['hoursByDay'] != null
          ? Map<String, double>.from(json['hoursByDay'].map(
              (key, value) => MapEntry(key, (value ?? 0).toDouble())))
          : null,
    );
  }
}
