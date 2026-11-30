import 'package:flutter/material.dart';
import 'package:projectchat/data/services/device_info_service.dart';
import '../../../core/error/api_error_handler.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/error_messages.dart';
import '../models/login_request.dart';
import '../models/me_response.dart';
import '../services/auth_service.dart';

/// Controller managing Login State, validation, and authentication operations
class LoginController extends ChangeNotifier {
  final AuthService _authService;

  LoginController({AuthService? authService})
      : _authService = authService ?? const AuthService();

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Validates inputs, calls Login + /auth/me, and saves session
  Future<MeResponse?> login({
    required String email,
    required String password,
  }) async {
    if (_isLoading) return null;

    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) {
      _errorMessage = ErrorMessages.emailRequired;
      notifyListeners();
      throw const ValidationException(message: ErrorMessages.emailRequired);
    }

    if (!RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(trimmedEmail)) {
      _errorMessage = ErrorMessages.emailInvalid;
      notifyListeners();
      throw const ValidationException(message: ErrorMessages.emailInvalid);
    }

    if (password.isEmpty) {
      _errorMessage = ErrorMessages.passwordRequired;
      notifyListeners();
      throw const ValidationException(message: ErrorMessages.passwordRequired);
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final detectedDevice = await DeviceInfoService.getDeviceName();

      final request = LoginRequest(
        email: trimmedEmail,
        password: password,
        deviceName: detectedDevice,
      );

      final response = await _authService.login(request);
      _isLoading = false;
      notifyListeners();
      return response;
    } on AppException catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
      notifyListeners();
      rethrow;
    } catch (e) {
      _isLoading = false;
      final parsed = ApiErrorHandler.handle(e);
      _errorMessage = parsed.message;
      notifyListeners();
      throw parsed;
    }
  }

  /// Logs out user and clears local session
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.logout();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
