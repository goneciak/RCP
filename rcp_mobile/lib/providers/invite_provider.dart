import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/invite.dart';
import '../services/api_service.dart';

class InviteProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Invite> _invites = [];
  bool _isLoading = false;
  String? _error;

  List<Invite> get invites => _invites;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Invite> get pendingInvites =>
      _invites.where((invite) => !invite.isExpired).toList();

  List<Invite> get expiredInvites =>
      _invites.where((invite) => invite.isExpired).toList();

  // Fetch all invites
  Future<void> fetchInvites() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/auth/invite/list');

      if (response.statusCode == 200) {
        final data = response.data;
        // Backend zwraca tablicę bezpośrednio, nie obiekt {invites: [...]}
        if (data is List) {
          _invites = data.map((i) => Invite.fromJson(i)).toList();
        } else {
          _invites = [];
        }
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['error']?['message'] ?? 
               e.response?.data['message'] ?? 
               'Błąd pobierania zaproszeń';
      _invites = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _invites = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Send new invite
  Future<bool> sendInvite({
    required String email,
    required String role,
    String? employeeId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/auth/invite', data: {
        'email': email,
        'role': role,
        if (employeeId != null) 'employeeId': employeeId,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchInvites(); // Refresh list
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['error']?['message'] ?? 
               e.response?.data['message'] ?? 
               'Błąd wysyłania zaproszenia';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Resend invite
  Future<bool> resendInvite(String inviteId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/auth/invite/resend', data: {
        'inviteId': inviteId,
      });

      if (response.statusCode == 200) {
        await fetchInvites(); // Refresh list
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['error']?['message'] ?? 
               e.response?.data['message'] ?? 
               'Błąd ponownego wysyłania';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete invite
  Future<bool> deleteInvite(String inviteId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/auth/invite/remove', data: {
        'inviteId': inviteId,
      });

      if (response.statusCode == 200) {
        await fetchInvites(); // Refresh list
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['error']?['message'] ?? 
               e.response?.data['message'] ?? 
               'Błąd usuwania zaproszenia';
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
}
