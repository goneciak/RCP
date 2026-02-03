import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/employee.dart';
import '../services/api_service.dart';

class EmployeeProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Employee> _employees = [];
  Employee? _selectedEmployee;
  bool _isLoading = false;
  String? _error;
  int _totalCount = 0;

  List<Employee> get employees => _employees;
  Employee? get selectedEmployee => _selectedEmployee;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalCount => _totalCount;

  // Fetch all employees (for admins)
  Future<void> fetchEmployees({
    int limit = 100,
    int offset = 0,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/employee',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        _employees = (data['employees'] as List)
            .map((e) => Employee.fromJson(e))
            .toList();
        _totalCount = data['count'] as int;
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania pracowników';
      _employees = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _employees = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch single employee by ID
  Future<void> fetchEmployee(String employeeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/employee/$employeeId');

      if (response.statusCode == 200) {
        _selectedEmployee = Employee.fromJson(response.data);
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania pracownika';
      _selectedEmployee = null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _selectedEmployee = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create new employee
  Future<bool> createEmployee({
    required String firstName,
    required String lastName,
    String? middleName,
    Map<String, dynamic>? metadata,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/employee', data: {
        'firstName': firstName,
        'lastName': lastName,
        if (middleName != null) 'middleName': middleName,
        if (metadata != null) 'metadata': metadata,
      });

      if (response.statusCode == 201) {
        // Refresh employees list
        await fetchEmployees();
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd tworzenia pracownika';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update employee
  Future<bool> updateEmployee(
    String employeeId, {
    String? firstName,
    String? lastName,
    String? middleName,
    Map<String, dynamic>? metadata,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.patch('/employee/$employeeId', data: {
        if (firstName != null) 'firstName': firstName,
        if (lastName != null) 'lastName': lastName,
        if (middleName != null) 'middleName': middleName,
        if (metadata != null) 'metadata': metadata,
      });

      if (response.statusCode == 200) {
        // Refresh employee data
        await fetchEmployee(employeeId);
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd aktualizacji pracownika';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete employee
  Future<bool> deleteEmployee(String employeeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('/employee/$employeeId');

      if (response.statusCode == 200) {
        // Refresh employees list
        await fetchEmployees();
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd usuwania pracownika';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch logged-in employee profile
  Future<void> getMyEmployeeProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/employee/me');

      if (response.statusCode == 200) {
        _selectedEmployee = Employee.fromJson(response.data);
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd pobierania profilu';
      _selectedEmployee = null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _selectedEmployee = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelectedEmployee() {
    _selectedEmployee = null;
    notifyListeners();
  }
}
