import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:projectchat/data/services/connectivity_service.dart';

/// Explicit connection states for the LiveKit video call.
enum CallConnectionStatus {
  idle,
  connecting,
  connected,
  reconnecting,
  disconnected,
  failed,
}

/// Manages connection reliability, bounded retries, and network transitions.
class CallConnectionController extends ChangeNotifier {
  static const int maxReconnectAttempts = 3;

  CallConnectionStatus _status = CallConnectionStatus.idle;
  String? _errorMessage;
  int _retryAttempt = 0;
  bool _disposed = false;
  bool _hasNetwork = ConnectivityService.instance.isConnected;

  CallConnectionStatus get status => _status;
  String? get errorMessage => _errorMessage;
  int get retryAttempt => _retryAttempt;
  bool get hasNetwork => _hasNetwork;

  bool get isConnected => _status == CallConnectionStatus.connected;
  bool get isConnecting => _status == CallConnectionStatus.connecting;
  bool get isReconnecting => _status == CallConnectionStatus.reconnecting;
  bool get isFailed => _status == CallConnectionStatus.failed;

  VoidCallback? onNetworkRestored;

  CallConnectionController() {
    ConnectivityService.instance.addListener(_onConnectivityChanged);
  }

  void _onConnectivityChanged() {
    final connected = ConnectivityService.instance.isConnected;
    if (_hasNetwork == connected) return;
    _hasNetwork = connected;
    if (!connected && _status == CallConnectionStatus.connected) {
      setReconnecting('Waiting for internet connection...');
    } else if (connected &&
        (_status == CallConnectionStatus.reconnecting ||
            _status == CallConnectionStatus.failed)) {
      onNetworkRestored?.call();
    }
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  void setConnecting() {
    _status = CallConnectionStatus.connecting;
    _errorMessage = null;
    _safeNotify();
  }

  void setConnected() {
    _status = CallConnectionStatus.connected;
    _errorMessage = null;
    _retryAttempt = 0;
    _safeNotify();
  }

  void setReconnecting([String? message]) {
    _status = CallConnectionStatus.reconnecting;
    _errorMessage = message ?? 'Reconnecting...';
    _safeNotify();
  }

  void setDisconnected([String? message]) {
    _status = CallConnectionStatus.disconnected;
    _errorMessage = message;
    _safeNotify();
  }

  void setFailed(String message) {
    _status = CallConnectionStatus.failed;
    _errorMessage = message;
    _safeNotify();
  }

  /// Validates LiveKit URL and JWT token before attempting connection.
  String? validateCredentials({
    required String livekitUrl,
    required String token,
  }) {
    final url = livekitUrl.trim();
    if (url.isEmpty ||
        (!url.startsWith('ws://') &&
            !url.startsWith('wss://') &&
            !url.startsWith('http://') &&
            !url.startsWith('https://'))) {
      return 'Invalid LiveKit server URL received.';
    }
    if (token.trim().isEmpty || token.trim().split('.').length < 3) {
      return 'Invalid or expired meeting access token.';
    }
    return null;
  }

  /// Executes [connectAction] with bounded exponential backoff retries.
  Future<bool> executeWithRetry(Future<void> Function() connectAction) async {
    _retryAttempt = 0;
    while (_retryAttempt <= maxReconnectAttempts) {
      if (_disposed) return false;
      try {
        if (_retryAttempt == 0) {
          setConnecting();
        } else {
          setReconnecting(
            'Reconnecting (attempt $_retryAttempt/$maxReconnectAttempts)...',
          );
        }
        await connectAction();
        setConnected();
        return true;
      } catch (e) {
        _retryAttempt++;
        if (_retryAttempt > maxReconnectAttempts) {
          setFailed(_friendlyError(e));
          return false;
        }
        await Future.delayed(Duration(seconds: _retryAttempt * 2));
      }
    }
    return false;
  }

  String _friendlyError(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('401') ||
        msg.contains('expired') ||
        msg.contains('unauthorized') ||
        msg.contains('token')) {
      return 'Your meeting token has expired or is invalid. Please rejoin.';
    }
    if (msg.contains('timeout')) {
      return 'Connection timed out. Please check your internet and retry.';
    }
    if (msg.contains('socket') ||
        msg.contains('network') ||
        msg.contains('host')) {
      return 'Unable to reach the meeting server. Check your network connection.';
    }
    return 'Could not connect to the video call. Please try again.';
  }

  @override
  void dispose() {
    _disposed = true;
    ConnectivityService.instance.removeListener(_onConnectivityChanged);
    super.dispose();
  }
}
