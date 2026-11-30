import 'package:flutter/material.dart';
import 'package:projectchat/app/app_state.dart';
import 'package:projectchat/core/constants/app_constants.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/data/widgets/app_system_ui_overlay.dart';
import 'package:projectchat/data/widgets/connectivity_gate.dart';
import 'package:projectchat/features/auth/screens/auth_gate.dart';
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

/// Root Application Widget
class ProjectChatApp extends StatefulWidget {
  const ProjectChatApp({super.key});

  @override
  State<ProjectChatApp> createState() => _ProjectChatAppState();
}

class _ProjectChatAppState extends State<ProjectChatApp> {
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
        builder: (context, child) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final c = context.colors;
          return AppSystemUiOverlay(
            statusBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            navigationBarColor: c.surface,
            navigationBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            navigationBarDividerColor: c.border,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const ConnectivityGate(
          child: AuthGate(),
        ),
      ),
    );
  }
}
