import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/app/app_state.dart';
import '../../../core/storage/session_manager.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/app/root_shell.dart';
import 'package:sarachat/features/onboarding/screens/onboarding_screen.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

/// Application Startup Gate verifying local session, calling /auth/me,
/// and restoring role-based routing.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _authService = const AuthService();
  bool _isChecking = true;
  Widget? _targetScreen;

  @override
  void initState() {
    super.initState();
    _bootstrapAuth();
  }

  Future<void> _bootstrapAuth() async {
    final storage = GetStorage();
    final onboardingDone = storage.read('onboarding_complete') ?? false;

    if (!onboardingDone) {
      if (mounted) {
        setState(() {
          _isChecking = false;
          _targetScreen = const OnboardingScreen();
        });
      }
      return;
    }

    // Step 1: Check if a local session/token exists
    if (!SessionManager.instance.isLoggedIn) {
      if (mounted) {
        setState(() {
          _isChecking = false;
          _targetScreen = const LoginScreen();
        });
      }
      return;
    }

    // Step 2: Validate token & refresh profile via GET /auth/me
    try {
      final meResponse = await _authService.getMe();
      if (!mounted) return;

      // Sync role into AppState
      final appState = AppStateScope.of(context);
      final role = meResponse.user.toAppUser().role;
      appState.setRole(role);

      setState(() {
        _isChecking = false;
        _targetScreen = const RootShell();
      });
    } catch (e) {
      // If /auth/me fails due to invalid/expired token or server error
      await SessionManager.instance.clearSession();
      if (mounted) {
        AppToast.error('Session expired. Please sign in again.');
        setState(() {
          _isChecking = false;
          _targetScreen = const LoginScreen();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      final c = context.colors;
      return Scaffold(
        backgroundColor: c.pageBg,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: c.accent.withAlpha(25),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: c.accent.withAlpha(50),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Image.asset(
                    'assets/logo.png',
                    width: 40,
                    height: 40,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.chat_bubble_rounded,
                      size: 32,
                      color: c.accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: c.accent,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return _targetScreen ?? const LoginScreen();
  }
}
