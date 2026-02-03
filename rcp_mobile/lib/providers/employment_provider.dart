import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/employment_type.dart';
import '../models/employment_record.dart';
import '../models/preferred_working_hours.dart';
import '../services/api_service.dart';

class EmploymentProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<EmploymentType> _employmentTypes = [];
  List<EmploymentRecord> _employmentRecords = [];
  List<PreferredWorkingHours> _preferredHours = [];
  EmploymentType? _selectedEmploymentType;
  bool _isLoading = false;
  String? _error;
  int _totalCount = 0;

  List<EmploymentType> get employmentTypes => _employmentTypes;
  List<EmploymentRecord> get employmentRecords => _employmentRecords;
  List<PreferredWorkingHours> get preferredHours => _preferredHours;
  EmploymentType? get selectedEmploymentType => _selectedEmploymentType;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalCount => _totalCount;

  // ==================== EMPLOYMENT TYPES ====================

  // Create new employment type
  Future<bool> createEmploymentType({
    required String name,
    required double workingHours,
    required int breakTimeMinutes,
    Map<String, dynamic>? metadata,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/employment/employment-type', data: {
        'name': name,
        'workingHours': workingHours,
        'breakTimeMinutes': breakTimeMinutes,
        if (metadata != null) 'metadata': metadata,
      });

      if (response.statusCode == 201) {
        // Refresh employment types list
        await getEmploymentTypes();
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd tworzenia typu zatrudnienia';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get all employment types
  Future<void> getEmploymentTypes({
    int limit = 100,
    int offset = 0,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/employment/employment-types',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        _employmentTypes = (data['employmentTypes'] as List)
            .map((e) => EmploymentType.fromJson(e))
            .toList();
        _totalCount = data['count'] as int;
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania typów zatrudnienia';
      _employmentTypes = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _employmentTypes = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get employment type by ID
  Future<void> getEmploymentTypeById(String employmentTypeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/employment/employment-types/$employmentTypeId',
      );

      if (response.statusCode == 200) {
        _selectedEmploymentType = EmploymentType.fromJson(response.data);
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania typu zatrudnienia';
      _selectedEmploymentType = null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _selectedEmploymentType = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==================== EMPLOYMENT RECORDS ====================

  // Assign employment to employee
  Future<bool> assignEmployment({
    required String employeeId,
    required String employmentTypeId,
    required DateTime startDate,
    DateTime? endDate,
    Map<String, dynamic>? metadata,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/employment/assign-employment', data: {
        'employeeId': employeeId,
        'employmentTypeId': employmentTypeId,
        'startDate': startDate.toIso8601String().split('T')[0],
        if (endDate != null) 'endDate': endDate.toIso8601String().split('T')[0],
        if (metadata != null) 'metadata': metadata,
      });

      if (response.statusCode == 201) {
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd przypisywania zatrudnienia';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get employee employment records
  Future<void> getEmployeeEmployment(String employeeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/employment/employee-employment/$employeeId',
      );

      if (response.statusCode == 200) {
        // Response can be a single object or array
        if (response.data is List) {
          _employmentRecords = (response.data as List)
              .map((e) => EmploymentRecord.fromJson(e))
              .toList();
        } else {
          _employmentRecords = [EmploymentRecord.fromJson(response.data)];
        }
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania historii zatrudnienia';
      _employmentRecords = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _employmentRecords = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get active employment for employee
  EmploymentRecord? getActiveEmployment(String employeeId) {
    final employeeRecords = _employmentRecords
        .where((record) => record.employeeId == employeeId)
        .toList();
    
    for (var record in employeeRecords) {
      if (record.isActive) {
        return record;
      }
    }
    return null;
  }

  // ==================== PREFERRED WORKING HOURS ====================

  // Set preferred working hours
  Future<bool> setPreferredWorkingHours({
    required String employeeId,
    required String startTime,
    required DateTime startDate,
    DateTime? endDate,
    Map<String, dynamic>? metadata,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/employment/preferred-working-hours', data: {
        'employeeId': employeeId,
        'startTime': startTime,
        'startDate': startDate.toIso8601String().split('T')[0],
        if (endDate != null) 'endDate': endDate.toIso8601String().split('T')[0],
        if (metadata != null) 'metadata': metadata,
      });

      if (response.statusCode == 201) {
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd ustawiania preferowanych godzin';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get preferred working hours for employee
  Future<void> getPreferredWorkingHours(String employeeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/employment/preferred-working-hours/$employeeId',
      );

      if (response.statusCode == 200) {
        // Response can be a single object or array
        if (response.data is List) {
          _preferredHours = (response.data as List)
              .map((e) => PreferredWorkingHours.fromJson(e))
              .toList();
        } else {
          _preferredHours = [PreferredWorkingHours.fromJson(response.data)];
        }
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania preferowanych godzin';
      _preferredHours = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _preferredHours = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get active preferred hours for employee
  PreferredWorkingHours? getActivePreferredHours(String employeeId) {
    final employeeHours = _preferredHours
        .where((hours) => hours.employeeId == employeeId)
        .toList();
    
    for (var hours in employeeHours) {
      if (hours.isActive) {
        return hours;
      }
    }
    return null;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelectedEmploymentType() {
    _selectedEmploymentType = null;
    notifyListeners();
  }
}
