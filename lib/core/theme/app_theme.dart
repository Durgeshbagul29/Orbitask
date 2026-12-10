import 'package:flutter/material.dart';
import 'package:projectchat/core/constants/app_constants.dart';
import 'package:projectchat/data/widgets/app_system_ui_overlay.dart';
import 'theme_colors.dart';

export 'theme_colors.dart';

/// Color themes selectable in Appearance settings.
enum AppColorTheme {
  purple('Royal Purple', 'purple', Color(0xFF6D5BD0)),
  blue('Electric Blue', 'blue', Color(0xFF2563EB));

  const AppColorTheme(this.label, this.key, this.swatch);
  final String label;
  final String key;
  final Color swatch;

  static AppColorTheme fromName(String? name) {
    if (name == null || name.isEmpty) return AppColorTheme.purple;
    for (final option in AppColorTheme.values) {
      if (option.name == name || option.key == name) {
        return option;
      }
    }
    return AppColorTheme.purple;
  }
}

/// Bundled font families selectable in Appearance settings.
enum AppFontOption {
  outfit('Outfit', 'Outfit'),
  roboto('Roboto', 'Roboto'),
  nunito('Nunito', 'Nunito'),
  ptSans('PT Sans', 'PTSans');

  const AppFontOption(this.label, this.fontFamily);
  final String label;
  final String fontFamily;

  static AppFontOption fromName(String? name) {
    if (name == null || name.isEmpty) return AppFontOption.outfit;
    for (final option in AppFontOption.values) {
      if (option.name == name || option.fontFamily == name) {
        return option;
      }
    }
    return AppFontOption.outfit;
  }
}

/// Deterministic avatar color from a name, per the 8-color palette.
const List<Color> avatarPalette = [
  Color(0xFF6D5BD0),
  Color(0xFF209D77),
  Color(0xFFE08A2E),
  Color(0xFF3A7BD5),
  Color(0xFFD8434B),
  Color(0xFF8A4FD1),
  Color(0xFF1F9AA0),
  Color(0xFFC0568A),
];

Color colorForName(String name) {
  final hash = name.codeUnits.fold<int>(0, (a, b) => a + b);
  return avatarPalette[hash % avatarPalette.length];
}

Color statusColor(String status) {
  switch (status.toLowerCase().replaceAll(' ', '_')) {
    case 'to_do':
    case 'todo':
      return const Color(0xFF64748B);
    case 'in_progress':
    case 'active':
      return const Color(0xFF3A7BD5);
    case 'review':
      return const Color(0xFF8B5CF6);
    case 'testing':
      return const Color(0xFF06B6D4);
    case 'completed':
      return const Color(0xFF209D77);
    case 'blocked':
      return const Color(0xFFEF4444);
    case 'planning':
      return const Color(0xFF9C97B3);
    case 'delayed':
      return const Color(0xFFD8434B);
    case 'on_hold':
      return const Color(0xFFE08A2E);
    default:
      return const Color(0xFF9C97B3);
  }
}

Color priorityColor(String priority) {
  switch (priority.toLowerCase().trim()) {
    case 'low':
      return const Color(0xFF3A7BD5);
    case 'medium':
      return const Color(0xFFE08A2E);
    case 'high':
      return const Color(0xFFD8434B);
    case 'urgent':
    case 'critical':
      return const Color(0xFF9A1F27);
    default:
      return const Color(0xFF9C97B3);
  }
}

/// Constructs ThemeData configured with AppColors ThemeExtension and Material3 styles
ThemeData buildTheme([
  AppColors? colors,
  Brightness brightness = Brightness.light,
  String? themeChoice,
  AppFontOption fontOption = AppFontOption.outfit,
]) {
  final choice = themeChoice ?? AppConstants.themeChoice;
  final c =
      colors ?? ThemeColors.get(themeChoice: choice, brightness: brightness);
  final fontFamily = fontOption.fontFamily;

  final base = ThemeData(
    brightness: brightness,
    fontFamily: fontFamily,
    useMaterial3: true,
  );

  final colorScheme = ColorScheme.fromSeed(
    seedColor: c.accent,
    brightness: brightness,
  ).copyWith(
    brightness: brightness,
    primary: c.accent,
    onPrimary: Colors.white,
    primaryContainer: c.accentSoft,
    onPrimaryContainer: c.accentStrong,
    secondary: c.secondary,
    onSecondary: Colors.white,
    secondaryContainer: c.secondarySoft,
    onSecondaryContainer: c.textPrimary,
    error: c.danger,
    onError: Colors.white,
    errorContainer: c.dangerSoft,
    onErrorContainer: c.danger,
    surface: c.surface,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textMuted,
    outline: c.border,
    outlineVariant: c.border,
  );

  final textTheme = base.textTheme.apply(
    fontFamily: fontFamily,
    bodyColor: c.textPrimary,
    displayColor: c.textPrimary,
  );

  final primaryTextTheme = base.primaryTextTheme.apply(
    fontFamily: fontFamily,
    bodyColor: c.textPrimary,
    displayColor: c.textPrimary,
  );

  return base.copyWith(
    scaffoldBackgroundColor: c.pageBg,
    colorScheme: colorScheme,
    textTheme: textTheme,
    primaryTextTheme: primaryTextTheme,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.accent,
      selectionColor: c.accent.withValues(alpha: 0.22),
      selectionHandleColor: c.accent,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.white;
        return c.textMuted;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return c.accent;
        return c.border;
      }),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return c.accent;
        return Colors.transparent;
      }),
      checkColor: const WidgetStatePropertyAll(Colors.white),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return c.accent;
        return c.textMuted;
      }),
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (BuildContext context) => const Icon(
        Icons.arrow_back_ios_new_rounded,
        size: 20,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.surface,
      foregroundColor: c.textPrimary,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: AppSystemUiOverlay.getOverlayStyle(
        isDark: brightness == Brightness.dark,
        navigationBarColor: c.surface,
        navigationBarDividerColor: c.border,
      ),
      titleTextStyle: TextStyle(
        fontFamily: fontFamily,
        color: c.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      toolbarTextStyle: TextStyle(
        fontFamily: fontFamily,
        color: c.textPrimary,
        fontSize: 14,
      ),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: c.border),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: c.surface,
      selectedItemColor: c.accent,
      unselectedItemColor: c.textMuted,
      selectedLabelStyle: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w500,
        fontSize: 12,
      ),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      showUnselectedLabels: true,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: c.accent,
      unselectedLabelColor: c.textMuted,
      indicatorColor: c.accent,
      labelStyle: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w500,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontFamily: fontFamily,
        color: c.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: TextStyle(
        fontFamily: fontFamily,
        color: c.textMuted,
        fontSize: 14,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      textStyle: TextStyle(
        fontFamily: fontFamily,
        color: c.textPrimary,
        fontSize: 14,
      ),
    ),
    dividerColor: c.border,
    dividerTheme: DividerThemeData(
      color: c.border,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.accent,
      foregroundColor: Colors.white,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accent,
        textStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.accent,
        side: BorderSide(color: c.border),
        textStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.pageBg,
      hintStyle: TextStyle(fontFamily: fontFamily, color: c.textFaint),
      labelStyle: TextStyle(fontFamily: fontFamily, color: c.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c.accent, width: 1.4),
      ),
    ),
    extensions: [c],
  );
}

/// Allows reading AppColors back out of the current Theme via context:
/// `context.colors.accent`
extension AppColorsContextX on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
