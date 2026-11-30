import 'package:projectchat/core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/preferences_model.dart';
import '../models/profile_model.dart';
import '../models/user_details_model.dart';

/// Service managing all User Settings, Profile, Password, Preferences,
/// Avatar upload/deletion, and User Details API requests.
class SettingsService {
  const SettingsService();

  /// Updates current user profile: PUT /settings/profile
  Future<ProfileUpdateResponse> updateProfile(
      UpdateProfileRequest request) async {
    final responseMap = await ApiClient.put(
      ApiEndpoints.updateProfile,
      body: request.toJson(),
      requiresAuth: true,
    );
    return ProfileUpdateResponse.fromJson(responseMap);
  }

  /// Uploads avatar photo: POST /settings/avatar (multipart/form-data)
  Future<Map<String, dynamic>> uploadAvatar(String filePath,
      {String? mimeType}) async {
    final responseMap = await ApiClient.postMultipart(
      ApiEndpoints.avatar,
      files: {'avatar': filePath},
      mimeType: mimeType,
      requiresAuth: true,
    );
    return responseMap;
  }

  /// Permanently removes avatar photo: DELETE /settings/avatar
  Future<Map<String, dynamic>> removeAvatar() async {
    final responseMap = await ApiClient.delete(
      ApiEndpoints.avatar,
      requiresAuth: true,
    );
    return responseMap;
  }

  /// Updates user password: PUT /settings/password
  Future<Map<String, dynamic>> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    final responseMap = await ApiClient.put(
      ApiEndpoints.updatePassword,
      body: {
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      requiresAuth: true,
    );
    return responseMap;
  }

  /// Updates user preferences: PUT /settings/preferences
  Future<PreferencesModel> updatePreferences(
      PreferencesModel preferences) async {
    final responseMap = await ApiClient.put(
      ApiEndpoints.updatePreferences,
      body: preferences.toRequestBody(),
      requiresAuth: true,
    );

    if (responseMap['data'] is Map<String, dynamic>) {
      return preferences.copyWithApiResponse(
        responseMap['data'] as Map<String, dynamic>,
      );
    }
    return preferences;
  }

  /// Fetches complete profile and task stats for any user: GET /users/{userId}
  Future<UserDetailsModel> getUserDetails(dynamic userId) async {
    final responseMap = await ApiClient.get(
      ApiEndpoints.userProfile(userId),
      requiresAuth: true,
    );
    return UserDetailsModel.fromJson(responseMap);
  }
}
