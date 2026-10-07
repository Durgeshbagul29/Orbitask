/// Login API Request Body
class LoginRequest {
  final String email;
  final String password;
  final String deviceName;

  const LoginRequest({
    required this.email,
    required this.password,
    required this.deviceName,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email.trim(),
      'password': password,
      'device_name': deviceName.trim(),
    };
  }
}
