/// Represents a locally authenticated SupplyShare responder.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.password,
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String password;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'role': role,
        'password': password,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        phone: (json['phone'] as String?) ?? '',
        role: (json['role'] as String?) ?? 'Field Coordinator',
        password: (json['password'] as String?) ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
