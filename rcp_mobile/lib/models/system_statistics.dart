class SystemStatistics {
  final int employeeCount;
  final int attendanceCount;
  final int activeCardsCount;
  final int daysWithAttendance;

  SystemStatistics({
    required this.employeeCount,
    required this.attendanceCount,
    required this.activeCardsCount,
    required this.daysWithAttendance,
  });

  factory SystemStatistics.fromJson(Map<String, dynamic> json) {
    return SystemStatistics(
      employeeCount: json['employeeCount'] as int? ?? 0,
      attendanceCount: json['attendanceCount'] as int? ?? 0,
      activeCardsCount: json['activeCardsCount'] as int? ?? 0,
      daysWithAttendance: json['daysWithAttendance'] as int? ?? 0,
    );
  }
}

class AttendanceChartData {
  final List<String> labels;
  final List<int> data;

  AttendanceChartData({
    required this.labels,
    required this.data,
  });

  factory AttendanceChartData.fromJson(Map<String, dynamic> json) {
    return AttendanceChartData(
      labels: (json['labels'] as List).map((e) => e.toString()).toList(),
      data: (json['data'] as List).map((e) => e as int).toList(),
    );
  }

  bool get hasData => data.isNotEmpty;
  int get maxValue => data.isEmpty ? 0 : data.reduce((a, b) => a > b ? a : b);
  double get average => data.isEmpty ? 0 : data.reduce((a, b) => a + b) / data.length;
}
