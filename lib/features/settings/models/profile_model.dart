/// Profile update request and response models matching OrbiTask API v1
class UpdateProfileRequest {
  final String name;
  final String username;
  final String title;
  final String phone;
  final String avatarColor;
  final String email;

  const UpdateProfileRequest({
    required this.name,
    required this.username,
    required this.title,
    required this.phone,
    required this.avatarColor,
    required this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name.trim(),
      'username': username.trim(),
      'title': title.trim(),
      'phone': phone.trim(),
      'avatar_color': avatarColor.trim(),
      'email': email.trim(),
    };
  }
}

class ProfileUpdateResponse {
  final bool success;
  final String message;
  final ProfileData? data;

  const ProfileUpdateResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ProfileUpdateResponse.fromJson(Map<String, dynamic> json) {
    return ProfileUpdateResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic>
          ? ProfileData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ProfileData {
  final dynamic id;
  final String name;
  final String email;
  final String title;
  final String phone;
  final String avatarColor;
  final String? avatarUrl;
  final String initials;

  const ProfileData({
    required this.id,
    required this.name,
    required this.email,
    required this.title,
    required this.phone,
    required this.avatarColor,
    this.avatarUrl,
    required this.initials,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    return ProfileData(
      id: json['id'],
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      avatarColor: json['avatar_color']?.toString() ?? '#6D5BD0',
      avatarUrl: json['avatar_url']?.toString(),
      initials: json['initials']?.toString() ?? 'U',
    );
  }
}
