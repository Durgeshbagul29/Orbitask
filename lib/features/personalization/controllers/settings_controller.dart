import 'dart:io';
import 'package:flutter/material.dart';
import 'package:projectchat/app/app_state.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/storage/session_manager.dart';
import '../../auth/models/user_model.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../models/preferences_model.dart';
import '../models/profile_model.dart';
import '../services/settings_service.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Comprehensive controller managing Profile, Avatar, Password, and Preferences states
class SettingsController extends ChangeNotifier {
  final SettingsService _service;

  SettingsController({SettingsService? service})
      : _service = service ?? const SettingsService() {
    _initFromSession();
  }

  // Profile Form Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  String selectedAvatarColor = '#6D5BD0';

  // Password Form Controllers
  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Password Visibility Toggles
  bool obscureCurrent = true;
  bool obscureNew = true;
  bool obscureConfirm = true;

  // Preferences
  PreferencesModel preferences = PreferencesModel.fromStorage();

  // Loading States
  bool _isProfileSaving = false;
  bool _isAvatarUploading = false;
  bool _isAvatarRemoving = false;
  bool _isPasswordSaving = false;
  bool _isPreferencesSaving = false;

  // Error States
  String? _profileError;
  String? _passwordError;
  final Map<String, String> _passwordFieldErrors = {};

  // Getters
  bool get isProfileSaving => _isProfileSaving;
  bool get isAvatarUploading => _isAvatarUploading;
  bool get isAvatarRemoving => _isAvatarRemoving;
  bool get isPasswordSaving => _isPasswordSaving;
  bool get isPreferencesSaving => _isPreferencesSaving;
  String? get profileError => _profileError;
  String? get passwordError => _passwordError;
  Map<String, String> get passwordFieldErrors => _passwordFieldErrors;

  UserModel? get currentUser => SessionManager.instance.currentUser;

  /// Palette of 8 harmonious avatar colors
  static const List<String> avatarColorPalette = [
    '#6D5BD0',
    '#209D77',
    '#E08A2E',
    '#3A7BD5',
    '#D8434B',
    '#8A4FD1',
    '#1F9AA0',
    '#C0568A',
  ];

  void _initFromSession() {
    final user = currentUser;
    if (user != null) {
      nameController.text = user.name;
      usernameController.text = user.username;
      emailController.text = user.email;
      titleController.text = user.title;
      phoneController.text = user.phone;
      if (user.avatarColor != null && user.avatarColor!.isNotEmpty) {
        selectedAvatarColor = user.avatarColor!;
      }
    }
    preferences = PreferencesModel.fromStorage();
  }

  void selectAvatarColor(String hex) {
    selectedAvatarColor = hex;
    notifyListeners();
  }

  void toggleObscureCurrent() {
    obscureCurrent = !obscureCurrent;
    notifyListeners();
  }

  void toggleObscureNew() {
    obscureNew = !obscureNew;
    notifyListeners();
  }

  void toggleObscureConfirm() {
    obscureConfirm = !obscureConfirm;
    notifyListeners();
  }

  // ==========================================
  // 1. Profile Update
  // ==========================================

  Future<bool> updateProfile(BuildContext context) async {
    final name = nameController.text.trim();
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final title = titleController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty) {
      _profileError = 'Full name is required.';
      notifyListeners();
      return false;
    }
    if (username.isEmpty) {
      _profileError = 'Username is required.';
      notifyListeners();
      return false;
    }
    if (email.isEmpty ||
        !RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      _profileError = 'Please enter a valid email address.';
      notifyListeners();
      return false;
    }

    _isProfileSaving = true;
    _profileError = null;
    notifyListeners();

    try {
      final req = UpdateProfileRequest(
        name: name,
        username: username,
        title: title,
        phone: phone,
        avatarColor: selectedAvatarColor,
        email: email,
      );

      final res = await _service.updateProfile(req);

      final user = currentUser;
      if (user != null && res.data != null) {
        final updated = user.copyWith(
          name: res.data!.name,
          username: username,
          email: res.data!.email,
          title: res.data!.title,
          phone: res.data!.phone,
          avatarColor: res.data!.avatarColor,
          avatarUrl: res.data!.avatarUrl ?? user.avatarUrl,
          initials: res.data!.initials,
        );
        await SessionManager.instance.updateProfile(updated);
      }

      _isProfileSaving = false;
      notifyListeners();
      AppToast.success(res.message.isNotEmpty
          ? res.message
          : 'Profile updated successfully');
      return true;
    } on AppException catch (e) {
      _isProfileSaving = false;
      _profileError = e.message;
      notifyListeners();
      AppToast.error(e.message);
      return false;
    } catch (_) {
      _isProfileSaving = false;
      _profileError = 'Failed to update profile. Please try again.';
      notifyListeners();
      AppToast.error(_profileError!);
      return false;
    }
  }

  // ==========================================
  // 2. Avatar Upload
  // ==========================================

  Future<bool> uploadAvatar(String filePath, {String? extension}) async {
    if (_isAvatarUploading) return false;

    final file = File(filePath);
    if (!file.existsSync()) {
      AppToast.error('Selected file does not exist');
      return false;
    }

    // Validate size (max 5MB)
    final size = file.lengthSync();
    if (size > 5 * 1024 * 1024) {
      AppToast.error('Image size must be less than 5MB');
      return false;
    }

    final ext = (extension ?? filePath.split('.').last).toLowerCase();
    String mimeType = 'image/jpeg';
    if (ext == 'png') {
      mimeType = 'image/png';
    } else if (ext == 'webp') {
      mimeType = 'image/webp';
    }

    _isAvatarUploading = true;
    notifyListeners();

    try {
      final res = await _service.uploadAvatar(filePath, mimeType: mimeType);
      String? returnedUrl;

      if (res['data'] is Map<String, dynamic>) {
        final data = res['data'] as Map<String, dynamic>;
        returnedUrl = data['avatar_url']?.toString();
      }

      final user = currentUser;
      if (user != null) {
        final updated = user.copyWith(
          avatarUrl: returnedUrl ?? user.avatarUrl,
        );
        await SessionManager.instance.updateProfile(updated);
      }

      _isAvatarUploading = false;
      notifyListeners();
      AppToast.success(res['message']?.toString() ?? 'Profile photo updated');
      return true;
    } on AppException catch (e) {
      _isAvatarUploading = false;
      notifyListeners();
      AppToast.error(e.message);
      return false;
    } catch (e) {
      _isAvatarUploading = false;
      notifyListeners();
      AppToast.error('Failed to upload profile photo');
      return false;
    }
  }

  // ==========================================
  // 3. Remove Avatar
  // ==========================================

  Future<bool> removeAvatar() async {
    if (_isAvatarRemoving) return false;

    _isAvatarRemoving = true;
    notifyListeners();

    try {
      final res = await _service.removeAvatar();

      final user = currentUser;
      if (user != null) {
        // Clear avatarUrl
        final updated = UserModel(
          id: user.id,
          name: user.name,
          username: user.username,
          email: user.email,
          role: user.role,
          title: user.title,
          phone: user.phone,
          avatarColor: user.avatarColor ?? selectedAvatarColor,
          avatarUrl: null, // explicitly null
          initials: user.initials,
          status: user.status,
          lastSeenAt: user.lastSeenAt,
          projectsCount: user.projectsCount,
          tasksCount: user.tasksCount,
          issuesCount: user.issuesCount,
          unreadNotifications: user.unreadNotifications,
          permissions: user.permissions,
        );
        await SessionManager.instance.updateProfile(updated);
      }

      _isAvatarRemoving = false;
      notifyListeners();
      AppToast.success(res['message']?.toString() ?? 'Profile photo removed');
      return true;
    } on AppException catch (e) {
      _isAvatarRemoving = false;
      notifyListeners();
      AppToast.error(e.message);
      return false;
    } catch (_) {
      _isAvatarRemoving = false;
      notifyListeners();
      AppToast.error('Failed to remove profile photo');
      return false;
    }
  }

  // ==========================================
  // 4. Change Password
  // ==========================================

  Future<bool> updatePassword() async {
    final currentPassword = currentPasswordController.text;
    final newPassword = newPasswordController.text;
    final confirmPassword = confirmPasswordController.text;

    _passwordFieldErrors.clear();

    if (currentPassword.isEmpty) {
      _passwordFieldErrors['current_password'] =
          'Current password is required.';
    }
    if (newPassword.isEmpty) {
      _passwordFieldErrors['password'] = 'New password is required.';
    } else if (newPassword.length < 8) {
      _passwordFieldErrors['password'] =
          'Password must be at least 8 characters.';
    }
    if (confirmPassword.isEmpty) {
      _passwordFieldErrors['password_confirmation'] =
          'Please confirm your new password.';
    } else if (newPassword != confirmPassword) {
      _passwordFieldErrors['password_confirmation'] = 'Passwords do not match.';
    }

    if (_passwordFieldErrors.isNotEmpty) {
      _passwordError = _passwordFieldErrors.values.first;
      notifyListeners();
      return false;
    }

    _isPasswordSaving = true;
    _passwordError = null;
    notifyListeners();

    try {
      final res = await _service.updatePassword(
        currentPassword: currentPassword,
        password: newPassword,
        passwordConfirmation: confirmPassword,
      );

      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();

      _isPasswordSaving = false;
      notifyListeners();
      AppToast.success(
          res['message']?.toString() ?? 'Password updated successfully');
      return true;
    } on AppException catch (e) {
      _isPasswordSaving = false;
      if (e.errors != null) {
        e.errors!.forEach((k, v) {
          if (v is List && v.isNotEmpty) {
            _passwordFieldErrors[k] = v.first.toString();
          } else if (v is String) {
            _passwordFieldErrors[k] = v;
          }
        });
      }
      _passwordError = e.firstValidationError ?? e.message;
      notifyListeners();
      AppToast.error(_passwordError!);
      return false;
    } catch (_) {
      _isPasswordSaving = false;
      _passwordError = 'Failed to update password. Please try again.';
      notifyListeners();
      AppToast.error(_passwordError!);
      return false;
    }
  }

  // ==========================================
  // 5. Preferences Management
  // ==========================================

  Future<void> setTheme(String theme, BuildContext context) async {
    preferences = preferences.copyWith(theme: theme);
    await preferences.saveToStorage();
    if (context.mounted) {
      AppStateScope.of(context).setTheme(theme);
    }
    notifyListeners();
    _syncPreferences();
  }

  Future<void> setFontOption(AppFontOption font, BuildContext context) async {
    preferences = preferences.copyWith(fontOption: font.name);
    await preferences.saveToStorage();
    if (context.mounted) {
      AppStateScope.of(context).setFontOption(font);
    }
    notifyListeners();
  }

  Future<void> setColorTheme(AppColorTheme colorTheme, BuildContext context) async {
    preferences = preferences.copyWith(colorTheme: colorTheme.key);
    await preferences.saveToStorage();
    if (context.mounted) {
      AppStateScope.of(context).setColorTheme(colorTheme);
    }
    notifyListeners();
  }

  Future<void> toggleEmailNotifications(bool val) async {
    preferences = preferences.copyWith(notificationsEmail: val);
    await preferences.saveToStorage();
    notifyListeners();
    _syncPreferences();
  }

  Future<void> toggleBrowserNotifications(bool val) async {
    preferences = preferences.copyWith(notificationsBrowser: val);
    await preferences.saveToStorage();
    notifyListeners();
    _syncPreferences();
  }

  Future<void> toggleTaskNotifications(bool val) async {
    preferences = preferences.copyWith(taskNotifications: val);
    await preferences.saveToStorage();
    notifyListeners();
    _syncPreferences();
  }

  Future<void> toggleSoundNotifications(bool val) async {
    preferences = preferences.copyWith(soundNotifications: val);
    await preferences.saveToStorage();
    notifyListeners();
    _syncPreferences();
  }

  Future<void> toggleDesktopNotifications(bool val) async {
    preferences = preferences.copyWith(desktopNotifications: val);
    await preferences.saveToStorage();
    notifyListeners();
    _syncPreferences();
  }

  Future<void> toggleWeeklySummary(bool val) async {
    preferences = preferences.copyWith(weeklySummary: val);
    await preferences.saveToStorage();
    notifyListeners();
    _syncPreferences();
  }

  Future<void> setTaskViewMode(String mode) async {
    preferences = preferences.copyWith(taskViewMode: mode);
    await preferences.saveToStorage();
    notifyListeners();
    _syncPreferences();
  }

  Future<void> setCompactSidebar(bool val, BuildContext context) async {
    preferences = preferences.copyWith(compactSidebar: val);
    await preferences.saveToStorage();
    if (context.mounted) {
      AppStateScope.of(context).setCompactSidebar(val);
    }
    notifyListeners();
    _syncPreferences();
  }

  Future<void> _syncPreferences() async {
    _isPreferencesSaving = true;
    notifyListeners();
    try {
      final updated = await _service.updatePreferences(preferences);
      preferences = updated;
      await preferences.saveToStorage();
    } catch (_) {
      // Keep optimistic UI state saved locally
    } finally {
      _isPreferencesSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    titleController.dispose();
    phoneController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
