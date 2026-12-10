import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/models/user.dart';
import 'package:projectchat/features/auth/models/user_model.dart';

/// App-wide state holder driving role, theme, layout, and authenticated user profile
class AppState extends ChangeNotifier {
  UserRole _activeRole;

  AppState([UserRole initialRole = UserRole.admin])
      : _activeRole = initialRole {
    AppColors.activeThemeChoice = colorTheme.key;
    SessionManager.instance.addListener(_onSessionUpdate);
  }

  factory AppState.fromStorage() {
    final storage = GetStorage();
    final savedRoleName = storage.read<String>('active_role');
    UserRole role = UserRole.admin;
    if (savedRoleName != null) {
      for (final r in UserRole.values) {
        if (r.name == savedRoleName) {
          role = r;
          break;
        }
      }
    }
    return AppState(role);
  }

  void _onSessionUpdate() {
    syncWithSession();
  }

  UserRole get activeRole => _activeRole;

  UserModel? get authUser => SessionManager.instance.currentUser;

  AppUser get currentUser {
    final user = authUser;
    if (user != null) {
      return user.toAppUser();
    }
    return const AppUser(
      id: '0',
      name: 'User',
      role: UserRole.employee,
      title: '',
      email: '',
      phone: '',
    );
  }

  bool get isAdmin => _activeRole == UserRole.admin;
  bool get isManagerPlus =>
      _activeRole == UserRole.admin || _activeRole == UserRole.manager;
  bool get isEmployee => _activeRole == UserRole.employee;

  ThemeMode get themeMode {
    final saved = GetStorage().read<String>('pref_theme') ??
        GetStorage().read<String>('app_theme') ??
        'system';
    if (saved == 'dark') return ThemeMode.dark;
    if (saved == 'light') return ThemeMode.light;
    return ThemeMode.system;
  }

  void setTheme(String theme) {
    GetStorage().write('pref_theme', theme);
    GetStorage().write('app_theme', theme);
    notifyListeners();
  }

  AppFontOption get fontOption {
    final saved = GetStorage().read<String>('pref_font_option') ??
        GetStorage().read<String>('app_font_option');
    return AppFontOption.fromName(saved);
  }

  void setFontOption(AppFontOption font) {
    GetStorage().write('pref_font_option', font.name);
    GetStorage().write('app_font_option', font.name);
    notifyListeners();
  }

  AppColorTheme get colorTheme {
    final saved = GetStorage().read<String>('pref_color_theme') ??
        GetStorage().read<String>('app_color_theme');
    return AppColorTheme.fromName(saved);
  }

  void setColorTheme(AppColorTheme theme) {
    GetStorage().write('pref_color_theme', theme.key);
    GetStorage().write('app_color_theme', theme.key);
    AppColors.activeThemeChoice = theme.key;
    notifyListeners();
  }

  bool get compactSidebar =>
      GetStorage().read<bool>('pref_compact_sidebar') ??
      GetStorage().read<bool>('compact_sidebar') ??
      false;

  void setCompactSidebar(bool value) {
    GetStorage().write('pref_compact_sidebar', value);
    GetStorage().write('compact_sidebar', value);
    notifyListeners();
  }

  void setRole(UserRole role) {
    _activeRole = role;
    GetStorage().write('active_role', role.name);
    notifyListeners();
  }

  void syncWithSession() {
    final user = SessionManager.instance.currentUser;
    if (user != null) {
      if (user.role == 'admin') {
        _activeRole = UserRole.admin;
      } else if (user.role == 'manager') {
        _activeRole = UserRole.manager;
      } else {
        _activeRole = UserRole.employee;
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    SessionManager.instance.removeListener(_onSessionUpdate);
    super.dispose();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context');
    return scope!.notifier!;
  }
}
