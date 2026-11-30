/// Structured Application Exception for consistent error handling across ProjectChat
library;

class AppException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;
  final Map<String, dynamic>? errors;

  const AppException({
    required this.message,
    this.statusCode,
    this.code,
    this.errors,
  });

  /// Extract the first human-readable validation error if available
  String? get firstValidationError {
    if (errors == null || errors!.isEmpty) return null;
    final firstEntry = errors!.entries.first;
    final val = firstEntry.value;
    if (val is List && val.isNotEmpty) {
      return val.first.toString();
    } else if (val is String) {
      return val;
    }
    return null;
  }

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code = 'NETWORK_ERROR',
  });
}

class TimeoutException extends AppException {
  const TimeoutException({
    required super.message,
    super.code = 'TIMEOUT_ERROR',
  });
}

class ValidationException extends AppException {
  const ValidationException({
    required super.message,
    super.statusCode = 422,
    super.code = 'VALIDATION_ERROR',
    super.errors,
  });
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({
    required super.message,
    super.statusCode = 401,
    super.code = 'UNAUTHORIZED',
  });
}

class ForbiddenException extends AppException {
  const ForbiddenException({
    required super.message,
    super.statusCode = 403,
    super.code = 'FORBIDDEN',
  });
}

class NotFoundException extends AppException {
  const NotFoundException({
    required super.message,
    super.statusCode = 404,
    super.code = 'NOT_FOUND',
  });
}

class ServerException extends AppException {
  const ServerException({
    required super.message,
    super.statusCode = 500,
    super.code = 'SERVER_ERROR',
  });
}
