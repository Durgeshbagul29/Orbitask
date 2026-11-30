import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:projectchat/core/constants/app_constants.dart';
import '../../features/auth/models/user_model.dart';

/// Low-level persistent storage service for authentication credentials, tokens, and permissions
class AuthStorage {
  AuthStorage._();

  static final GetStorage _box = GetStorage();

  static const String _keyToken = AppStorageKeys.authToken;
  static const String _keyTokenType = 'token_type';
  static const String _keyUserId = 'auth_user_id';
  static const String _keyUserRole = 'active_role';
  static const String _keyUserProfile = AppStorageKeys.currentUser;
  static const String _keyPermissions = 'auth_permissions';
  static const String _keyIsLoggedIn = 'is_logged_in';

  /// Saves complete authentication session
  static Future<void> saveAuthData({
    required String token,
    String tokenType = 'Bearer',
    required UserModel user,
    List<String>? permissions,
  }) async {
    final effectivePermissions = permissions ?? user.permissions;

    await _box.write(_keyToken, token.trim());
    await _box.write(_keyTokenType, tokenType.trim());
    await _box.write(_keyUserId, user.id?.toString() ?? '');
    await _box.write(_keyUserRole, user.role.toLowerCase());
    await _box.write(_keyUserProfile, jsonEncode(user.toJson()));
    await _box.write(_keyPermissions, effectivePermissions);
    await _box.write(_keyIsLoggedIn, true);
  }

  /// Updates cached user profile and permissions
  static Future<void> saveUserProfile(
    UserModel user, {
    List<String>? permissions,
  }) async {
    final effectivePermissions = permissions ?? user.permissions;
    await _box.write(_keyUserId, user.id?.toString() ?? '');
    await _box.write(_keyUserRole, user.role.toLowerCase());
    await _box.write(_keyUserProfile, jsonEncode(user.toJson()));
    await _box.write(_keyPermissions, effectivePermissions);
  }

  /// Returns active Bearer token or null if not stored
  static String? getToken() {
    final token = _box.read<String>(_keyToken);
    if (token == null || token.trim().isEmpty) return null;
    return token.trim();
  }

  /// Returns token type (defaults to 'Bearer')
  static String getTokenType() {
    return _box.read<String>(_keyTokenType) ?? 'Bearer';
  }

  /// Returns whether a valid token exists
  static bool hasToken() {
    final token = getToken();
    return token != null && token.isNotEmpty;
  }

  /// Returns whether user is marked logged in
  static bool isLoggedIn() {
    final hasFlag = _box.read<bool>(_keyIsLoggedIn) ?? false;
    return hasFlag && hasToken();
  }

  /// Returns cached UserModel
  static UserModel? getUser() {
    final raw = _box.read<String>(_keyUserProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserModel.fromJson(map, explicitPermissions: getPermissions());
    } catch (_) {
      return null;
    }
  }

  /// Returns cached user ID
  static String? getUserId() {
    return _box.read<String>(_keyUserId);
  }

  /// Returns cached role (defaults to 'employee')
  static String getRole() {
    return _box.read<String>(_keyUserRole) ?? 'employee';
  }

  /// Returns cached permissions list
  static List<String> getPermissions() {
    final raw = _box.read<dynamic>(_keyPermissions);
    if (raw is List) {
      return raw.map((e) => e.toString()).toList();
    }
    return const [];
  }

  /// Completely clears all local authentication session data
  static Future<void> clearAuth() async {
    await _box.remove(_keyToken);
    await _box.remove(_keyTokenType);
    await _box.remove(_keyUserId);
    await _box.remove(_keyUserRole);
    await _box.remove(_keyUserProfile);
    await _box.remove(_keyPermissions);
    await _box.remove(AppStorageKeys.currentUser);
    await _box.remove(AppStorageKeys.authToken);
    await _box.remove('active_role');
    await _box.write(_keyIsLoggedIn, false);
    await _box.write('is_logged_in', false);
    await _box.save();
  }
}
