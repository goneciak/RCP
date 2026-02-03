import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/card.dart' as CardModel;
import '../models/card_history.dart';
import '../services/api_service.dart';

class CardProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<CardModel.Card> _cards = [];
  List<CardModel.Card> _employeeCards = [];
  bool _isLoading = false;
  String? _error;

  List<CardModel.Card> get cards => _cards;
  List<CardModel.Card> get employeeCards => _employeeCards;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch all cards
  Future<void> fetchCards({int limit = 100, int offset = 0}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/card', queryParameters: {
        'limit': limit,
        'offset': offset,
      });

      print('DEBUG: Card API response status: ${response.statusCode}');
      print('DEBUG: Card API response data type: ${response.data.runtimeType}');
      print('DEBUG: Card API response data: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        
        // Sprawdź strukturę danych
        if (data is Map && data.containsKey('cards')) {
          print('DEBUG: Found cards key, cards type: ${data['cards'].runtimeType}');
          _cards = (data['cards'] as List)
              .map((c) {
                print('DEBUG: Parsing card: $c');
                return CardModel.Card.fromJson(c);
              })
              .toList();
        } else if (data is List) {
          print('DEBUG: Response is direct list');
          _cards = data.map((c) {
            print('DEBUG: Parsing card from list: $c');
            return CardModel.Card.fromJson(c);
          }).toList();
        } else {
          print('DEBUG: Unexpected data structure');
          _cards = [];
        }
        _error = null;
      }
    } on DioException catch (e) {
      print('DEBUG: DioException in fetchCards: ${e.message}');
      print('DEBUG: Response data: ${e.response?.data}');
      _error = e.response?.data['error']?['message'] ??
          e.response?.data['message'] ??
          'Błąd pobierania kart';
      _cards = [];
    } catch (e, stackTrace) {
      print('DEBUG: Unexpected error in fetchCards: $e');
      print('DEBUG: Stack trace: $stackTrace');
      _error = 'Nieoczekiwany błąd: $e';
      _cards = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch cards for specific employee
  Future<void> fetchEmployeeCards(String employeeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/card/employee/$employeeId');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['cards'] != null) {
          _employeeCards = (data['cards'] as List)
              .map((c) => CardModel.Card.fromJson(c))
              .toList();
        } else {
          _employeeCards = [];
        }
        _error = null;
      }
    } on DioException catch (e) {
      _error = e.response?.data['error']?['message'] ??
          e.response?.data['message'] ??
          'Błąd pobierania kart pracownika';
      _employeeCards = [];
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _employeeCards = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Assign card to employee
  Future<bool> assignCard({
    required String key,
    required String employeeId,
    Map<String, dynamic>? metadata,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/card/assign', data: {
        'key': key,
        'employeeId': employeeId,
        if (metadata != null) 'metadata': metadata,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchCards(); // Refresh list
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['error']?['message'] ??
          e.response?.data['message'] ??
          'Błąd przypisywania karty';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get card by ID
  Future<CardModel.Card?> getCardById(String cardId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/card/$cardId');

      if (response.statusCode == 200) {
        _error = null;
        _isLoading = false;
        notifyListeners();
        return CardModel.Card.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      _error = e.response?.data['error']?['message'] ??
          e.response?.data['message'] ??
          'Błąd pobierania karty';
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Delete card
  Future<bool> deleteCard(String cardId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('/card/$cardId');

      if (response.statusCode == 200) {
        await fetchCards(); // Refresh list
        _error = null;
        return true;
      }
      return false;
    } on DioException catch (e) {
      _error = e.response?.data['error']?['message'] ??
          e.response?.data['message'] ??
          'Błąd usuwania karty';
      return false;
    } catch (e) {
      _error = 'Nieoczekiwany błąd: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch card history (mock data - backend nie ma jeszcze endpointu)
  Future<List<CardHistoryEvent>> fetchCardHistory(String cardId) async {
    // Próba pobrania z backendu (gdy będzie gotowy endpoint)
    // final response = await _apiService.get('/card/$cardId/history');
    
    // Na razie zwracamy mock data bazując na karcie
    try {
      final card = await getCardById(cardId);
      if (card == null) return [];

      // Generuj mock events
      return [
        CardHistoryEvent(
          id: '${card.id}_assigned',
          cardId: card.id,
          cardKey: card.key,
          action: CardHistoryAction.assigned,
          employeeName: card.employeeName,
          performedByName: 'System',
          timestamp: card.createdAt,
          metadata: {'source': 'initial_assignment'},
        ),
        if (card.updatedAt != card.createdAt)
          CardHistoryEvent(
            id: '${card.id}_updated',
            cardId: card.id,
            cardKey: card.key,
            action: CardHistoryAction.updated,
            employeeName: card.employeeName,
            performedByName: 'Admin',
            timestamp: card.updatedAt,
            metadata: {'source': 'manual_update'},
          ),
      ];
    } catch (e) {
      return [];
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearEmployeeCards() {
    _employeeCards = [];
    notifyListeners();
  }
}
