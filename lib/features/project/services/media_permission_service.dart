import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Result of a permission request.
enum PermissionOutcome { granted, denied, permanentlyDenied }

/// Handles Android media/storage permissions for downloading attachments.
///
/// Strategy:
/// - Android 13+ (API 33): request granular [Permission.photos] / [Permission.audio] per type.
/// - Android 10–12 (API 29–32): app-specific external storage needs no extra permission.
/// - Android ≤ 9 (API ≤ 28): request [Permission.storage].
///
/// Never requests MANAGE_EXTERNAL_STORAGE.
class MediaPermissionService {
  MediaPermissionService._();

  /// Request storage write permission only when truly needed (Android ≤ 9).
  /// On Android 10+ this returns [PermissionOutcome.granted] without prompting.
  static Future<PermissionOutcome> requestStorageWrite(
      BuildContext context) async {
    if (!Platform.isAndroid) return PermissionOutcome.granted;

    final sdkInt = await _sdkInt();

    // Android 10+ writes to app-specific external dir — no permission needed.
    if (sdkInt >= 29) return PermissionOutcome.granted;

    // Android ≤ 9 — need WRITE_EXTERNAL_STORAGE
    final status = await Permission.storage.request();
    return _mapStatus(status);
  }

  /// Request read permission for images (needed to play/preview on Android 13+).
  static Future<PermissionOutcome> requestPhotoRead(
      BuildContext context) async {
    if (!Platform.isAndroid) return PermissionOutcome.granted;

    final sdkInt = await _sdkInt();

    if (sdkInt >= 33) {
      final status = await Permission.photos.request();
      return _mapStatus(status);
    }
    if (sdkInt >= 29) return PermissionOutcome.granted; // scoped storage
    final status = await Permission.storage.request();
    return _mapStatus(status);
  }

  /// Request read permission for audio on Android 13+.
  static Future<PermissionOutcome> requestAudioRead(
      BuildContext context) async {
    if (!Platform.isAndroid) return PermissionOutcome.granted;

    final sdkInt = await _sdkInt();

    if (sdkInt >= 33) {
      final status = await Permission.audio.request();
      return _mapStatus(status);
    }
    if (sdkInt >= 29) return PermissionOutcome.granted;
    final status = await Permission.storage.request();
    return _mapStatus(status);
  }

  /// Shows a user-friendly rationale dialog when permanently denied,
  /// with a Settings redirect button.
  static Future<void> showPermanentlyDeniedDialog(BuildContext context,
      {String feature = 'storage'}) async {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Permission Required'),
        content: Text(
          'Access to $feature was permanently denied. '
          'Please enable it in app Settings to download/open files.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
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

  // ─── Internal helpers ────────────────────────────────────────────────────

  static PermissionOutcome _mapStatus(PermissionStatus s) {
    if (s.isGranted || s.isLimited) return PermissionOutcome.granted;
    if (s.isPermanentlyDenied) return PermissionOutcome.permanentlyDenied;
    return PermissionOutcome.denied;
  }

  static Future<int> _sdkInt() async {
    try {
      // device_info_plus isn't a hard dep here; fall back gracefully.
      // We read the SDK version via platform-specific env or assume modern.
      if (Platform.isAndroid) {
        final result = await Process.run('getprop', ['ro.build.version.sdk']);
        return int.tryParse(result.stdout.toString().trim()) ?? 30;
      }
    } catch (_) {}
    return 30; // safe default — scoped storage assumed
  }
}
