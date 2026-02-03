class User {
  final String id;
  final String email;
  final String? username;
  final String role;
  final String? tenantId;
  final String? employeeId;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.email,
    this.username,
    required this.role,
    this.tenantId,
    this.employeeId,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      username: json['username'] as String?,
      role: json['role'] as String,
      tenantId: json['tenantId'] as String?,
      employeeId: json['employeeId'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'role': role,
      'tenantId': tenantId,
      'employeeId': employeeId,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String get displayName => username ?? email.split('@')[0];
  
  bool get isEmployee => role == 'EMPLOYEE';
  bool get isManager => role == 'MANAGER';
  bool get isAccountant => role == 'ACCOUNTANT';
  bool get isOwner => role == 'OWNER';
  bool get isSuperAdmin => role == 'SUPER_ADMIN';
  bool get isAdmin => isOwner || isSuperAdmin;
  bool get canManageEmployees => isAdmin || isManager || isAccountant;
}
