import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/attendance.dart';
import '../models/monthly_report.dart';
import '../models/daily_norm.dart';
import '../models/monthly_norm.dart';
import '../services/api_service.dart';

class AttendanceProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Attendance> _attendances = [];
  MonthlyReport? _currentMonthReport;
  WorkHours? _workHours;
  DailyNorm? _dailyNorm;
  MonthlyNorm? _monthlyNorm;
  List<Map<String, dynamic>> _unregisteredReads = [];
  bool _isLoading = false;
  String? _error;

  List<Attendance> get attendances => _attendances;
  MonthlyReport? get currentMonthReport => _currentMonthReport;
  WorkHours? get workHours => _workHours;
  DailyNorm? get dailyNorm => _dailyNorm;
  MonthlyNorm? get monthlyNorm => _monthlyNorm;
  List<Map<String, dynamic>> get unregisteredReads => _unregisteredReads;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch monthly attendances for an employee
  Future<void> fetchMonthlyAttendance(
    String employeeId,
    int year,
    int month,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/attendance/monthly/$employeeId/$year/$month',
      );

      if (response.statusCode == 200) {
        final data = response.data;
        _attendances = (data['attendances'] as List)
            .map((a) => Attendance.fromJson(a))
            .toList();
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania obecności';
      _attendances = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _attendances = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch monthly report for an employee
  Future<void> fetchMonthlyReport(
    String employeeId,
    int year,
    int month,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/attendance/monthly-report/$employeeId/$year/$month',
      );

      if (response.statusCode == 200) {
        _currentMonthReport = MonthlyReport.fromJson(response.data);
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania raportu';
      _currentMonthReport = null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _currentMonthReport = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch current month report (shortcut)
  Future<void> fetchCurrentMonthReport(String employeeId) async {
    final now = DateTime.now();
    await fetchMonthlyReport(employeeId, now.year, now.month);
  }

  // Download PDF report
  Future<String?> downloadPdfReport(
    String employeeId,
    int year,
    int month,
    String savePath,
  ) async {
    try {
      await _apiService.downloadFile(
        '/attendance/monthly-report/pdf/$employeeId/$year/$month',
        savePath,
      );
      return savePath;
    } catch (e) {
      _error = 'Błąd pobierania PDF: $e';
      notifyListeners();
      return null;
    }
  }

  // Download CSV report
  Future<String?> downloadCsvReport(
    String employeeId,
    int year,
    int month,
    String savePath,
  ) async {
    try {
      await _apiService.downloadFile(
        '/attendance/monthly-report/csv/$employeeId/$year/$month',
        savePath,
      );
      return savePath;
    } catch (e) {
      _error = 'Błąd pobierania CSV: $e';
      notifyListeners();
      return null;
    }
  }

  // Fetch my monthly report (for logged-in employee)
  Future<void> fetchMyMonthlyReport(int year, int month) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/attendance/self/monthly/$year/$month',
      );

      if (response.statusCode == 200) {
        final data = response.data;
        _attendances = (data['attendances'] as List)
            .map((a) => Attendance.fromJson(a))
            .toList();
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania obecności';
      _attendances = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _attendances = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get today's attendance for current employee
  Future<List<Attendance>> fetchTodayAttendance() async {
    final now = DateTime.now();
    await fetchMyMonthlyReport(now.year, now.month);
    
    // Filter for today only
    final today = DateTime(now.year, now.month, now.day);
    return _attendances.where((a) {
      final attendanceDate = DateTime(
        a.timestamp.year,
        a.timestamp.month,
        a.timestamp.day,
      );
      return attendanceDate.isAtSameMomentAs(today);
    }).toList();
  }

  // Get first and last entry for today
  Map<String, DateTime?> getTodayEntryExit() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    final todayAttendances = _attendances.where((a) {
      final attendanceDate = DateTime(
        a.timestamp.year,
        a.timestamp.month,
        a.timestamp.day,
      );
      return attendanceDate.isAtSameMomentAs(today);
    }).toList();

    if (todayAttendances.isEmpty) {
      return {'entry': null, 'exit': null};
    }

    todayAttendances.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    
    return {
      'entry': todayAttendances.first.timestamp,
      'exit': todayAttendances.length > 1 ? todayAttendances.last.timestamp : null,
    };
  }

  // Calculate today's worked time
  Duration? getTodayWorkedTime() {
    final times = getTodayEntryExit();
    if (times['entry'] == null) return null;
    
    final entry = times['entry']!;
    final exit = times['exit'] ?? DateTime.now();
    
    return exit.difference(entry);
  }

  // Get work hours for employee on specific date
  Future<void> getWorkHours(String employeeId, String date) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/attendance/work-hours/$employeeId/$date',
      );

      if (response.statusCode == 200) {
        _workHours = WorkHours.fromJson(response.data);
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania godzin pracy';
      _workHours = null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _workHours = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get daily norm for employee on specific date
  Future<void> getDailyNorm(String employeeId, String date) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/attendance/daily-norm/$employeeId/$date',
      );

      if (response.statusCode == 200) {
        _dailyNorm = DailyNorm.fromJson(response.data);
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania normy dziennej';
      _dailyNorm = null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _dailyNorm = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get monthly norm for employee
  Future<void> getMonthlyNorm(String employeeId, int year, int month) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/attendance/monthly-norm/$employeeId/$year/$month',
      );

      if (response.statusCode == 200) {
        _monthlyNorm = MonthlyNorm.fromJson(response.data);
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania normy miesięcznej';
      _monthlyNorm = null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _monthlyNorm = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get unregistered card reads
  Future<void> getUnregisteredCardReads() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/attendance/unregistered');

      if (response.statusCode == 200) {
        _unregisteredReads = (response.data as List)
            .map((item) => item as Map<String, dynamic>)
            .toList();
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania nieprzypisanych odczytów';
      _unregisteredReads = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _unregisteredReads = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get all attendance records for employee (paginated)
  Future<void> getAllAttendance(
    String employeeId, {
    int limit = 100,
    int offset = 0,
    String orderBy = 'timestamp',
    String sort = 'desc',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/attendance/$employeeId',
        queryParameters: {
          'limit': limit,
          'offset': offset,
          'orderBy': orderBy,
          'sort': sort,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        _attendances = (data['attendances'] as List)
            .map((a) => Attendance.fromJson(a))
            .toList();
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania obecności';
      _attendances = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _attendances = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
