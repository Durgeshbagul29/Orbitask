import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background/flutter_background.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' show Helper;
import 'package:livekit_client/livekit_client.dart';

/// Structured error thrown when screen sharing cannot start or is cancelled.
class ScreenShareException implements Exception {
  final String message;
  final String code;
  final Object? cause;

  const ScreenShareException(
    this.message, {
    required this.code,
    this.cause,
  });

  bool get isCancelled => code == 'cancelled';
  bool get isUnsupported => code == 'unsupported';

  @override
  String toString() => message;
}

/// Dedicated service managing MediaProjection consent, Android foreground service,
/// LiveKit screen-share track lifecycle, and system-stop detection.
class ScreenShareService {
  static const MethodChannel _screenShareChannel =
      MethodChannel('com.abracadabra.projectchat/screen_share');

  bool _backgroundServiceActive = false;
  bool _isStopping = false;
  bool _disposed = false;
  LocalParticipant? _boundParticipant;

  VoidCallback? onSystemScreenShareStopped;

  ScreenShareService({this.onSystemScreenShareStopped}) {
    if (!kIsWeb && Platform.isAndroid) {
      _screenShareChannel.setMethodCallHandler(_handleNativeCall);
    }
  }

  bool get isBackgroundServiceActive => _backgroundServiceActive;

  void bindParticipant(LocalParticipant? participant) {
    _boundParticipant = participant;
  }

  Future<dynamic> _handleNativeCall(MethodCall call) async {
    if (_disposed) return null;
    if (call.method == 'onSystemScreenShareStopped') {
      if (_isStopping) return null;
      final isSharing = _boundParticipant?.isScreenShareEnabled() ?? false;
      if (isSharing || _backgroundServiceActive) {
        onSystemScreenShareStopped?.call();
      }
    }
    return null;
  }

  /// Checks whether screen sharing is supported on the current device/platform.
  Future<bool> isSupported() async {
    if (lkPlatformIsWebMobile()) return false;
    if (!kIsWeb && Platform.isAndroid) {
      try {
        final supported = await _screenShareChannel
            .invokeMethod<bool>('isScreenShareSupported');
        return supported ?? true;
      } on MissingPluginException {
        return true;
      } catch (e) {
        debugPrint('[ScreenShareService] support check error: $e');
        return true;
      }
    }
    return true;
  }

  Future<int> _androidSdkInt() async {
    if (kIsWeb || !Platform.isAndroid) return 0;
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      return info.version.sdkInt;
    } catch (_) {
      return 34;
    }
  }

  /// Starts screen sharing for [participant] following Android 14+ / targetSdk 36
  /// ordering: consent -> foreground service -> screen capture track.
  Future<bool> startScreenShare(LocalParticipant participant) async {
    _boundParticipant = participant;

    final supported = await isSupported();
    if (!supported) {
      throw const ScreenShareException(
        'Screen sharing is not supported on this device.',
        code: 'unsupported',
      );
    }

    if (participant.isScreenShareEnabled()) {
      return true;
    }

    if (!kIsWeb && Platform.isAndroid) {
      final sdkInt = await _androidSdkInt();

      // 1. Obtain explicit MediaProjection user consent first so the system grants
      //    android:project_media before starting the mediaProjection FGS.
      final bool granted;
      try {
        granted = await Helper.requestCapturePermission();
      } catch (e) {
        debugPrint(
            '[ScreenShareService] MediaProjection consent error (API $sdkInt): $e');
        throw ScreenShareException(
          'Unable to request screen sharing permission.',
          code: 'permission_error',
          cause: e,
        );
      }

      if (!granted) {
        throw const ScreenShareException(
          'Screen sharing permission was cancelled.',
          code: 'cancelled',
        );
      }

      // 2. Start the foreground service declared with foregroundServiceType="mediaProjection".
      final fgsStarted = await _startAndroidForegroundService(sdkInt: sdkInt);
      if (!fgsStarted) {
        throw const ScreenShareException(
          'Unable to start foreground service for screen sharing.',
          code: 'foreground_service_failed',
        );
      }

      await _startAndroidDisplayMonitor();
    }

    // 3. Create & publish the LiveKit screen-sharing track.
    try {
      await participant.setScreenShareEnabled(
        true,
        captureScreenAudio: false,
      );
      return true;
    } catch (e) {
      debugPrint('[ScreenShareService] setScreenShareEnabled(true) error: $e');
      await stopForegroundService();
      throw ScreenShareException(
        'Unable to start screen sharing.',
        code: 'track_error',
        cause: e,
      );
    }
  }

  /// Stops screen sharing and tears down any active Android foreground service.
  Future<void> stopScreenShare(LocalParticipant? participant) async {
    _isStopping = true;
    try {
      if (participant != null && participant.isScreenShareEnabled()) {
        await participant.setScreenShareEnabled(false);
      }
    } finally {
      await stopForegroundService();
      _isStopping = false;
    }
  }

  Future<bool> _startAndroidForegroundService({required int sdkInt}) async {
    if (_backgroundServiceActive &&
        FlutterBackground.isBackgroundExecutionEnabled) {
      return true;
    }
    try {
      const androidConfig = FlutterBackgroundAndroidConfig(
        notificationTitle: 'OrbiTask Screen Sharing',
        notificationText: 'Your screen is being shared in the meeting.',
        notificationImportance: AndroidNotificationImportance.max,
        notificationIcon: AndroidResource(
          name: 'ic_launcher',
          defType: 'mipmap',
        ),
        enableWifiLock: true,
        showBadge: false,
        shouldRequestBatteryOptimizationsOff: false,
      );

      final initialized =
          await FlutterBackground.initialize(androidConfig: androidConfig);
      if (!initialized) {
        debugPrint(
            '[ScreenShareService] FlutterBackground.initialize returned false (API $sdkInt)');
        return false;
      }

      final enabled = await FlutterBackground.enableBackgroundExecution();
      if (!enabled) {
        debugPrint(
            '[ScreenShareService] FlutterBackground.enableBackgroundExecution returned false (API $sdkInt)');
        await _stopAndroidForegroundService();
        return false;
      }

      _backgroundServiceActive = true;
      return true;
    } catch (e) {
      debugPrint(
          '[ScreenShareService] Foreground service start error (API $sdkInt): $e');
      await _stopAndroidForegroundService();
      return false;
    }
  }

  /// Stops the Android screen-sharing foreground service and display monitor.
  Future<void> stopForegroundService() async {
    await _stopAndroidDisplayMonitor();
    await _stopAndroidForegroundService();
  }

  Future<void> _stopAndroidForegroundService() async {
    if (kIsWeb || !Platform.isAndroid) return;
    if (!_backgroundServiceActive &&
        !FlutterBackground.isBackgroundExecutionEnabled) {
      return;
    }
    try {
      if (FlutterBackground.isBackgroundExecutionEnabled) {
        await FlutterBackground.disableBackgroundExecution();
      }
    } catch (e) {
      debugPrint('[ScreenShareService] Foreground service stop error: $e');
    } finally {
      _backgroundServiceActive = false;
      try {
        await _screenShareChannel.invokeMethod<bool>('stopScreenShareService');
      } on MissingPluginException {
        // Ignore in non-Android / unit-test environments.
      } catch (_) {}
    }
  }

  Future<void> _startAndroidDisplayMonitor() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _screenShareChannel.invokeMethod<bool>('startDisplayMonitor');
    } on MissingPluginException {
      // Ignore in unit-test environments.
    } catch (e) {
      debugPrint('[ScreenShareService] startDisplayMonitor error: $e');
    }
  }

  Future<void> _stopAndroidDisplayMonitor() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _screenShareChannel.invokeMethod<bool>('stopDisplayMonitor');
    } on MissingPluginException {
      // Ignore in unit-test environments.
    } catch (e) {
      debugPrint('[ScreenShareService] stopDisplayMonitor error: $e');
    }
  }

  void dispose() {
    _disposed = true;
    _boundParticipant = null;
    onSystemScreenShareStopped = null;
    if (!kIsWeb && Platform.isAndroid) {
      _screenShareChannel.setMethodCallHandler(null);
    }
  }
}
