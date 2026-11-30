import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:projectchat/core/theme/theme_colors.dart';

/// Reusable widget to manage edge-to-edge status bar & navigation bar overlays.
class AppSystemUiOverlay extends StatelessWidget {
  const AppSystemUiOverlay({
    super.key,
    required this.child,
    this.statusBarColor,
    this.statusBarIconBrightness,
    this.navigationBarColor,
    this.navigationBarIconBrightness,
    this.navigationBarDividerColor,
  });

  final Widget child;
  final Color? statusBarColor;
  final Brightness? statusBarIconBrightness;
  final Color? navigationBarColor;
  final Brightness? navigationBarIconBrightness;
  final Color? navigationBarDividerColor;

  /// Returns standard edge-to-edge overlay style based on dark mode & theme tokens.
  static SystemUiOverlayStyle getOverlayStyle({
    required bool isDark,
    Color? statusBarColor,
    Brightness? statusBarIconBrightness,
    Color? navigationBarColor,
    Brightness? navigationBarIconBrightness,
    Color? navigationBarDividerColor,
  }) {
    // Theme-matched default navigation bar colors
    final defaultNavColor = isDark ? const Color(0xFF1D182B) : const Color(0xFFFFFFFF);
    final defaultDividerColor = isDark ? const Color(0xFF2E2741) : const Color(0xFFECE7F6);

    return SystemUiOverlayStyle(
      statusBarColor: statusBarColor ?? Colors.transparent,
      statusBarIconBrightness:
          statusBarIconBrightness ?? (isDark ? Brightness.light : Brightness.dark),
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: navigationBarColor ?? defaultNavColor,
      systemNavigationBarIconBrightness:
          navigationBarIconBrightness ?? (isDark ? Brightness.light : Brightness.dark),
      systemNavigationBarDividerColor: navigationBarDividerColor ?? defaultDividerColor,
      systemNavigationBarContrastEnforced: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = theme.extension<AppColors>() ??
        (isDark ? AppColors.dark : AppColors.light);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: getOverlayStyle(
        isDark: isDark,
        statusBarColor: statusBarColor,
        statusBarIconBrightness: statusBarIconBrightness,
        navigationBarColor: navigationBarColor ?? colors.surface,
        navigationBarIconBrightness:
            navigationBarIconBrightness ?? (isDark ? Brightness.light : Brightness.dark),
        navigationBarDividerColor:
            navigationBarDividerColor ?? colors.border,
      ),
      child: child,
    );
  }
}
