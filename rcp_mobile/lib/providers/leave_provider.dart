import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/leave.dart';
import '../services/api_service.dart';

class LeaveProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Leave> _leaves = [];
  Leave? _selectedLeave;
  RemainingLeave? _remainingLeave;
  bool _isLoading = false;
  String? _error;

  List<Leave> get leaves => _leaves;
  Leave? get selectedLeave => _selectedLeave;
  RemainingLeave? get remainingLeave => _remainingLeave;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Add a leave record
  Future<bool> addLeave({
    required String employeeId,
    required DateTime date,
    required double hours,
    Map<String, dynamic>? metadata,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/leave', data: {
        'employeeId': employeeId,
        'date': date.toIso8601String().split('T')[0],
        'hours': hours,
        if (metadata != null) 'metadata': metadata,
      });

      if (response.statusCode == 201) {
        // Refresh leaves list
        await getLeaves();
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd dodawania urlopu';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get all leaves
  Future<void> getLeaves() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/leave');

      if (response.statusCode == 200) {
        _leaves = (response.data as List)
            .map((l) => Leave.fromJson(l))
            .toList();
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania urlopów';
      _leaves = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _leaves = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get remaining leave hours for an employee
  Future<void> getRemainingLeave(String employeeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/leave/remaining/$employeeId');

      if (response.statusCode == 200) {
        _remainingLeave = RemainingLeave.fromJson(response.data);
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania bilansu urlopów';
      _remainingLeave = null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _remainingLeave = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get leave by ID
  Future<void> getLeaveById(String leaveId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/leave/$leaveId');

      if (response.statusCode == 200) {
        _selectedLeave = Leave.fromJson(response.data);
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania szczegółów urlopu';
      _selectedLeave = null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _selectedLeave = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Remove a leave record
  Future<bool> removeLeave(String leaveId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('/leave/$leaveId');

      if (response.statusCode == 200) {
        // Refresh leaves list
        await getLeaves();
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd usuwania urlopu';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update a leave record
  Future<bool> updateLeave(
    String leaveId, {
    DateTime? date,
    double? hours,
    Map<String, dynamic>? metadata,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.patch('/leave/$leaveId', data: {
        if (date != null) 'date': date.toIso8601String().split('T')[0],
        if (hours != null) 'hours': hours,
        if (metadata != null) 'metadata': metadata,
      });

      if (response.statusCode == 200) {
        // Refresh leaves list
        await getLeaves();
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd aktualizacji urlopu';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get leaves for specific employee
  List<Leave> getLeavesForEmployee(String employeeId) {
    return _leaves.where((leave) => leave.employeeId == employeeId).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelectedLeave() {
    _selectedLeave = null;
    notifyListeners();
  }
}
