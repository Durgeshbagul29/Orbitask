/// Forgot Password API Response Model
class ForgotPasswordResponse {
  final bool success;
  final String message;

  const ForgotPasswordResponse({
    required this.success,
    required this.message,
  });

  factory ForgotPasswordResponse.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordResponse(
      success: json['success'] == true ||
          (json['message'] != null &&
              !json['message'].toString().toLowerCase().contains('error')),
      message: json['message']?.toString() ??
          'We have emailed your password reset link.',
    );
  }
}
