import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService extends ChangeNotifier {
  static final ConnectivityService instance = ConnectivityService._internal();

  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _debounceTimer;
  Timer? _fallbackTimer;

  bool _isConnected = true;
  bool _initialized = false;

  bool get isConnected => _isConnected;
  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    // Initial check
    await checkNow();

    // Safely try subscribing to the platform stream
    try {
      _subscription = _connectivity.onConnectivityChanged
          .handleError((error) {
            // If platform channel is missing before full restart, fall back to periodic reachability check
            _startFallbackPolling();
          })
          .listen(
            (results) {
              _scheduleCheck();
            },
            onError: (error) {
              _startFallbackPolling();
            },
          );
    } catch (_) {
      _startFallbackPolling();
    }
  }

  void _startFallbackPolling() {
    if (_fallbackTimer != null) return;
    _fallbackTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      checkNow();
    });
  }

  void _scheduleCheck() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      checkNow();
    });
  }

  Future<bool> checkNow() async {
    bool hasConnection = true;
    try {
      final connectivityResults = await _connectivity.checkConnectivity();
      final isNone = connectivityResults.isEmpty ||
          connectivityResults.every((r) => r == ConnectivityResult.none);

      if (!isNone) {
        hasConnection = await _checkReachability();
      } else {
        hasConnection = false;
      }
    } catch (_) {
      // If native plugin is not compiled into running APK, directly check network reachability
      hasConnection = await _checkReachability();
    }

    if (_isConnected != hasConnection) {
      _isConnected = hasConnection;
      notifyListeners();
    }

    return _isConnected;
  }

  Future<bool> _checkReachability() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _fallbackTimer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}
