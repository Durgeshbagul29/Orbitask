import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'theme.dart';
import 'app_state.dart';
import 'constants/app_constants.dart';
import 'services/connectivity_service.dart';
import 'utils/app_toast.dart';
import 'core/storage/session_manager.dart';
import 'features/auth/views/auth_gate.dart';
import 'screens/auth/login_screen.dart';
import 'widgets/connectivity_gate.dart';

// Re-export extracted classes for clean backwards-compatibility
export 'screens/root_shell.dart';
export 'screens/settings_screen.dart';
export 'widgets/profile_sheet.dart';
export 'widgets/notifications_sheet.dart';
export 'features/notifications/screens/notifications_screen.dart';
export 'widgets/connectivity_gate.dart';
export 'widgets/global_search_delegate.dart';

final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await ConnectivityService.instance.initialize();
  await SessionManager.instance.initialize();

  // Global 401 Session Expiry Interceptor
  SessionManager.instance.onUnauthorized = () {
    AppToast.error('Your session has expired. Please sign in again.');
    AppToast.navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  };

  runApp(const SaraChatApp());
}

/// Root Application Widget
typedef ProjectChatApp = SaraChatApp;

class SaraChatApp extends StatefulWidget {
  const SaraChatApp({super.key});

  @override
  State<SaraChatApp> createState() => _SaraChatAppState();
}

class _SaraChatAppState extends State<SaraChatApp> {
  final AppState _appState = AppState.fromStorage();

  @override
  void initState() {
    super.initState();
    _appState.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: MaterialApp(
        title: AppConstants.appName,
        navigatorKey: AppToast.navigatorKey,
        navigatorObservers: [routeObserver],
        debugShowCheckedModeBanner: false,
        themeMode: _appState.themeMode,
        theme: buildTheme(AppColors.light, Brightness.light),
        darkTheme: buildTheme(AppColors.dark, Brightness.dark),
        home: const ConnectivityGate(
          child: AuthGate(),
        ),
      ),
    );
  }
}
