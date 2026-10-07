import 'package:flutter/material.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/error_messages.dart';
import '../models/forgot_password_request.dart';
import '../models/forgot_password_response.dart';
import '../services/auth_service.dart';

/// Controller managing Forgot Password state, input validation, and reset link requests
class ForgotPasswordController extends ChangeNotifier {
  final AuthService _authService;

  ForgotPasswordController({AuthService? authService})
      : _authService = authService ?? const AuthService();

  bool _isLoading = false;
  bool _isSuccess = false;
  String? _errorMessage;
  String? _successMessage;
  String? _submittedEmail;

  bool get isLoading => _isLoading;
  bool get isSuccess => _isSuccess;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  String? get submittedEmail => _submittedEmail;

  /// Returns masked email for secure confirmation display (e.g., "d***h@domain.com")
  String get maskedEmail {
    if (_submittedEmail == null || !_submittedEmail!.contains('@')) {
      return _submittedEmail ?? '';
    }
    final parts = _submittedEmail!.split('@');
    final name = parts[0];
    final domain = parts[1];

    if (name.length <= 2) {
      return '${name[0]}***@$domain';
    }
    final firstChar = name[0];
    final lastChar = name[name.length - 1];
    return '$firstChar${'*' * (name.length - 2)}$lastChar@$domain';
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void resetState() {
    _isLoading = false;
    _isSuccess = false;
    _errorMessage = null;
    _successMessage = null;
    _submittedEmail = null;
    notifyListeners();
  }

  /// Validates email and submits password reset request
  Future<ForgotPasswordResponse?> sendResetLink({
    required String email,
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

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = ForgotPasswordRequest(email: trimmedEmail);
      final response = await _authService.forgotPassword(request);

      _isLoading = false;
      _isSuccess = true;
      _submittedEmail = trimmedEmail;
      _successMessage = response.message.isNotEmpty
          ? response.message
          : 'We have emailed your password reset link.';
      notifyListeners();
      return response;
    } on AppException catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
      notifyListeners();
      rethrow;
    } catch (e) {
      _isLoading = false;
      _errorMessage = ErrorMessages.unknown;
      notifyListeners();
      throw const AppException(message: ErrorMessages.unknown);
    }
  }
}
