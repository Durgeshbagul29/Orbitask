import 'package:flutter/foundation.dart';
import '../../features/auth/models/user_model.dart';
import 'auth_storage.dart';

/// Centralized session manager for application-wide authentication state
class SessionManager extends ChangeNotifier {
  SessionManager._();

  static final SessionManager instance = SessionManager._();

  UserModel? _currentUser;
  List<String> _permissions = [];
  bool _isInitialized = false;

  /// Global callback for when 401 Unauthorized occurs across any API call
  VoidCallback? onUnauthorized;

  bool get isInitialized => _isInitialized;
  bool get isLoggedIn => AuthStorage.isLoggedIn();
  String? get token => AuthStorage.getToken();
  String get tokenType => AuthStorage.getTokenType();
  UserModel? get currentUser => _currentUser ?? AuthStorage.getUser();
  int? get userId => currentUser?.id;
  List<String> get permissions => _permissions.isNotEmpty
      ? _permissions
      : AuthStorage.getPermissions();
  String get role => currentUser?.role ?? AuthStorage.getRole();

  /// Loads cached session data on app launch
  Future<void> initialize() async {
    if (AuthStorage.isLoggedIn()) {
      _currentUser = AuthStorage.getUser();
      _permissions = AuthStorage.getPermissions();
    } else {
      _currentUser = null;
      _permissions = [];
    }
    _isInitialized = true;
    notifyListeners();
  }

  /// Saves newly authenticated session (from Login or Register)
  Future<void> saveSession({
    required String token,
    String tokenType = 'Bearer',
    required UserModel user,
    List<String>? permissions,
  }) async {
    final effectivePermissions = permissions ?? user.permissions;
    _currentUser = user;
    _permissions = effectivePermissions;

    await AuthStorage.saveAuthData(
      token: token,
      tokenType: tokenType,
      user: user,
      permissions: effectivePermissions,
    );

    notifyListeners();
  }

  /// Updates current user profile and permissions (e.g. from /auth/me)
  Future<void> updateProfile(
    UserModel user, {
    List<String>? permissions,
  }) async {
    final effectivePermissions = permissions ?? user.permissions;
    _currentUser = user;
    _permissions = effectivePermissions;

    await AuthStorage.saveUserProfile(
      user,
      permissions: effectivePermissions,
    );

    notifyListeners();
  }

  /// Clears active session and wipes stored credentials
  Future<void> clearSession() async {
    _currentUser = null;
    _permissions = [];
    await AuthStorage.clearAuth();
    notifyListeners();
  }

  /// Called globally on 401 Unauthorized
  Future<void> handleUnauthorized() async {
    await clearSession();
    onUnauthorized?.call();
  }
}
