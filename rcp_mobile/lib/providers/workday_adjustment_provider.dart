import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/workday_adjustment.dart';
import '../services/api_service.dart';

class WorkdayAdjustmentProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<WorkdayAdjustment> _adjustments = [];
  WorkdayAdjustment? _selectedAdjustment;
  bool _isLoading = false;
  String? _error;
  int _totalCount = 0;

  List<WorkdayAdjustment> get adjustments => _adjustments;
  WorkdayAdjustment? get selectedAdjustment => _selectedAdjustment;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalCount => _totalCount;

  // Get all adjustments
  Future<void> getAll({
    int limit = 100,
    int offset = 0,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/workday-adjustment',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        _adjustments = (data['adjustments'] as List)
            .map((a) => WorkdayAdjustment.fromJson(a))
            .toList();
        _totalCount = data['count'] as int;
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania korekt';
      _adjustments = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _adjustments = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create a new adjustment
  Future<bool> create({
    required DateTime date,
    required String time,
    required String type,
    String? reason,
    Map<String, dynamic>? metadata,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/workday-adjustment', data: {
        'date': date.toIso8601String().split('T')[0],
        'time': time,
        'type': type,
        if (reason != null) 'reason': reason,
        if (metadata != null) 'metadata': metadata,
      });

      if (response.statusCode == 201) {
        // Refresh adjustments list
        await getAll();
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd tworzenia korekty';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get adjustments by month
  Future<void> getByMonth(int year, int month) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/workday-adjustment/$year/$month');

      if (response.statusCode == 200) {
        _adjustments = (response.data as List)
            .map((a) => WorkdayAdjustment.fromJson(a))
            .toList();
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania korekt';
      _adjustments = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _adjustments = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get adjustment by ID
  Future<void> getById(String adjustmentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/workday-adjustment/$adjustmentId');

      if (response.statusCode == 200) {
        _selectedAdjustment = WorkdayAdjustment.fromJson(response.data);
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania korekty';
      _selectedAdjustment = null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _selectedAdjustment = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete adjustment
  Future<bool> delete(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('/workday-adjustment/$id');

      if (response.statusCode == 200) {
        // Refresh adjustments list
        await getAll();
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd usuwania korekty';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelectedAdjustment() {
    _selectedAdjustment = null;
    notifyListeners();
  }
}
