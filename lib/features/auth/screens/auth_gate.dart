import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:projectchat/app/app_state.dart';
import 'package:projectchat/features/auth/screens/login/login_screen.dart';
import 'package:projectchat/features/auth/screens/login/onboarding_screen.dart';
import 'package:projectchat/features/video_call/services/global_call_listener_service.dart';
import '../../../core/storage/session_manager.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/app/root_shell.dart';
import '../services/auth_service.dart';

/// Application Startup Gate verifying local session, calling /auth/me,
/// and restoring role-based routing without any intermediate loading screen.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _authService = const AuthService();
  late Widget _targetScreen;

  @override
  void initState() {
    super.initState();
    _targetScreen = _determineInitialScreen();
    _refreshAuthInBackground();
  }

  Widget _determineInitialScreen() {
    final storage = GetStorage();
    final onboardingDone = storage.read('onboarding_complete') ?? false;

    if (!onboardingDone) {
      return const OnboardingScreen();
    }

    if (!SessionManager.instance.isLoggedIn) {
      return const LoginScreen();
    }

    return const RootShell();
  }

  Future<void> _refreshAuthInBackground() async {
    final storage = GetStorage();
    final onboardingDone = storage.read('onboarding_complete') ?? false;
    if (!onboardingDone || !SessionManager.instance.isLoggedIn) return;

    // Validate token & refresh profile via GET /auth/me in the background
    try {
      final meResponse = await _authService.getMe();
      if (!mounted) return;

      // Sync role into AppState
      final appState = AppStateScope.of(context);
      final role = meResponse.user.toAppUser().role;
      appState.setRole(role);
      unawaited(GlobalCallListenerService.instance.initialize());
    } catch (e) {
      // If /auth/me fails due to invalid/expired token or server error
      await GlobalCallListenerService.instance.disposeAndReset();
      await SessionManager.instance.clearSession();
      if (mounted) {
        AppToast.error('Session expired. Please sign in again.');
        setState(() {
          _targetScreen = const LoginScreen();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _targetScreen;
  }
}
