class Attendance {
  final String id;
  final DateTime timestamp;
  final String cardId;
  final String readerId;
  final String? employeeId;
  final Map<String, dynamic>? metadata;
  final AttendanceCard? card;
  final CardReader? reader;

  Attendance({
    required this.id,
    required this.timestamp,
    required this.cardId,
    required this.readerId,
    this.employeeId,
    this.metadata,
    this.card,
    this.reader,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      cardId: json['cardId'] as String,
      readerId: json['readerId'] as String,
      employeeId: json['employeeId'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      card: json['card'] != null
          ? AttendanceCard.fromJson(json['card'])
          : null,
      reader: json['reader'] != null
          ? CardReader.fromJson(json['reader'])
          : null,
    );
  }
}

class AttendanceCard {
  final String id;
  final String key;
  final Map<String, dynamic>? metadata;

  AttendanceCard({
    required this.id,
    required this.key,
    this.metadata,
  });

  factory AttendanceCard.fromJson(Map<String, dynamic> json) {
    return AttendanceCard(
      id: json['id'] as String,
      key: json['key'] as String,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }
}

class CardReader {
  final String id;
  final String name;
  final String type; // ENTRY, EXIT, BOTH
  final Map<String, dynamic>? metadata;

  CardReader({
    required this.id,
    required this.name,
    required this.type,
    this.metadata,
  });

  factory CardReader.fromJson(Map<String, dynamic> json) {
    return CardReader(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  bool get isEntry => type == 'ENTRY' || type == 'BOTH';
  bool get isExit => type == 'EXIT' || type == 'BOTH';
}
