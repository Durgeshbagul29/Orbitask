import 'package:flutter/material.dart';
import 'package:projectchat/core/constants/app_constants.dart';

/// Central color tokens and ThemeExtension for ProjectChat.
class AppColors extends ThemeExtension<AppColors> {
  final Color railBg;
  final Color railHover;
  final Color railTextInactive;
  final Color railTextActive;
  final Color accent;
  final Color accentStrong;
  final Color accentSoft;
  final Color secondary;
  final Color secondarySoft;
  final Color danger;
  final Color dangerSoft;
  final Color info;
  final Color pageBg;
  final Color surface;
  final Color textPrimary;
  final Color textMuted;
  final Color textFaint;
  final Color border;
  final Color chatBubbleSend;
  final Color chatBubbleSendText;
  final bool isDark;

  const AppColors({
    required this.railBg,
    required this.railHover,
    required this.railTextInactive,
    required this.railTextActive,
    required this.accent,
    required this.accentStrong,
    required this.accentSoft,
    required this.secondary,
    required this.secondarySoft,
    required this.danger,
    required this.dangerSoft,
    required this.info,
    required this.pageBg,
    required this.surface,
    required this.textPrimary,
    required this.textMuted,
    required this.textFaint,
    required this.border,
    Color? chatBubbleSend,
    Color? chatBubbleSendText,
    this.isDark = false,
  })  : chatBubbleSend = chatBubbleSend ?? accentSoft,
        chatBubbleSendText = chatBubbleSendText ??
            (isDark ? const Color(0xFFFFFFFF) : accentStrong);

  // Semantic getters for modern theme consumption
  Color get primary => accent;
  Color get primaryDark => accentStrong;
  Color get primaryLight => chatBubbleSend;
  Color get card => surface;
  Color get textSecondary => textMuted;
  Color get disabled => textFaint;
  Color get success => accent;
  Color get warning => secondary;
  Color get error => danger;
  Color get errorSoft => dangerSoft;
  Color get background => pageBg;
  Color get borderLight => border;

  // Dedicated Chat Bubble Tokens for Sent / Outgoing Messages
  Color get sendBubble => chatBubbleSend;
  Color get sendBubbleText => chatBubbleSendText;
  Color get chatBubbleMe => chatBubbleSend;
  Color get chatBubbleMeText => chatBubbleSendText;

  // Active theme choice synced at runtime by AppState
  static String activeThemeChoice = AppConstants.themeChoice;

  static AppColors get light => ThemeColors.get(
        themeChoice: activeThemeChoice,
        brightness: Brightness.light,
      );

  static AppColors get dark => ThemeColors.get(
        themeChoice: activeThemeChoice,
        brightness: Brightness.dark,
      );

  // Direct aliases to theme variants
  static const currentLight = ThemeColors.currentLight;
  static const currentDark = ThemeColors.currentDark;
  static const logoLight = ThemeColors.logoLight;
  static const logoDark = ThemeColors.logoDark;

  @override
  AppColors copyWith({
    Color? railBg,
    Color? railHover,
    Color? railTextInactive,
    Color? railTextActive,
    Color? accent,
    Color? accentStrong,
    Color? accentSoft,
    Color? secondary,
    Color? secondarySoft,
    Color? danger,
    Color? dangerSoft,
    Color? info,
    Color? pageBg,
    Color? surface,
    Color? textPrimary,
    Color? textMuted,
    Color? textFaint,
    Color? border,
    Color? chatBubbleSend,
    Color? chatBubbleSendText,
    bool? isDark,
  }) =>
      AppColors(
        railBg: railBg ?? this.railBg,
        railHover: railHover ?? this.railHover,
        railTextInactive: railTextInactive ?? this.railTextInactive,
        railTextActive: railTextActive ?? this.railTextActive,
        accent: accent ?? this.accent,
        accentStrong: accentStrong ?? this.accentStrong,
        accentSoft: accentSoft ?? this.accentSoft,
        secondary: secondary ?? this.secondary,
        secondarySoft: secondarySoft ?? this.secondarySoft,
        danger: danger ?? this.danger,
        dangerSoft: dangerSoft ?? this.dangerSoft,
        info: info ?? this.info,
        pageBg: pageBg ?? this.pageBg,
        surface: surface ?? this.surface,
        textPrimary: textPrimary ?? this.textPrimary,
        textMuted: textMuted ?? this.textMuted,
        textFaint: textFaint ?? this.textFaint,
        border: border ?? this.border,
        chatBubbleSend: chatBubbleSend ?? this.chatBubbleSend,
        chatBubbleSendText: chatBubbleSendText ?? this.chatBubbleSendText,
        isDark: isDark ?? this.isDark,
      );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      railBg: Color.lerp(railBg, other.railBg, t) ?? railBg,
      railHover: Color.lerp(railHover, other.railHover, t) ?? railHover,
      railTextInactive:
          Color.lerp(railTextInactive, other.railTextInactive, t) ??
              railTextInactive,
      railTextActive:
          Color.lerp(railTextActive, other.railTextActive, t) ?? railTextActive,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentStrong:
          Color.lerp(accentStrong, other.accentStrong, t) ?? accentStrong,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      secondary: Color.lerp(secondary, other.secondary, t) ?? secondary,
      secondarySoft:
          Color.lerp(secondarySoft, other.secondarySoft, t) ?? secondarySoft,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t) ?? dangerSoft,
      info: Color.lerp(info, other.info, t) ?? info,
      pageBg: Color.lerp(pageBg, other.pageBg, t) ?? pageBg,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      textFaint: Color.lerp(textFaint, other.textFaint, t) ?? textFaint,
      border: Color.lerp(border, other.border, t) ?? border,
      chatBubbleSend:
          Color.lerp(chatBubbleSend, other.chatBubbleSend, t) ?? chatBubbleSend,
      chatBubbleSendText:
          Color.lerp(chatBubbleSendText, other.chatBubbleSendText, t) ??
              chatBubbleSendText,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

/// Central Theme Palettes: Supporting both 'current' and 'logo' themes
class ThemeColors {
  ThemeColors._();

  // ==========================================
  // 1. Current Theme (Preserved Exactly)
  // ==========================================
  static const currentLight = AppColors(
    railBg: Color(0xFF211B2E),
    railHover: Color(0xFF2C2440),
    railTextInactive: Color(0xFFB7AFCB),
    railTextActive: Color(0xFFFFFFFF),
    accent: Color(0xFF209D77),
    accentStrong: Color(0xFF187F60),
    accentSoft: Color(0xFFE3F5EE),
    secondary: Color(0xFFE08A2E),
    secondarySoft: Color(0xFFFCEEDC),
    danger: Color(0xFFD8434B),
    dangerSoft: Color(0xFFFBE7E8),
    info: Color(0xFF3A7BD5),
    pageBg: Color(0xFFF5F4FA),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1C1830),
    textMuted: Color(0xFF6C6683),
    textFaint: Color(0xFF9C97B3),
    border: Color(0xFFE6E3F0),
    chatBubbleSend: Color(0xFFCCEBDD),
    chatBubbleSendText: Color(0xFF064E3B),
    isDark: false,
  );

  static const currentDark = AppColors(
    railBg: Color(0xFF14101D),
    railHover: Color(0xFF221A30),
    railTextInactive: Color(0xFF867E9C),
    railTextActive: Color(0xFFFFFFFF),
    accent: Color(0xFF209D77),
    accentStrong: Color(0xFF187F60),
    accentSoft: Color(0xFF16382C),
    secondary: Color(0xFFE08A2E),
    secondarySoft: Color(0xFF382613),
    danger: Color(0xFFD8434B),
    dangerSoft: Color(0xFF3B1A1C),
    info: Color(0xFF3A7BD5),
    pageBg: Color(0xFF110E1B),
    surface: Color(0xFF1D182B),
    textPrimary: Color(0xFFF3F0FA),
    textMuted: Color(0xFFA59EB8),
    textFaint: Color(0xFF706A83),
    border: Color(0xFF2E2741),
    chatBubbleSend: Color(0xFF045840),
    chatBubbleSendText: Color(0xFFFFFFFF),
    isDark: true,
  );

  // ==========================================
  // 2. Logo-Based Theme (Derived from ProjectChat Logo)
  // ==========================================
  static const logoLight = AppColors(
    railBg: Color(0xFF1E1530),
    railHover: Color(0xFF2C2044),
    railTextInactive: Color(0xFFB5A9D2),
    railTextActive: Color(0xFFFFFFFF),
    // Vibrant violet/purple from the top bubble of the logo
    accent: Color(0xFF7C3AED),
    accentStrong: Color(0xFF6D28D9),
    // Soft gentle lavender from outer logo badge
    accentSoft: Color(0xFFF3E8FF),
    // Rich fuchsia/magenta from the bottom bubble of the logo
    secondary: Color(0xFFC026D3),
    secondarySoft: Color(0xFFFDF4FF),
    danger: Color(0xFFE11D48),
    dangerSoft: Color(0xFFFFE4E6),
    info: Color(0xFF2563EB),
    pageBg: Color(0xFFFBF9FE),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1E172F),
    textMuted: Color(0xFF6C6384),
    textFaint: Color(0xFF9E95B3),
    border: Color(0xFFECE7F6),
    chatBubbleSend: Color(0xFFDDD6FE),
    chatBubbleSendText: Color(0xFF3B0764),
    isDark: false,
  );

  static const logoDark = AppColors(
    railBg: Color(0xFF130E20),
    railHover: Color(0xFF201734),
    railTextInactive: Color(0xFF867E9C),
    railTextActive: Color(0xFFFFFFFF),
    // Luminous purple for dark mode readability
    accent: Color(0xFFA855F7),
    accentStrong: Color(0xFFC084FC),
    accentSoft: Color(0xFF2E1065),
    // Luminous fuchsia secondary
    secondary: Color(0xFFE879F9),
    secondarySoft: Color(0xFF3B0764),
    danger: Color(0xFFFB7185),
    dangerSoft: Color(0xFF4C0519),
    info: Color(0xFF60A5FA),
    pageBg: Color(0xFF0F0B18),
    surface: Color(0xFF191328),
    textPrimary: Color(0xFFF5F3FF),
    textMuted: Color(0xFFA79EBE),
    textFaint: Color(0xFF716888),
    border: Color(0xFF2B213F),
    chatBubbleSend: Color(0xFF2E1065),
    chatBubbleSendText: Color(0xFFF5F3FF),
    isDark: true,
  );

  // ==========================================
  // 3. Royal Purple Theme (#6D5BD0)
  // ==========================================
  static const purpleLight = AppColors(
    railBg: Color(0xFF1F1A2E),
    railHover: Color(0xFF2D2644),
    railTextInactive: Color(0xFFB8B0CE),
    railTextActive: Color(0xFFFFFFFF),
    accent: Color(0xFF6D5BD0),
    accentStrong: Color(0xFF5746B8),
    accentSoft: Color(0xFFEFEDFC),
    secondary: Color(0xFF209D77),
    secondarySoft: Color(0xFFE3F5EE),
    danger: Color(0xFFD8434B),
    dangerSoft: Color(0xFFFBE7E8),
    info: Color(0xFF2563EB),
    pageBg: Color(0xFFF8F7FC),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1C1830),
    textMuted: Color(0xFF6C6683),
    textFaint: Color(0xFF9C97B3),
    border: Color(0xFFE7E4F3),
    chatBubbleSend: Color(0xFFE0DCFA),
    chatBubbleSendText: Color(0xFF2E226B),
    isDark: false,
  );

  static const purpleDark = AppColors(
    railBg: Color(0xFF13101D),
    railHover: Color(0xFF211B33),
    railTextInactive: Color(0xFF88809E),
    railTextActive: Color(0xFFFFFFFF),
    accent: Color(0xFF8B7AE8),
    accentStrong: Color(0xFFA799F2),
    accentSoft: Color(0xFF28204B),
    secondary: Color(0xFF34B88F),
    secondarySoft: Color(0xFF14352B),
    danger: Color(0xFFFB7185),
    dangerSoft: Color(0xFF4C0519),
    info: Color(0xFF60A5FA),
    pageBg: Color(0xFF0F0D18),
    surface: Color(0xFF1A1627),
    textPrimary: Color(0xFFF4F2FC),
    textMuted: Color(0xFFA6A0BC),
    textFaint: Color(0xFF706986),
    border: Color(0xFF2C2540),
    chatBubbleSend: Color(0xFF362A69),
    chatBubbleSendText: Color(0xFFF4F2FC),
    isDark: true,
  );

  // ==========================================
  // 4. Electric Blue Theme (#2563EB)
  // ==========================================
  static const blueLight = AppColors(
    railBg: Color(0xFF131F38),
    railHover: Color(0xFF1D2E52),
    railTextInactive: Color(0xFFA7B8D9),
    railTextActive: Color(0xFFFFFFFF),
    accent: Color(0xFF2563EB),
    accentStrong: Color(0xFF1D4ED8),
    accentSoft: Color(0xFFEFF6FF),
    secondary: Color(0xFF0EA5E9),
    secondarySoft: Color(0xFFE0F2FE),
    danger: Color(0xFFD8434B),
    dangerSoft: Color(0xFFFBE7E8),
    info: Color(0xFF2563EB),
    pageBg: Color(0xFFF6F9FE),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF132038),
    textMuted: Color(0xFF5C6B85),
    textFaint: Color(0xFF8F9DB5),
    border: Color(0xFFE2E9F5),
    chatBubbleSend: Color(0xFFDBEAFE),
    chatBubbleSendText: Color(0xFF1E3A8A),
    isDark: false,
  );

  static const blueDark = AppColors(
    railBg: Color(0xFF0D1526),
    railHover: Color(0xFF172440),
    railTextInactive: Color(0xFF7D90B2),
    railTextActive: Color(0xFFFFFFFF),
    accent: Color(0xFF3B82F6),
    accentStrong: Color(0xFF60A5FA),
    accentSoft: Color(0xFF172B4D),
    secondary: Color(0xFF38BDF8),
    secondarySoft: Color(0xFF112D3E),
    danger: Color(0xFFFB7185),
    dangerSoft: Color(0xFF4C0519),
    info: Color(0xFF60A5FA),
    pageBg: Color(0xFF0B111E),
    surface: Color(0xFF141D2F),
    textPrimary: Color(0xFFF1F5FB),
    textMuted: Color(0xFF98A7C2),
    textFaint: Color(0xFF637391),
    border: Color(0xFF23304A),
    chatBubbleSend: Color(0xFF1E3A6E),
    chatBubbleSendText: Color(0xFFF1F5FB),
    isDark: true,
  );

  /// Resolves the active theme based on [themeChoice] and [brightness].
  static AppColors get({
    String themeChoice = AppConstants.themeChoice,
    Brightness brightness = Brightness.light,
  }) {
    final isDark = brightness == Brightness.dark;
    switch (themeChoice.toLowerCase().trim()) {
      case 'blue':
        return isDark ? blueDark : blueLight;
      case 'logo':
        return isDark ? logoDark : logoLight;
      case 'current':
        return isDark ? currentDark : currentLight;
      case 'purple':
      default:
        return isDark ? purpleDark : purpleLight;
    }
  }
}
