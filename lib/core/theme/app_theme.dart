import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import 'theme_colors.dart';

/// Constructs ThemeData configured with AppColors ThemeExtension and Material3 styles
ThemeData buildTheme([
  AppColors? colors,
  Brightness brightness = Brightness.light,
  String? themeChoice,
]) {
  final choice = themeChoice ?? AppConstants.themeChoice;
  final c = colors ?? ThemeColors.get(themeChoice: choice, brightness: brightness);

  final base = ThemeData(
    brightness: brightness,
    fontFamily: 'Outfit',
    useMaterial3: true,
  );

  return base.copyWith(
    scaffoldBackgroundColor: c.pageBg,
    colorScheme: base.colorScheme.copyWith(
      brightness: brightness,
      primary: c.accent,
      secondary: c.secondary,
      error: c.danger,
      surface: c.surface,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: 'Outfit',
      bodyColor: c.textPrimary,
      displayColor: c.textPrimary,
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
      titleTextStyle: TextStyle(
        color: c.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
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
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      showUnselectedLabels: true,
    ),
    dividerColor: c.border,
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
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.pageBg,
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
