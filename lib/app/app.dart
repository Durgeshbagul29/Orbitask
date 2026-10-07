import 'package:flutter/material.dart';
import 'package:sarachat/app/app_state.dart';
import 'package:sarachat/core/constants/app_constants.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/auth/screens/auth_gate.dart';
import 'package:sarachat/shared/widgets/connectivity_gate.dart';

final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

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
