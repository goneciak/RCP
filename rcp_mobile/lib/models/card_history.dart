import 'package:equatable/equatable.dart';

export 'card_history.dart' show CardHistoryAction, CardHistoryEvent;

enum CardHistoryAction {
  assigned,
  unassigned,
  deleted,
  updated,
}

class CardHistoryEvent extends Equatable {
  final String id;
  final String cardId;
  final String cardKey;
  final CardHistoryAction action;
  final String? performedBy;
  final String? performedByName;
  final String? employeeName;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  const CardHistoryEvent({
    required this.id,
    required this.cardId,
    required this.cardKey,
    required this.action,
    this.performedBy,
    this.performedByName,
    this.employeeName,
    required this.timestamp,
    this.metadata,
  });

  factory CardHistoryEvent.fromJson(Map<String, dynamic> json) {
    return CardHistoryEvent(
      id: json['id'] as String,
      cardId: json['cardId'] as String,
      cardKey: json['cardKey'] as String,
      action: CardHistoryAction.values.firstWhere(
        (e) => e.name == json['action'],
        orElse: () => CardHistoryAction.updated,
      ),
      performedBy: json['performedBy'] as String?,
      performedByName: json['performedByName'] as String?,
      employeeName: json['employeeName'] as String?,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cardId': cardId,
      'cardKey': cardKey,
      'action': action.name,
      if (performedBy != null) 'performedBy': performedBy,
      if (performedByName != null) 'performedByName': performedByName,
      if (employeeName != null) 'employeeName': employeeName,
      'timestamp': timestamp.toIso8601String(),
      if (metadata != null) 'metadata': metadata,
    };
  }

  String get actionText {
    switch (action) {
      case CardHistoryAction.assigned:
        return 'Przypisano';
      case CardHistoryAction.unassigned:
        return 'Odpisano';
      case CardHistoryAction.deleted:
        return 'Usunięto';
      case CardHistoryAction.updated:
        return 'Zaktualizowano';
    }
  }

  String get descriptionText {
    switch (action) {
      case CardHistoryAction.assigned:
        return 'Karta została przypisana${employeeName != null ? " do $employeeName" : ""}';
      case CardHistoryAction.unassigned:
        return 'Karta została odpięta${employeeName != null ? " od $employeeName" : ""}';
      case CardHistoryAction.deleted:
        return 'Karta została usunięta z systemu';
      case CardHistoryAction.updated:
        return 'Dane karty zostały zaktualizowane';
    }
  }

  @override
  List<Object?> get props => [
        id,
        cardId,
        cardKey,
        action,
        performedBy,
        performedByName,
        employeeName,
        timestamp,
        metadata,
      ];
}
