import 'package:get_storage/get_storage.dart';

/// User Preferences Model handling both request payload mapping
/// and OrbiTask backend response structure
class PreferencesModel {
  final String theme; // 'light', 'dark', 'system'
  final String colorTheme; // 'purple', 'blue'
  final String fontOption; // 'outfit', 'roboto', 'nunito', 'ptSans'
  final bool notificationsEmail;
  final bool notificationsBrowser;
  final bool taskNotifications;
  final bool soundNotifications;
  final bool desktopNotifications;
  final bool weeklySummary;
  final String taskViewMode; // 'kanban', 'list'
  final bool compactSidebar;

  const PreferencesModel({
    this.theme = 'system',
    this.colorTheme = 'purple',
    this.fontOption = 'outfit',
    this.notificationsEmail = true,
    this.notificationsBrowser = true,
    this.taskNotifications = true,
    this.soundNotifications = true,
    this.desktopNotifications = true,
    this.weeklySummary = false,
    this.taskViewMode = 'kanban',
    this.compactSidebar = false,
  });

  /// Builds request payload expected by PUT /settings/preferences
  Map<String, dynamic> toRequestBody() {
    return {
      'theme': theme,
      'notifications_email': notificationsEmail,
      'notifications_browser': notificationsBrowser,
      'task_view_mode': taskViewMode,
      'compact_sidebar': compactSidebar,
    };
  }

  /// Parses OrbiTask response data from PUT /settings/preferences:
  /// {
  ///   "email_notifications": false,
  ///   "sound_notifications": false,
  ///   "desktop_notifications": false,
  ///   "task_notifications": false,
  ///   "weekly_summary": false
  /// }
  PreferencesModel copyWithApiResponse(Map<String, dynamic> data) {
    bool parseBool(dynamic val, bool fallback) {
      if (val is bool) return val;
      if (val is num) return val == 1;
      if (val is String) return val.toLowerCase() == 'true' || val == '1';
      return fallback;
    }

    return PreferencesModel(
      theme: data['theme']?.toString() ?? theme,
      colorTheme: data['color_theme']?.toString() ?? colorTheme,
      fontOption: data['font_option']?.toString() ?? fontOption,
      notificationsEmail: parseBool(
        data['email_notifications'] ?? data['notifications_email'],
        notificationsEmail,
      ),
      notificationsBrowser: parseBool(
        data['desktop_notifications'] ?? data['notifications_browser'],
        notificationsBrowser,
      ),
      taskNotifications: parseBool(
        data['task_notifications'],
        taskNotifications,
      ),
      soundNotifications: parseBool(
        data['sound_notifications'],
        soundNotifications,
      ),
      desktopNotifications: parseBool(
        data['desktop_notifications'],
        desktopNotifications,
      ),
      weeklySummary: parseBool(
        data['weekly_summary'],
        weeklySummary,
      ),
      taskViewMode: data['task_view_mode']?.toString() ?? taskViewMode,
      compactSidebar: parseBool(
        data['compact_sidebar'],
        compactSidebar,
      ),
    );
  }

  PreferencesModel copyWith({
    String? theme,
    String? colorTheme,
    String? fontOption,
    bool? notificationsEmail,
    bool? notificationsBrowser,
    bool? taskNotifications,
    bool? soundNotifications,
    bool? desktopNotifications,
    bool? weeklySummary,
    String? taskViewMode,
    bool? compactSidebar,
  }) {
    return PreferencesModel(
      theme: theme ?? this.theme,
      colorTheme: colorTheme ?? this.colorTheme,
      fontOption: fontOption ?? this.fontOption,
      notificationsEmail: notificationsEmail ?? this.notificationsEmail,
      notificationsBrowser: notificationsBrowser ?? this.notificationsBrowser,
      taskNotifications: taskNotifications ?? this.taskNotifications,
      soundNotifications: soundNotifications ?? this.soundNotifications,
      desktopNotifications: desktopNotifications ?? this.desktopNotifications,
      weeklySummary: weeklySummary ?? this.weeklySummary,
      taskViewMode: taskViewMode ?? this.taskViewMode,
      compactSidebar: compactSidebar ?? this.compactSidebar,
    );
  }

  /// Save preferences to local GetStorage for instant offline hydration
  Future<void> saveToStorage() async {
    final box = GetStorage();
    await box.write('pref_theme', theme);
    await box.write('pref_color_theme', colorTheme);
    await box.write('app_color_theme', colorTheme);
    await box.write('pref_font_option', fontOption);
    await box.write('app_font_option', fontOption);
    await box.write('pref_notifications_email', notificationsEmail);
    await box.write('pref_notifications_browser', notificationsBrowser);
    await box.write('pref_task_notifications', taskNotifications);
    await box.write('pref_sound_notifications', soundNotifications);
    await box.write('pref_desktop_notifications', desktopNotifications);
    await box.write('pref_weekly_summary', weeklySummary);
    await box.write('pref_task_view_mode', taskViewMode);
    await box.write('pref_compact_sidebar', compactSidebar);
  }

  /// Load cached preferences from local storage
  static PreferencesModel fromStorage() {
    final box = GetStorage();
    return PreferencesModel(
      theme: box.read<String>('pref_theme') ?? 'system',
      colorTheme: box.read<String>('pref_color_theme') ??
          box.read<String>('app_color_theme') ??
          'purple',
      fontOption: box.read<String>('pref_font_option') ??
          box.read<String>('app_font_option') ??
          'outfit',
      notificationsEmail: box.read<bool>('pref_notifications_email') ?? true,
      notificationsBrowser:
          box.read<bool>('pref_notifications_browser') ?? true,
      taskNotifications: box.read<bool>('pref_task_notifications') ?? true,
      soundNotifications: box.read<bool>('pref_sound_notifications') ?? true,
      desktopNotifications:
          box.read<bool>('pref_desktop_notifications') ?? true,
      weeklySummary: box.read<bool>('pref_weekly_summary') ?? false,
      taskViewMode: box.read<String>('pref_task_view_mode') ?? 'kanban',
      compactSidebar: box.read<bool>('pref_compact_sidebar') ?? false,
    );
  }
}
