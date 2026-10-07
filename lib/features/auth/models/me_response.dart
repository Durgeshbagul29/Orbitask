import 'user_model.dart';

/// Response model for GET /auth/me
class MeResponse {
  final bool success;
  final String message;
  final UserModel user;
  final List<String> permissions;

  const MeResponse({
    required this.success,
    required this.message,
    required this.user,
    required this.permissions,
  });

  factory MeResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final userMap = data['user'] is Map<String, dynamic>
        ? data['user'] as Map<String, dynamic>
        : data;

    final permissionsList = <String>[];
    if (data['permissions'] is List) {
      for (final p in data['permissions'] as List) {
        permissionsList.add(p.toString());
      }
    } else if (userMap['permissions'] is List) {
      for (final p in userMap['permissions'] as List) {
        permissionsList.add(p.toString());
      }
    }

    final user = UserModel.fromJson(
      userMap,
      explicitPermissions: permissionsList,
    );

    return MeResponse(
      success: json['success'] == true || data['user'] != null,
      message: json['message']?.toString() ?? 'User profile retrieved',
      user: user,
      permissions: permissionsList,
    );
  }
}
