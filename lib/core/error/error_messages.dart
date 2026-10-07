/// Centralized user-facing error messages to ensure UI consistency
library;

class ErrorMessages {
  ErrorMessages._();

  static const String invalidCredentials = 'Invalid email or password.';
  static const String unauthorized =
      'You are not authorized to access this account.';
  static const String accessDenied =
      'Access denied. You do not have permission for this action.';
  static const String notFound = 'Requested resource not found.';
  static const String conflict =
      'A conflict occurred with existing data. Please check your inputs.';
  static const String validation =
      'Please check the information you entered.';
  static const String tooManyRequests =
      'Too many login attempts. Please try again in a few moments.';
  static const String serverError =
      'Something went wrong on the server. Please try again later.';
  static const String serverUnavailable =
      'Server is temporarily unavailable. Please try again shortly.';
  static const String networkError =
      'Unable to connect to the server. Please check your internet connection.';
  static const String timeout =
      'The request timed out. Please check your connection and try again.';
  static const String unknown =
      'Something went wrong. Please try again.';
  static const String sessionExpired =
      'Your session has expired. Please sign in again.';

  // Inline Validation Messages
  static const String emailRequired = 'Email is required.';
  static const String emailInvalid = 'Please enter a valid email address.';
  static const String passwordRequired = 'Password is required.';
  static const String passwordTooShort = 'Password must be at least 6 characters.';
}
