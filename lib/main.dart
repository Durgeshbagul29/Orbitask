import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:projectchat/app/app.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/data/services/connectivity_service.dart';
import 'package:projectchat/features/auth/screens/login/login_screen.dart';
import 'package:projectchat/features/video_call/services/global_call_listener_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// System UI Mode Edge-to-Edge for modern Android & iOS
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await GetStorage.init();
  await ConnectivityService.instance.initialize();
  await SessionManager.instance.initialize();

  // Global 401 Session Expiry Interceptor
  SessionManager.instance.onUnauthorized = () {
    unawaited(GlobalCallListenerService.instance.disposeAndReset());
    AppToast.error('Your session has expired. Please sign in again.');
    AppToast.navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  };

  runApp(const ProjectChatApp());
}
