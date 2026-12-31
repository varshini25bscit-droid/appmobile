import 'dart:convert';

import '../constants/app_constants.dart';
import '../models/auth_user.dart';
import 'local_storage_service.dart';

/// Result returned by local authentication operations.
class AuthResult {
  const AuthResult._({
    required this.success,
    this.user,
    this.errorMessage,
  });

  final bool success;
  final AuthUser? user;
  final String? errorMessage;

  factory AuthResult.ok(AuthUser user) =>
      AuthResult._(success: true, user: user);

  factory AuthResult.failure(String message) =>
      AuthResult._(success: false, errorMessage: message);
}

/// Offline-first local authentication service with session persistence.
class LocalAuthService {
  LocalAuthService(this._storage);

  final LocalStorageService _storage;

  AuthUser? restoreSession() {
    final raw = _storage.getString(AppConstants.storageAuthSessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  List<AuthUser> _loadUsers() {
    final raw = _storage.getString(AppConstants.storageAuthUsersKey);
    if (raw == null || raw.isEmpty) {
      return [_defaultDemoUser()];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final users = decoded
          .map((e) => AuthUser.fromJson(e as Map<String, dynamic>))
          .toList();
      return users.isEmpty ? [_defaultDemoUser()] : users;
    } catch (_) {
      return [_defaultDemoUser()];
    }
  }

  Future<void> _saveUsers(List<AuthUser> users) async {
    final encoded = jsonEncode(users.map((e) => e.toJson()).toList());
    await _storage.setString(AppConstants.storageAuthUsersKey, encoded);
  }

  Future<void> _saveSession(AuthUser? user) async {
    if (user == null) {
      await _storage.setString(AppConstants.storageAuthSessionKey, '');
      return;
    }
    await _storage.setString(
      AppConstants.storageAuthSessionKey,
      jsonEncode(user.toJson()),
    );
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = _loadUsers();
    final match = users.cast<AuthUser?>().firstWhere(
          (u) => u!.email.toLowerCase() == normalizedEmail,
          orElse: () => null,
        );

    if (match == null || match.password != password) {
      return AuthResult.failure('Invalid email or password.');
    }

    if (rememberMe) {
      await _saveSession(match);
    }
    return AuthResult.ok(match);
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String role,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = _loadUsers();
    final exists = users.any((u) => u.email.toLowerCase() == normalizedEmail);
    if (exists) {
      return AuthResult.failure('An account with this email already exists.');
    }

    final user = AuthUser(
      id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      role: role,
      password: password,
      createdAt: DateTime.now(),
    );

    final updated = [user, ...users];
    await _saveUsers(updated);
    await _saveSession(user);
    return AuthResult.ok(user);
  }

  Future<AuthUser> continueOfflineMode() async {
    final guest = AuthUser(
      id: 'usr-offline',
      fullName: 'Offline Field Responder',
      email: 'offline@supplyshare.org',
      phone: '',
      role: 'Field Responder',
      password: '',
      createdAt: DateTime.now(),
    );
    await _saveSession(guest);
    return guest;
  }

  Future<void> logout() async {
    await _saveSession(null);
  }

  AuthUser _defaultDemoUser() {
    return AuthUser(
      id: 'usr-demo-01',
      fullName: 'Demo Coordinator',
      email: 'coordinator@supplyshare.org',
      phone: '+1 555 010 2026',
      role: 'Field Coordinator',
      password: 'relief2026',
      createdAt: DateTime(2026, 1, 1),
    );
  }
}
