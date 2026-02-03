import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/user.dart';
import '../models/employee.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  User? _user;
  Employee? _employee;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  Employee? get employee => _employee;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> init() async {
    // Check if user has valid session
    final isAuth = await _apiService.isAuthenticated();
    if (isAuth) {
      await fetchCurrentUser();
    }
  }

  // Map email domains to tenant IDs (from seed data)
  String? _getTenantIdFromEmail(String email) {
    final domain = email.split('@').last.toLowerCase();
    
    // Tenant mapping from seed data (domains are slugified company names)
    const tenantMap = {
      'demo-company.com': '3b87c9dc-6e14-4f66-9b1d-4d0715c13c0e',
      'demo.com': '3b87c9dc-6e14-4f66-9b1d-4d0715c13c0e', // Alternative
      'acme-sp-z-o-o-.com': '9f63d28f-b7a1-4a63-a7b9-0789dd05a6c3',
      'acme.com': '9f63d28f-b7a1-4a63-a7b9-0789dd05a6c3', // Alternative
      'beta-labs.com': '5f7e1d4e-3f24-4e90-9b1d-5e9f07e3af0c',
      'betalabs.io': '5f7e1d4e-3f24-4e90-9b1d-5e9f07e3af0c', // Alternative
    };
    
    // Return null for superadmin and example.com (they don't need tenant ID)
    if (domain == 'example.com') {
      return null;
    }
    
    return tenantMap[domain];
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Auto-detect tenant ID from email domain BEFORE login
      final detectedTenantId = _getTenantIdFromEmail(email);
      print('DEBUG LOGIN: Email=$email, Detected Tenant ID=$detectedTenantId');
      
      if (detectedTenantId != null) {
        // Temporarily set tenant ID so it's sent in the login request header
        await _apiService.saveTenantId(detectedTenantId);
        print('DEBUG LOGIN: Set tenant ID to: $detectedTenantId');
      } else {
        print('DEBUG LOGIN: No tenant ID needed (superadmin or unknown domain)');
      }

      print('DEBUG LOGIN: Sending login request to /auth/login');
      final response = await _apiService.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      print('DEBUG LOGIN: Response status=${response.statusCode}');
      if (response.statusCode == 200) {
        final data = response.data;
        _user = User.fromJson(data['user']);
        
        // Save tenant ID if user has one (will override the detected one if different)
        if (_user!.tenantId != null) {
          await _apiService.saveTenantId(_user!.tenantId);
        } else {
          // If user doesn't have tenant (SUPER_ADMIN), clear it
          await _apiService.saveTenantId(null);
        }

        // Fetch employee data if user has employeeId
        if (_user!.employeeId != null) {
          await fetchCurrentEmployee();
        }

        _error = null;
        notifyListeners();
        return true;
      } else {
        _error = 'Nieprawidłowe dane logowania';
        _user = null;
        notifyListeners();
        return false;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 403) {
        _error = 'Brak dostępu - nieprawidłowy tenant lub email';
      } else if (e.response?.statusCode == 401) {
        _error = 'Nieprawidłowy email lub hasło';
      } else {
        _error = e.message ?? 'Błąd połączenia z serwerem';
      }
      _user = null;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _user = null;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCurrentUser() async {
    try {
      final response = await _apiService.get('/user/me');
      if (response.statusCode == 200) {
        _user = User.fromJson(response.data);
        
        // Update tenant ID if changed
        if (_user!.tenantId != null) {
          await _apiService.saveTenantId(_user!.tenantId);
        }

        // Fetch employee data if available
        if (_user!.employeeId != null) {
          await fetchCurrentEmployee();
        }

        notifyListeners();
      }
    } catch (e) {
      print('Error fetching current user: $e');
      _error = e.toString();
      _user = null;
      notifyListeners();
    }
  }

  Future<void> fetchCurrentEmployee() async {
    if (_user?.employeeId == null) return;

    try {
      print('DEBUG: Fetching current employee via /employee/me');
      final response = await _apiService.get('/employee/me');
      
      print('DEBUG: Employee API response status: ${response.statusCode}');
      print('DEBUG: Employee API response data type: ${response.data.runtimeType}');
      print('DEBUG: Employee API response data: ${response.data}');
      
      if (response.statusCode == 200) {
        print('DEBUG: Attempting to parse Employee...');
        _employee = Employee.fromJson(response.data);
        print('DEBUG: Employee parsed successfully: ${_employee?.fullName}');
        notifyListeners();
      }
    } catch (e, stackTrace) {
      print('DEBUG: Error in fetchCurrentEmployee: $e');
      print('DEBUG: Stack trace: $stackTrace');
      print('Error fetching employee data: $e');
      _employee = null;
    }
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/auth/change-password', data: {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      });

      if (response.statusCode == 200) {
        _error = null;
      } else {
        _error = 'Nie udało się zmienić hasła';
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        _error = 'Nieprawidłowe stare hasło';
      } else {
        _error = e.message ?? 'Błąd zmiany hasła';
      }
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user profile
  Future<bool> updateUserProfile({
    String? username,
    String? email,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.put('/user/me/update', data: {
        if (username != null) 'username': username,
        if (email != null) 'email': email,
      });

      if (response.statusCode == 200) {
        // Update local user object
        _user = User.fromJson(response.data);
        _error = null;
        notifyListeners();
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Błąd aktualizacji profilu';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.post('/auth/logout');
    } catch (e) {
      print('Error during logout: $e');
    } finally {
      await _apiService.clearSession();
      _user = null;
      _employee = null;
      _error = null;
      notifyListeners();
    }
  }
}
