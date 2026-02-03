class DailyNorm {
  final int requiredMinutes;
  final int requiredHours;
  final String adjustedStartTime;
  final String adjustedEndTime;
  final bool isHoliday;
  final bool isWeekend;
  final int totalLeaveMinutes;

  DailyNorm({
    required this.requiredMinutes,
    required this.requiredHours,
    required this.adjustedStartTime,
    required this.adjustedEndTime,
    required this.isHoliday,
    required this.isWeekend,
    required this.totalLeaveMinutes,
  });

  factory DailyNorm.fromJson(Map<String, dynamic> json) {
    return DailyNorm(
      requiredMinutes: json['requiredMinutes'] as int? ?? 0,
      requiredHours: json['requiredHours'] as int? ?? 0,
      adjustedStartTime: json['adjustedStartTime'] as String? ?? '08:00',
      adjustedEndTime: json['adjustedEndTime'] as String? ?? '16:00',
      isHoliday: json['isHoliday'] as bool? ?? false,
      isWeekend: json['isWeekend'] as bool? ?? false,
      totalLeaveMinutes: json['totalLeaveMinutes'] as int? ?? 0,
    );
  }

  String get totalRequiredTime {
    final hours = requiredHours;
    final minutes = requiredMinutes % 60;
    if (minutes > 0) {
      return '${hours}h ${minutes}min';
    }
    return '${hours}h';
  }

  String get leaveTime {
    if (totalLeaveMinutes == 0) return '0h';
    final hours = totalLeaveMinutes ~/ 60;
    final minutes = totalLeaveMinutes % 60;
    if (minutes > 0) {
      return '${hours}h ${minutes}min';
    }
    return '${hours}h';
  }

  bool get isWorkday => !isHoliday && !isWeekend;
}

class WorkHours {
  final String? entry;
  final String? exit;
  final int hoursWorked;
  final int minutesWorked;
  final int shortBreakMinutes;
  final int missingMinutes;
  final String? projectedExitTime;
  final String normStatus;
  final String normMessage;
  final String adjustedEndTime;

  WorkHours({
    this.entry,
    this.exit,
    required this.hoursWorked,
    required this.minutesWorked,
    required this.shortBreakMinutes,
    required this.missingMinutes,
    this.projectedExitTime,
    required this.normStatus,
    required this.normMessage,
    required this.adjustedEndTime,
  });

  factory WorkHours.fromJson(Map<String, dynamic> json) {
    return WorkHours(
      entry: json['entry'] as String?,
      exit: json['exit'] as String?,
      hoursWorked: json['hoursWorked'] as int? ?? 0,
      minutesWorked: json['minutesWorked'] as int? ?? 0,
      shortBreakMinutes: json['shortBreakMinutes'] as int? ?? 0,
      missingMinutes: json['missingMinutes'] as int? ?? 0,
      projectedExitTime: json['projectedExitTime'] as String?,
      normStatus: json['normStatus'] as String? ?? '',
      normMessage: json['normMessage'] as String? ?? '',
      adjustedEndTime: json['adjustedEndTime'] as String? ?? '',
    );
  }

  String get totalWorkedTime {
    if (minutesWorked > 0) {
      return '${hoursWorked}h ${minutesWorked}min';
    }
    return '${hoursWorked}h';
  }

  bool get hasStarted => entry != null;
  bool get hasEnded => exit != null;
  bool get normFulfilled => missingMinutes == 0;
}
