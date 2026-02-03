class Invite {
  final String id;
  final String email;
  final String role;
  final String? employeeId;
  final String tenantId;
  final String? token;
  final DateTime expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Invite({
    required this.id,
    required this.email,
    required this.role,
    this.employeeId,
    required this.tenantId,
    this.token,
    required this.expiresAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Invite.fromJson(Map<String, dynamic> json) {
    return Invite(
      id: json['id'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      employeeId: json['employeeId'] as String?,
      tenantId: json['tenantId'] as String,
      token: json['token'] as String?,
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : DateTime.now().add(const Duration(days: 7)),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'role': role,
      if (employeeId != null) 'employeeId': employeeId,
      'tenantId': tenantId,
      if (token != null) 'token': token,
      'expiresAt': expiresAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  String get statusText {
    if (isExpired) return 'Wygasło';
    return 'Oczekujące';
  }

  String get roleDisplayName {
    switch (role) {
      case 'EMPLOYEE':
        return 'Pracownik';
      case 'MANAGER':
        return 'Kierownik';
      case 'ACCOUNTANT':
        return 'Księgowy';
      case 'OWNER':
        return 'Właściciel';
      case 'SUPER_ADMIN':
        return 'Super Admin';
      default:
        return role;
    }
  }
}
