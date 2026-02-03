import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/holiday.dart';
import '../services/api_service.dart';

class HolidayProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Holiday> _holidays = [];
  bool _isLoading = false;
  String? _error;

  List<Holiday> get holidays => _holidays;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get holidays for a specific year
  Future<void> getHolidays(int year) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/holiday/$year');

      if (response.statusCode == 200) {
        _holidays = (response.data as List)
            .map((h) => Holiday.fromJson(h))
            .toList();
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania świąt';
      _holidays = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _holidays = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new holiday
  Future<bool> addHoliday({
    required String name,
    required DateTime date,
    required bool isFixed,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/holiday/add', data: {
        'name': name,
        'date': date.toIso8601String().split('T')[0],
        'isFixed': isFixed,
      });

      if (response.statusCode == 201) {
        // Refresh holidays list for the year
        await getHolidays(date.year);
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd dodawania święta';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete a holiday
  Future<bool> deleteHoliday(String id, int year) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('/holiday/$id');

      if (response.statusCode == 200) {
        // Refresh holidays list
        await getHolidays(year);
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd usuwania święta';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Check if a date is a holiday
  bool isHoliday(DateTime date) {
    return _holidays.any((holiday) =>
        holiday.date.year == date.year &&
        holiday.date.month == date.month &&
        holiday.date.day == date.day);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
