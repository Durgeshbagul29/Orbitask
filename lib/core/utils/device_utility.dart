import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:projectchat/core/utils/app_toast.dart';

/// Device and screen utility helpers for responsive layout and system UI management.
class AppDeviceHelpers {
  AppDeviceHelpers._();

  static BuildContext? get _context => AppToast.navigatorKey.currentContext;

  /// Hide keyboard if open
  static void hideKeyboard([BuildContext? context]) {
    final ctx = context ?? _context;
    if (ctx != null) {
      FocusScope.of(ctx).requestFocus(FocusNode());
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  /// Set Status Bar Color dynamically
  static void setStatusBarColor(Color color) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(statusBarColor: color),
    );
  }

  /// Check if device is in Landscape Orientation
  static bool isLandscapeOrientation([BuildContext? context]) {
    final ctx = context ?? _context;
    if (ctx == null) return false;
    final viewInsets = View.of(ctx).viewInsets;
    return viewInsets.bottom == 0;
  }

  /// Check if device is in Portrait Orientation
  static bool isPortraitOrientation([BuildContext? context]) {
    final ctx = context ?? _context;
    if (ctx == null) return true;
    final viewInsets = View.of(ctx).viewInsets;
    return viewInsets.bottom != 0;
  }

  /// Enable / Disable Full Screen (immersive sticky vs edgeToEdge)
  static void setFullScreen(bool enable) {
    SystemChrome.setEnabledSystemUIMode(
      enable ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  /// Screen Dimensions
  static double getScreenHeight([BuildContext? context]) {
    final ctx = context ?? _context;
    return ctx != null ? MediaQuery.of(ctx).size.height : 0.0;
  }

  static double getScreenWidth([BuildContext? context]) {
    final ctx = context ?? _context;
    return ctx != null ? MediaQuery.of(ctx).size.width : 0.0;
  }

  static double getPixelRatio([BuildContext? context]) {
    final ctx = context ?? _context;
    return ctx != null ? MediaQuery.of(ctx).devicePixelRatio : 1.0;
  }

  /// Status Bar Height (Top Safe Inset)
  static double getStatusBarHeight([BuildContext? context]) {
    final ctx = context ?? _context;
    return ctx != null ? MediaQuery.of(ctx).padding.top : 0.0;
  }

  /// Bottom Inset (Bottom Navigation / Gesture Bar Height)
  static double getBottomSafeAreaHeight([BuildContext? context]) {
    final ctx = context ?? _context;
    return ctx != null ? MediaQuery.of(ctx).padding.bottom : 0.0;
  }

  static double getBottomNavigationBarHeight() => kBottomNavigationBarHeight;

  static double getAppBarHeight() => kToolbarHeight;

  /// Keyboard
  static double getKeyboardHeight([BuildContext? context]) {
    final ctx = context ?? _context;
    return ctx != null ? MediaQuery.of(ctx).viewInsets.bottom : 0.0;
  }

  static bool isKeyboardVisible([BuildContext? context]) {
    final ctx = context ?? _context;
    if (ctx == null) return false;
    return View.of(ctx).viewInsets.bottom > 0;
  }

  /// Device Info
  static bool isPhysicalDevice() {
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// Vibrate device
  static void vibrate(Duration duration) {
    HapticFeedback.vibrate();
    Future.delayed(duration, () => HapticFeedback.vibrate());
  }

  /// Preferred Orientation
  static Future<void> setPreferredOrientations(
    List<DeviceOrientation> orientations,
  ) async {
    await SystemChrome.setPreferredOrientations(orientations);
  }

  /// Status Bar Controls
  static void hideStatusBar() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
  }

  static void showStatusBar() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
  }

  /// Platform Checks
  static bool isIOS() => !kIsWeb && Platform.isIOS;
  static bool isAndroid() => !kIsWeb && Platform.isAndroid;
}
