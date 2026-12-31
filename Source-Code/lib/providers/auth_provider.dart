import 'package:material_ui/material_ui.dart';

import '../models/auth_user.dart';
import '../services/local_auth_service.dart';

/// Reactive authentication state controller with local session persistence.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService) {
    _currentUser = _authService.restoreSession();
  }

  final LocalAuthService _authService;
  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final result = await _authService.signIn(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );
    if (result.success && result.user != null) {
      _currentUser = result.user;
      notifyListeners();
    }
    return result;
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String role,
    required String password,
  }) async {
    final result = await _authService.register(
      fullName: fullName,
      email: email,
      phone: phone,
      role: role,
      password: password,
    );
    if (result.success && result.user != null) {
      _currentUser = result.user;
      notifyListeners();
    }
    return result;
  }

  Future<void> continueOfflineMode() async {
    _currentUser = await _authService.continueOfflineMode();
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    notifyListeners();
  }
}

/// InheritedNotifier scope exposing [AuthProvider] down the widget tree.
class AuthScope extends InheritedNotifier<AuthProvider> {
  const AuthScope({
    super.key,
    required AuthProvider provider,
    required super.child,
  }) : super(notifier: provider);

  static AuthProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'No AuthScope found in widget tree');
    return scope!.notifier!;
  }
}
