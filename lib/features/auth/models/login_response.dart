import 'user_model.dart';

/// Login API Response Model
class LoginResponse {
  final bool success;
  final String message;
  final String token;
  final String tokenType;
  final UserModel user;

  const LoginResponse({
    required this.success,
    required this.message,
    required this.token,
    required this.tokenType,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final token = data['token']?.toString() ?? '';
    final tokenType = data['token_type']?.toString() ?? 'Bearer';
    final userMap = data['user'] is Map<String, dynamic>
        ? data['user'] as Map<String, dynamic>
        : <String, dynamic>{};

    return LoginResponse(
      success: json['success'] == true || token.isNotEmpty,
      message: json['message']?.toString() ?? 'Authentication successful',
      token: token,
      tokenType: tokenType,
      user: UserModel.fromJson(userMap),
    );
  }
}
