import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sarachat/core/theme/theme_colors.dart';
import 'package:sarachat/core/theme/app_theme.dart';

void main() {
  test('Current light theme colors match original exactly', () {
    const currentLight = ThemeColors.currentLight;
    expect(currentLight.accent, const Color(0xFF209D77));
    expect(currentLight.secondary, const Color(0xFFE08A2E));
    expect(currentLight.pageBg, const Color(0xFFF5F4FA));
    expect(currentLight.surface, const Color(0xFFFFFFFF));
    expect(currentLight.textPrimary, const Color(0xFF1C1830));
    expect(currentLight.border, const Color(0xFFE6E3F0));
  });

  test('Current dark theme colors match original exactly', () {
    const currentDark = ThemeColors.currentDark;
    expect(currentDark.accent, const Color(0xFF209D77));
    expect(currentDark.secondary, const Color(0xFFE08A2E));
    expect(currentDark.pageBg, const Color(0xFF110E1B));
    expect(currentDark.surface, const Color(0xFF1D182B));
    expect(currentDark.textPrimary, const Color(0xFFF3F0FA));
  });

  test('Logo light theme has proper logo-derived colors', () {
    const logoLight = ThemeColors.logoLight;
    expect(logoLight.accent, const Color(0xFF7C3AED));
    expect(logoLight.secondary, const Color(0xFFC026D3));
    expect(logoLight.accentSoft, const Color(0xFFF3E8FF));
    expect(logoLight.surface, const Color(0xFFFFFFFF));
    expect(logoLight.isDark, false);
  });

  test('Logo dark theme has proper logo-derived colors', () {
    const logoDark = ThemeColors.logoDark;
    expect(logoDark.accent, const Color(0xFFA855F7));
    expect(logoDark.secondary, const Color(0xFFE879F9));
    expect(logoDark.pageBg, const Color(0xFF0F0B18));
    expect(logoDark.surface, const Color(0xFF191328));
    expect(logoDark.isDark, true);
  });

  test('ThemeColors.get resolves correctly based on themeChoice', () {
    final currentL = ThemeColors.get(themeChoice: 'current', brightness: Brightness.light);
    expect(currentL.accent, const Color(0xFF209D77));

    final currentD = ThemeColors.get(themeChoice: 'current', brightness: Brightness.dark);
    expect(currentD.accent, const Color(0xFF209D77));

    final logoL = ThemeColors.get(themeChoice: 'logo', brightness: Brightness.light);
    expect(logoL.accent, const Color(0xFF7C3AED));

    final logoD = ThemeColors.get(themeChoice: 'logo', brightness: Brightness.dark);
    expect(logoD.accent, const Color(0xFFA855F7));
  });

  test('buildTheme generates valid ThemeData with extensions', () {
    final theme = buildTheme(null, Brightness.light, 'logo');
    expect(theme.colorScheme.primary, const Color(0xFF7C3AED));
    expect(theme.extension<AppColors>(), isNotNull);
    expect(theme.extension<AppColors>()!.accent, const Color(0xFF7C3AED));
  });
}
