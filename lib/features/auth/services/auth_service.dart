import 'package:projectchat/core/config/api_endpoints.dart';
import 'package:projectchat/features/video_call/services/global_call_listener_service.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/auth_storage.dart';
import '../../../core/storage/session_manager.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/me_response.dart';
import '../models/forgot_password_request.dart';
import '../models/forgot_password_response.dart';

/// Comprehensive Authentication Service handling Login, Profile Refresh (/auth/me),
/// Forgot Password, and Logout operations.
class AuthService {
  const AuthService();

  /// Performs Login, fetches the authoritative profile via /auth/me,
  /// and saves the complete authenticated session with permissions.
  Future<MeResponse> login(LoginRequest request) async {
    // Step 1: Call POST /auth/login
    final responseMap = await ApiClient.post(
      ApiEndpoints.login,
      body: request.toJson(),
      requiresAuth: false,
    );

    final loginResponse = LoginResponse.fromJson(responseMap);

    if (loginResponse.token.isEmpty) {
      throw const FormatException('Authentication token missing from response');
    }

    // Step 2: Store the token so subsequent authenticated requests succeed
    await AuthStorage.saveAuthData(
      token: loginResponse.token,
      tokenType: loginResponse.tokenType,
      user: loginResponse.user,
    );

    // Step 3: Authoritative call to GET /auth/me for latest profile, counts, and permissions
    try {
      final meResponse = await getMe();
      await SessionManager.instance.saveSession(
        token: loginResponse.token,
        tokenType: loginResponse.tokenType,
        user: meResponse.user,
        permissions: meResponse.permissions,
      );
      return meResponse;
    } catch (_) {
      // Fallback to login response data if /auth/me has network hiccup
      await SessionManager.instance.saveSession(
        token: loginResponse.token,
        tokenType: loginResponse.tokenType,
        user: loginResponse.user,
        permissions: loginResponse.user.permissions,
      );
      return MeResponse(
        success: true,
        message: loginResponse.message,
        user: loginResponse.user,
        permissions: loginResponse.user.permissions,
      );
    }
  }

  /// Fetches current user profile and permissions from GET /auth/me
  Future<MeResponse> getMe() async {
    final responseMap = await ApiClient.get(
      ApiEndpoints.me,
      requiresAuth: true,
    );

    final meResponse = MeResponse.fromJson(responseMap);

    // Update local cache
    await SessionManager.instance.updateProfile(
      meResponse.user,
      permissions: meResponse.permissions,
    );

    return meResponse;
  }

  /// Sends a Forgot Password reset link to the registered email
  Future<ForgotPasswordResponse> forgotPassword(
      ForgotPasswordRequest request) async {
    final responseMap = await ApiClient.post(
      ApiEndpoints.forgotPassword,
      body: request.toJson(),
      requiresAuth: false,
    );

    return ForgotPasswordResponse.fromJson(responseMap);
  }

  /// Logs out user via API and completely clears all locally stored session data
  Future<void> logout() async {
    try {
      // POST {{baseUrl}}/auth/logout with authenticated token
      await ApiClient.post(ApiEndpoints.logout, requiresAuth: true);
    } catch (_) {
      try {
        // Fallback to GET if the server expects GET
        await ApiClient.get(ApiEndpoints.logout, requiresAuth: true);
      } catch (_) {
        // Proceed with local cleanup regardless of network/server failure
      }
    } finally {
      // Tear down global call listener & Pusher subscriptions cleanly on logout
      await GlobalCallListenerService.instance.disposeAndReset();
      // Clear all stored tokens, user profile, and cached login state
      await AuthStorage.clearAuth();
      await SessionManager.instance.clearSession();
    }
  }
}
