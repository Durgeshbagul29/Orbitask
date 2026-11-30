import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

typedef MeetingCleanupHandler = Future<void> Function(String reason);

/// Centralized, idempotent coordinator for active LiveKit meeting lifecycle & cleanup.
///
/// Tracks the active call session, bridges Android's `CallTaskCleanupService.onTaskRemoved()`
/// when the user clears the app from Recent Apps, and prevents duplicate cleanup work.
class CallLifecycleService {
  CallLifecycleService._() {
    if (!kIsWeb && Platform.isAndroid) {
      _channel.setMethodCallHandler(_handleNativeCall);
    }
  }

  static final CallLifecycleService instance = CallLifecycleService._();

  static const MethodChannel _channel =
      MethodChannel('com.abracadabra.projectchat/call_lifecycle');

  int? _activeCallId;
  dynamic _activeProjectId;
  MeetingCleanupHandler? _cleanupHandler;
  Future<void>? _inFlightCleanup;
  String? _lastCleanupReason;

  int? get activeCallId => _activeCallId;
  dynamic get activeProjectId => _activeProjectId;
  bool get hasActiveMeeting => _activeCallId != null;
  String? get lastCleanupReason => _lastCleanupReason;

  Future<dynamic> _handleNativeCall(MethodCall call) async {
    if (call.method == 'onTaskRemoved') {
      await cleanupActiveMeeting(reason: 'app_task_removed');
    }
    return null;
  }

  /// Registers the currently active call and starts Android task-removal monitoring.
  Future<void> registerActiveMeeting({
    required int callId,
    required dynamic projectId,
    required MeetingCleanupHandler cleanupHandler,
  }) async {
    _activeCallId = callId;
    _activeProjectId = projectId;
    _cleanupHandler = cleanupHandler;
    _lastCleanupReason = null;

    if (!kIsWeb && Platform.isAndroid) {
      try {
        await _channel.invokeMethod<bool>('startCallSession');
      } on MissingPluginException {
        // Ignore in unit tests or non-Android contexts.
      } catch (e) {
        debugPrint('[CallLifecycleService] startCallSession error: $e');
      }
    }
  }

  /// Runs centralized, idempotent cleanup for the active meeting.
  ///
  /// Supported [reason] values include: `user_left`, `app_task_removed`,
  /// `room_disconnected`, `meeting_ended`, `connection_lost`, `screen_share_stopped`.
  Future<void> cleanupActiveMeeting({
    required String reason,
  }) async {
    if (_inFlightCleanup != null) {
      await _inFlightCleanup;
      return;
    }
    if (_cleanupHandler == null && _activeCallId == null) {
      return;
    }

    final handler = _cleanupHandler;
    _cleanupHandler = null;
    _activeCallId = null;
    _activeProjectId = null;
    _lastCleanupReason = reason;

    final completer = Completer<void>();
    _inFlightCleanup = completer.future;

    try {
      if (handler != null) {
        await handler(reason);
      }
      if (!kIsWeb && Platform.isAndroid) {
        try {
          await _channel.invokeMethod<bool>('endCallSession');
        } on MissingPluginException {
          // Ignore in unit tests.
        } catch (e) {
          debugPrint('[CallLifecycleService] endCallSession error: $e');
        }
      }
    } catch (e) {
      debugPrint('[CallLifecycleService] cleanupActiveMeeting($reason) error: $e');
    } finally {
      completer.complete();
      _inFlightCleanup = null;
    }
  }

  /// Clears active meeting registration without invoking cleanup (e.g. if join never started).
  Future<void> clearRegistration() async {
    _cleanupHandler = null;
    _activeCallId = null;
    _activeProjectId = null;
    if (!kIsWeb && Platform.isAndroid) {
      try {
        await _channel.invokeMethod<bool>('endCallSession');
      } on MissingPluginException {
      } catch (_) {}
    }
  }
}
