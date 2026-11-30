import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';

/// Service to detect actual device manufacturer and model dynamically
class DeviceInfoService {
  DeviceInfoService._();

  static final DeviceInfoPlugin _deviceInfoPlugin = DeviceInfoPlugin();

  /// Returns a clean human-readable device name (e.g., "Redmi Note 13", "iPhone 15 Pro")
  static Future<String> getDeviceName() async {
    try {
      return await _resolveDeviceName().timeout(
        const Duration(seconds: 2),
        onTimeout: () => _defaultFallback(),
      );
    } catch (_) {
      return _defaultFallback();
    }
  }

  static String _defaultFallback() {
    if (kIsWeb) return 'Web Browser';
    if (Platform.isAndroid) return 'Android Device';
    if (Platform.isIOS) return 'iOS Device';
    if (Platform.isWindows) return 'Windows PC';
    if (Platform.isMacOS) return 'Mac Computer';
    if (Platform.isLinux) return 'Linux Device';
    return 'Mobile Device';
  }

  static Future<String> _resolveDeviceName() async {
    try {
      if (kIsWeb) {
        final webInfo = await _deviceInfoPlugin.webBrowserInfo;
        final browser = webInfo.browserName.name.toUpperCase();
        return '$browser Web Client';
      }

      if (Platform.isAndroid) {
        final android = await _deviceInfoPlugin.androidInfo;
        final manufacturer = android.manufacturer.trim();
        final model = android.model.trim();
        final brand = android.brand.trim();

        if (model.toLowerCase().startsWith(manufacturer.toLowerCase())) {
          return model;
        } else if (model.toLowerCase().startsWith(brand.toLowerCase())) {
          return model;
        } else {
          final cleanManufacturer = manufacturer.isNotEmpty
              ? '${manufacturer[0].toUpperCase()}${manufacturer.substring(1)}'
              : '';
          return '$cleanManufacturer $model'.trim();
        }
      }

      if (Platform.isIOS) {
        final ios = await _deviceInfoPlugin.iosInfo;
        final name = ios.name.trim();
        final model = ios.model.trim();
        final utsName = ios.utsname.machine.trim();

        if (name.isNotEmpty &&
            !name.toLowerCase().contains('iphone') &&
            !name.toLowerCase().contains('ipad')) {
          return '$name ($model)';
        }
        return name.isNotEmpty
            ? name
            : (utsName.isNotEmpty ? utsName : 'iOS Device');
      }

      if (Platform.isWindows) {
        final win = await _deviceInfoPlugin.windowsInfo;
        final name = win.computerName.trim();
        return name.isNotEmpty ? '$name (Windows)' : 'Windows PC';
      }

      if (Platform.isMacOS) {
        final mac = await _deviceInfoPlugin.macOsInfo;
        final model = mac.model.trim();
        return model.isNotEmpty ? '$model (macOS)' : 'Mac Device';
      }

      if (Platform.isLinux) {
        final linux = await _deviceInfoPlugin.linuxInfo;
        final name = linux.prettyName.trim();
        return name.isNotEmpty ? name : 'Linux Device';
      }
    } catch (_) {
      // Safe fallback if permission or platform inspection fails
    }

    return _defaultFallback();
  }
}
