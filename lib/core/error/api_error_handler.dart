import 'dart:async' as async;
import 'dart:convert';
import 'dart:io';
import 'app_exception.dart';
import 'error_messages.dart';

/// Centralized API Error Handler converting raw errors, status codes, and network issues
/// into structured and user-friendly AppExceptions.
class ApiErrorHandler {
  ApiErrorHandler._();

  /// Converts any exception / HTTP response into a typed [AppException]
  static AppException handle(dynamic error,
      {int? statusCode, String? rawBody}) {
    if (error is AppException) {
      return error;
    }

    if (error is async.TimeoutException) {
      return const TimeoutException(message: ErrorMessages.timeout);
    }

    if (error is SocketException) {
      return const NetworkException(message: ErrorMessages.networkError);
    }

    if (error is FormatException) {
      return const AppException(
        message: 'Invalid server response format. Please try again.',
        code: 'FORMAT_ERROR',
      );
    }

    final errStr = error?.toString() ?? '';
    final lowerErr = errStr.toLowerCase();

    // Catch timeout errors (whether async.TimeoutException, string representation, or Future not completed)
    if (errStr.contains('TimeoutException') ||
        errStr.contains('Future not completed') ||
        lowerErr.contains('timed out') ||
        lowerErr.contains('timeout')) {
      return const TimeoutException(message: ErrorMessages.timeout);
    }

    // Check for HTTP transport, client, and socket exceptions
    if (lowerErr.contains('clientexception') ||
        lowerErr.contains('connection closed') ||
        lowerErr.contains('connection refused') ||
        lowerErr.contains('connection reset') ||
        lowerErr.contains('socketexception') ||
        lowerErr.contains('failed host lookup') ||
        lowerErr.contains('handshakeexception') ||
        lowerErr.contains('network is unreachable') ||
        lowerErr.contains('software caused connection abort') ||
        lowerErr.contains('broken pipe')) {
      return const NetworkException(message: ErrorMessages.networkError);
    }

    // Try parsing raw response body if provided
    if (rawBody != null && rawBody.isNotEmpty) {
      return _parseResponseBody(rawBody, statusCode: statusCode);
    }

    if (statusCode != null) {
      return _mapStatusCodeToException(statusCode);
    }

    // Sanitize message to never expose raw URLs, URIs, or internal ClientException traces
    String cleanMessage = ErrorMessages.unknown;
    if (errStr.isNotEmpty) {
      if (errStr.contains('uri=') ||
          errStr.contains('http://') ||
          errStr.contains('https://') ||
          errStr.contains('Exception') ||
          errStr.contains('Future not completed') ||
          errStr.contains('0:00:')) {
        cleanMessage = ErrorMessages.networkError;
      } else {
        cleanMessage =
            errStr.replaceAll(RegExp(r'^[A-Za-z]+Exception:\s*'), '').trim();
        if (cleanMessage.isEmpty || cleanMessage.length > 100) {
          cleanMessage = ErrorMessages.unknown;
        }
      }
    }

    return AppException(
      message: cleanMessage,
      code: 'UNKNOWN_ERROR',
    );
  }

  /// Parses server JSON response following the error priority rule:
  /// 1. Backend-specific meaningful message
  /// 2. Backend validation error string
  /// 3. HTTP status mapping
  /// 4. Generic fallback
  static AppException _parseResponseBody(String rawBody, {int? statusCode}) {
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is Map<String, dynamic>) {
        final backendMessage = decoded['message']?.toString().trim();
        Map<String, dynamic>? validationErrors;

        if (decoded['errors'] is Map<String, dynamic>) {
          validationErrors = decoded['errors'] as Map<String, dynamic>;
        }

        // Priority 1: Backend message (sanitized)
        if (backendMessage != null && backendMessage.isNotEmpty) {
          final isTrace = _isInternalDebugTrace(backendMessage);
          return _mapStatusCodeToException(
            statusCode ?? (isTrace ? 500 : 400),
            customMessage: isTrace ? null : backendMessage,
            errors: validationErrors,
          );
        }

        // Priority 2: Backend validation errors
        if (validationErrors != null && validationErrors.isNotEmpty) {
          final firstEntry = validationErrors.entries.first;
          final val = firstEntry.value;
          String firstMsg = ErrorMessages.validation;
          if (val is List && val.isNotEmpty) {
            firstMsg = val.first.toString();
          } else if (val is String) {
            firstMsg = val;
          }
          if (_isInternalDebugTrace(firstMsg)) {
            firstMsg = ErrorMessages.validation;
          }
          return ValidationException(
            message: firstMsg,
            errors: validationErrors,
            statusCode: statusCode ?? 422,
          );
        }
      }
    } catch (_) {
      // If parsing JSON fails, fall back to status code mapping
    }

    return _mapStatusCodeToException(statusCode ?? 500);
  }

  /// Map HTTP status codes with optional custom server message
  static AppException _mapStatusCodeToException(
    int statusCode, {
    String? customMessage,
    Map<String, dynamic>? errors,
  }) {
    // Defense-in-depth: scrub any internal traces or exceptions from customMessage
    if (customMessage != null && _isInternalDebugTrace(customMessage)) {
      customMessage = null;
    }
    switch (statusCode) {
      case 400:
        return AppException(
          message: customMessage ?? 'Bad request. Please verify your data.',
          statusCode: 400,
          code: 'BAD_REQUEST',
          errors: errors,
        );
      case 401:
        return UnauthorizedException(
          message: customMessage ?? ErrorMessages.invalidCredentials,
          statusCode: 401,
        );
      case 403:
        return ForbiddenException(
          message: customMessage ?? ErrorMessages.accessDenied,
          statusCode: 403,
        );
      case 404:
        return NotFoundException(
          message: customMessage ?? ErrorMessages.notFound,
          statusCode: 404,
        );
      case 409:
        return AppException(
          message: customMessage ?? ErrorMessages.conflict,
          statusCode: 409,
          code: 'CONFLICT',
          errors: errors,
        );
      case 422:
        return ValidationException(
          message: customMessage ?? ErrorMessages.validation,
          statusCode: 422,
          errors: errors,
        );
      case 429:
        return AppException(
          message: customMessage ?? ErrorMessages.tooManyRequests,
          statusCode: 429,
          code: 'TOO_MANY_REQUESTS',
        );
      case 500:
        final safeMsg =
            (customMessage != null && !_isInternalDebugTrace(customMessage))
                ? customMessage
                : ErrorMessages.serverError;
        return ServerException(
          message: safeMsg,
          statusCode: 500,
        );
      case 502:
      case 503:
      case 504:
        return AppException(
          message: ErrorMessages.serverUnavailable,
          statusCode: statusCode,
          code: 'SERVER_UNAVAILABLE',
        );
      default:
        return AppException(
          message: customMessage ?? ErrorMessages.unknown,
          statusCode: statusCode,
          code: 'HTTP_$statusCode',
          errors: errors,
        );
    }
  }

  /// Detects internal PHP, SQL, or framework exception traces
  static bool _isInternalDebugTrace(String msg) {
    final lower = msg.toLowerCase();
    return lower.contains('call to undefined') ||
        lower.contains('badmethodcallexception') ||
        lower.contains('badmethodcall') ||
        lower.contains('queryexception') ||
        lower.contains('pdoexception') ||
        lower.contains('exception') ||
        lower.contains('sqlstate') ||
        lower.contains('syntax error') ||
        lower.contains('stack trace') ||
        lower.contains('vendor/') ||
        lower.contains('vendor\\') ||
        lower.contains('illuminate\\') ||
        lower.contains('app\\models\\') ||
        lower.contains('app\\http\\') ||
        lower.contains('app\\') ||
        lower.contains('.php') ||
        lower.contains('undefined variable') ||
        lower.contains('undefined property') ||
        lower.contains('undefined method') ||
        lower.contains('uncaught ') ||
        lower.contains('fatal error');
  }
}
