import '../../features/auth/models/user_model.dart';
import 'auth_storage.dart';
import 'session_manager.dart';

/// SecureStorage proxy delegating to unified AuthStorage and SessionManager
class SecureStorage {
  SecureStorage._();

  /// Saves token, token type, and user profile to storage
  static Future<void> saveAuthSession({
    required String token,
    String tokenType = 'Bearer',
    required UserModel user,
    List<String>? permissions,
  }) async {
    await SessionManager.instance.saveSession(
      token: token,
      tokenType: tokenType,
      user: user,
      permissions: permissions,
    );
  }

  /// Returns the saved Bearer token
  static String? getToken() => AuthStorage.getToken();

  /// Returns the saved token type (defaults to 'Bearer')
  static String getTokenType() => AuthStorage.getTokenType();

  /// Returns true if user is logged in with a valid token
  static bool isLoggedIn() => AuthStorage.isLoggedIn();

  /// Returns the cached UserModel
  static UserModel? getUser() => AuthStorage.getUser();

  /// Returns the active role string
  static String getActiveRole() => AuthStorage.getRole();

  /// Clears user session on logout
  static Future<void> clearAuthSession() async {
    await SessionManager.instance.clearSession();
  }
}
