import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sarachat/app/app.dart';
import 'package:sarachat/core/network/connectivity_service.dart';
import 'package:sarachat/core/storage/session_manager.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/auth/screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// System UI Mode Edge-to-Edge for modern Android & iOS
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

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
