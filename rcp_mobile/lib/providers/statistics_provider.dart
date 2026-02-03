import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/system_statistics.dart';
import '../services/api_service.dart';

class StatisticsProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  SystemStatistics? _summary;
  AttendanceChartData? _chartData;
  bool _isLoading = false;
  String? _error;

  SystemStatistics? get summary => _summary;
  AttendanceChartData? get chartData => _chartData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get summary statistics
  Future<void> getSummary() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/statistics/summary');

      if (response.statusCode == 200) {
        _summary = SystemStatistics.fromJson(response.data);
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania statystyk';
      _summary = null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _summary = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get attendance chart data
  Future<void> getAttendanceChartData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/statistics/attendance-chart-data');

      if (response.statusCode == 200) {
        _chartData = AttendanceChartData.fromJson(response.data);
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania danych wykresu';
      _chartData = null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _chartData = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load all statistics
  Future<void> loadAll() async {
    await getSummary();
    await getAttendanceChartData();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
