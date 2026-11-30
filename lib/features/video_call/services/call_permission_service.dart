import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Result of checking/requesting call media permissions.
class CallPermissionResult {
  final bool microphoneGranted;
  final bool cameraGranted;
  final bool bluetoothGranted;
  final bool notificationGranted;
  final bool microphonePermanentlyDenied;
  final bool cameraPermanentlyDenied;

  const CallPermissionResult({
    this.microphoneGranted = false,
    this.cameraGranted = false,
    this.bluetoothGranted = true,
    this.notificationGranted = true,
    this.microphonePermanentlyDenied = false,
    this.cameraPermanentlyDenied = false,
  });

  bool get canJoinAudioOnly => microphoneGranted;
  bool get canJoinWithVideo => microphoneGranted && cameraGranted;
}

/// Handles runtime permissions for video meetings (mic, camera, Bluetooth, notifications).
class CallPermissionService {
  CallPermissionService._();
  static final CallPermissionService instance = CallPermissionService._();

  Future<int> _androidSdkInt() async {
    if (!Platform.isAndroid) return 0;
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      return info.version.sdkInt;
    } catch (_) {
      return 33;
    }
  }

  /// Checks current permission statuses without prompting the OS dialog.
  Future<CallPermissionResult> checkPermissions() async {
    final micStatus = await Permission.microphone.status;
    final camStatus = await Permission.camera.status;
    final sdkInt = await _androidSdkInt();

    bool btGranted = true;
    if (Platform.isAndroid && sdkInt >= 31) {
      btGranted = (await Permission.bluetoothConnect.status).isGranted;
    }

    bool notifGranted = true;
    if (Platform.isAndroid && sdkInt >= 33) {
      notifGranted = (await Permission.notification.status).isGranted;
    }

    return CallPermissionResult(
      microphoneGranted: micStatus.isGranted,
      cameraGranted: camStatus.isGranted,
      bluetoothGranted: btGranted,
      notificationGranted: notifGranted,
      microphonePermanentlyDenied: micStatus.isPermanentlyDenied,
      cameraPermanentlyDenied: camStatus.isPermanentlyDenied,
    );
  }

  /// Requests microphone (and optionally camera + Android 12+ Bluetooth / 13+ notification)
  /// with clear user-facing rationale if needed.
  Future<CallPermissionResult> requestMeetingPermissions({
    BuildContext? context,
    bool requestCamera = true,
    bool requestMicrophone = true,
  }) async {
    final sdkInt = await _androidSdkInt();
    final toRequest = <Permission>[];

    if (requestMicrophone) toRequest.add(Permission.microphone);
    if (requestCamera) toRequest.add(Permission.camera);
    if (Platform.isAndroid && sdkInt >= 31) {
      toRequest.add(Permission.bluetoothConnect);
    }
    if (Platform.isAndroid && sdkInt >= 33) {
      toRequest.add(Permission.notification);
    }

    if (toRequest.isNotEmpty) {
      await toRequest.request();
    }

    final result = await checkPermissions();

    if (context != null && context.mounted) {
      if (requestMicrophone && result.microphonePermanentlyDenied) {
        await showOpenSettingsDialog(
          context,
          title: 'Microphone Permission Required',
          message:
              'OrbiTask needs microphone access so team members can hear you in meetings. Please enable it in app settings.',
        );
      } else if (requestCamera &&
          !requestMicrophone &&
          result.cameraPermanentlyDenied) {
        await showOpenSettingsDialog(
          context,
          title: 'Camera Permission Required',
          message:
              'Camera access is permanently denied. You can enable it in app settings or join with audio only.',
        );
      }
    }

    return result;
  }

  /// Shows an explanation dialog with an "Open Settings" button.
  Future<void> showOpenSettingsDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    if (!context.mounted) return;
    final c = context.colors;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Sora',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: c.textPrimary,
          ),
        ),
        content: Text(
          message,
          style: TextStyle(color: c.textMuted, fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Not Now', style: TextStyle(color: c.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: c.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }
}
