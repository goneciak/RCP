class MonthlyNorm {
  final int requiredMonthlyHours;
  final int requiredMonthlyMinutes;
  final Map<int, DayNorm> days; // Day number -> DayNorm

  MonthlyNorm({
    required this.requiredMonthlyHours,
    required this.requiredMonthlyMinutes,
    required this.days,
  });

  factory MonthlyNorm.fromJson(Map<String, dynamic> json) {
    final daysData = json['days'] as Map<String, dynamic>;
    final Map<int, DayNorm> parsedDays = {};
    
    daysData.forEach((key, value) {
      final dayNumber = int.tryParse(key);
      if (dayNumber != null) {
        parsedDays[dayNumber] = DayNorm.fromJson(value as Map<String, dynamic>);
      }
    });

    return MonthlyNorm(
      requiredMonthlyHours: json['requiredMonthlyHours'] as int? ?? 0,
      requiredMonthlyMinutes: json['requiredMonthlyMinutes'] as int? ?? 0,
      days: parsedDays,
    );
  }

  String get totalRequiredTime {
    final totalMinutes = (requiredMonthlyHours * 60) + requiredMonthlyMinutes;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (minutes > 0) {
      return '${hours}h ${minutes}min';
    }
    return '${hours}h';
  }

  DayNorm? getDayNorm(int day) {
    return days[day];
  }
}

class DayNorm {
  final int day;
  final String type; // "Workday", "Weekend", "Holiday"
  final int requiredMinutes;
  final String requiredHours;
  final int leaveMinutes;
  final WorkdayAdjustment? adjustment;

  DayNorm({
    required this.day,
    required this.type,
    required this.requiredMinutes,
    required this.requiredHours,
    required this.leaveMinutes,
    this.adjustment,
  });

  factory DayNorm.fromJson(Map<String, dynamic> json) {
    return DayNorm(
      day: json['day'] as int,
      type: json['type'] as String? ?? 'Workday',
      requiredMinutes: json['requiredMinutes'] as int? ?? 0,
      requiredHours: json['requiredHours'] as String? ?? '0',
      leaveMinutes: json['leaveMinutes'] as int? ?? 0,
      adjustment: json['adjustment'] != null
          ? WorkdayAdjustment.fromJson(json['adjustment'] as Map<String, dynamic>)
          : null,
    );
  }

  bool get isWorkday => type == 'Workday';
  bool get isWeekend => type == 'Weekend';
  bool get isHoliday => type == 'Holiday';
  
  String get leaveHours {
    if (leaveMinutes == 0) return '0h';
    final hours = leaveMinutes ~/ 60;
    final minutes = leaveMinutes % 60;
    if (minutes > 0) {
      return '${hours}h ${minutes}min';
    }
    return '${hours}h';
  }
}

class WorkdayAdjustment {
  final String type; // "LATE_START", "EARLY_START", "EARLY_END", "LATE_END"
  final String time;

  WorkdayAdjustment({
    required this.type,
    required this.time,
  });

  factory WorkdayAdjustment.fromJson(Map<String, dynamic> json) {
    return WorkdayAdjustment(
      type: json['type'] as String,
      time: json['time'] as String,
    );
  }
}
