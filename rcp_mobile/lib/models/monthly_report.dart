class MonthlyReport {
  final List<DayReport> reportData;
  final int totalWorkedHours;
  final int totalWorkedMinutes;
  final int requiredMonthlyHours;
  final int requiredMonthlyMinutes;
  final int totalDeficitHours;
  final int totalDeficitMinutes;
  final int overtimeWeekdaysHours;
  final int overtimeWeekdaysMinutes;
  final int overtimeSaturdaysHours;
  final int overtimeSaturdaysMinutes;
  final int finalOvertimeHours;
  final int finalOvertimeMinutes;
  final int missingNormHours;
  final int missingNormMinutes;
  final int totalLeaveHours;
  final int totalLeaveMinutes;

  MonthlyReport({
    required this.reportData,
    required this.totalWorkedHours,
    required this.totalWorkedMinutes,
    required this.requiredMonthlyHours,
    required this.requiredMonthlyMinutes,
    required this.totalDeficitHours,
    required this.totalDeficitMinutes,
    required this.overtimeWeekdaysHours,
    required this.overtimeWeekdaysMinutes,
    required this.overtimeSaturdaysHours,
    required this.overtimeSaturdaysMinutes,
    required this.finalOvertimeHours,
    required this.finalOvertimeMinutes,
    required this.missingNormHours,
    required this.missingNormMinutes,
    required this.totalLeaveHours,
    required this.totalLeaveMinutes,
  });

  factory MonthlyReport.fromJson(Map<String, dynamic> json) {
    return MonthlyReport(
      reportData: (json['reportData'] as List)
          .map((d) => DayReport.fromJson(d))
          .toList(),
      totalWorkedHours: json['totalWorkedHours'] as int,
      totalWorkedMinutes: json['totalWorkedMinutes'] as int,
      requiredMonthlyHours: json['requiredMonthlyHours'] as int,
      requiredMonthlyMinutes: json['requiredMonthlyMinutes'] as int,
      totalDeficitHours: json['totalDeficitHours'] as int,
      totalDeficitMinutes: json['totalDeficitMinutes'] as int,
      overtimeWeekdaysHours: json['overtimeWeekdaysHours'] as int,
      overtimeWeekdaysMinutes: json['overtimeWeekdaysMinutes'] as int,
      overtimeSaturdaysHours: json['overtimeSaturdaysHours'] as int,
      overtimeSaturdaysMinutes: json['overtimeSaturdaysMinutes'] as int,
      finalOvertimeHours: json['finalOvertimeHours'] as int,
      finalOvertimeMinutes: json['finalOvertimeMinutes'] as int,
      missingNormHours: json['missingNormHours'] as int,
      missingNormMinutes: json['missingNormMinutes'] as int,
      totalLeaveHours: json['totalLeaveHours'] as int,
      totalLeaveMinutes: json['totalLeaveMinutes'] as int,
    );
  }

  String get totalWorkedFormatted =>
      '${totalWorkedHours}h ${totalWorkedMinutes}m';
  String get requiredFormatted =>
      '${requiredMonthlyHours}h ${requiredMonthlyMinutes}m';
  String get overtimeFormatted =>
      '${finalOvertimeHours}h ${finalOvertimeMinutes}m';
  String get deficitFormatted =>
      '${totalDeficitHours}h ${totalDeficitMinutes}m';
}

class DayReport {
  final String date;
  final String type;
  final int requiredHours;
  final int requiredMinutes;
  final int workedHours;
  final int workedMinutes;
  final String shortBreakTime;
  final String? startTime;
  final String? endTime;
  final int leaveHours;
  final int leaveMinutes;

  DayReport({
    required this.date,
    required this.type,
    required this.requiredHours,
    required this.requiredMinutes,
    required this.workedHours,
    required this.workedMinutes,
    required this.shortBreakTime,
    this.startTime,
    this.endTime,
    required this.leaveHours,
    required this.leaveMinutes,
  });

  factory DayReport.fromJson(Map<String, dynamic> json) {
    return DayReport(
      date: json['date'] as String,
      type: json['type'] as String,
      requiredHours: json['requiredHours'] as int,
      requiredMinutes: json['requiredMinutes'] as int,
      workedHours: json['workedHours'] as int,
      workedMinutes: json['workedMinutes'] as int,
      shortBreakTime: json['shortBreakTime'] as String,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
      leaveHours: json['leaveHours'] as int,
      leaveMinutes: json['leaveMinutes'] as int,
    );
  }

  String get workedFormatted => '${workedHours}h ${workedMinutes}m';
  String get requiredFormatted => '${requiredHours}h ${requiredMinutes}m';

  bool get isWeekend => type.contains('Weekend') || type.contains('Sobota') || type.contains('Niedziela');
  bool get isHoliday => type.contains('Holiday') || type.contains('Święto');
  bool get isWorkday => !isWeekend && !isHoliday;
}
