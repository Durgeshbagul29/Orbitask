import 'dart:async';

import 'package:flutter/material.dart';
import 'package:projectchat/core/error/api_error_handler.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/core/utils/app_toast.dart';

import '../models/video_call_model.dart';
import '../screens/video_call/video_call_screen.dart';
import '../services/call_lifecycle_service.dart';
import '../services/call_realtime_service.dart';
import '../services/video_call_api_service.dart';
import 'video_call_controller.dart';

/// Centralized states for global incoming and active call coordination.
enum GlobalCallState {
  idle,
  incoming,
  accepting,
  connecting,
  connected,
  rejecting,
  cancelled,
  expired,
  failed,
}

typedef VideoCallControllerFactory = VideoCallController Function({
  required dynamic projectId,
  required int callId,
  required String projectName,
  required VideoCallSessionModel session,
});

typedef VideoCallNavigator = Future<void> Function({
  required IncomingCallEvent event,
  required VideoCallSessionModel session,
  required VideoCallController controller,
});

/// Application-wide controller managing incoming call state, duplicate call
/// suppression, ringing expiration, caller cancellation, Accept/Join flow, and
/// Decline behavior across all authenticated screens.
class GlobalCallController extends ChangeNotifier {
  GlobalCallController({
    VideoCallApiService? api,
    Duration ringingTimeout = const Duration(seconds: 60),
    int? Function()? currentUserIdProvider,
    bool Function()? isLoggedInProvider,
    bool Function()? hasActiveMeetingProvider,
    int? Function()? activeLifecycleCallIdProvider,
    Future<void> Function(int callId)? subscribeIncomingCallChannel,
    Future<void> Function(int callId)? unsubscribeIncomingCallChannel,
    VideoCallControllerFactory? controllerFactory,
    VideoCallNavigator? videoCallNavigator,
    void Function(String message)? showInfoToast,
    void Function(String message)? showErrorToast,
  })  : _api = api ?? const VideoCallApiService(),
        _ringingTimeout = ringingTimeout,
        _currentUserIdProvider =
            currentUserIdProvider ?? (() => SessionManager.instance.userId),
        _isLoggedInProvider =
            isLoggedInProvider ?? (() => SessionManager.instance.isLoggedIn),
        _hasActiveMeetingProvider = hasActiveMeetingProvider ??
            (() => CallLifecycleService.instance.hasActiveMeeting),
        _activeLifecycleCallIdProvider = activeLifecycleCallIdProvider ??
            (() => CallLifecycleService.instance.activeCallId),
        _subscribeIncomingCallChannel = subscribeIncomingCallChannel ??
            CallRealtimeService.instance.subscribeIncomingCallChannel,
        _unsubscribeIncomingCallChannel = unsubscribeIncomingCallChannel ??
            CallRealtimeService.instance.unsubscribeIncomingCallChannel,
        _controllerFactory = controllerFactory ?? _defaultControllerFactory,
        _videoCallNavigator = videoCallNavigator ?? _defaultVideoCallNavigator,
        _showInfoToast = showInfoToast ?? AppToast.info,
        _showErrorToast = showErrorToast ?? AppToast.error;

  static final GlobalCallController instance = GlobalCallController();

  final VideoCallApiService _api;
  final Duration _ringingTimeout;
  final int? Function() _currentUserIdProvider;
  final bool Function() _isLoggedInProvider;
  final bool Function() _hasActiveMeetingProvider;
  final int? Function() _activeLifecycleCallIdProvider;
  final Future<void> Function(int callId) _subscribeIncomingCallChannel;
  final Future<void> Function(int callId) _unsubscribeIncomingCallChannel;
  final VideoCallControllerFactory _controllerFactory;
  final VideoCallNavigator _videoCallNavigator;
  final void Function(String message) _showInfoToast;
  final void Function(String message) _showErrorToast;

  GlobalCallState _state = GlobalCallState.idle;
  IncomingCallEvent? _activeIncomingCall;
  int? _activeCallId;
  String? _errorMessage;
  Timer? _ringingTimer;
  final Set<int> _handledCallIds = {};

  /// Invoked when joining fails due to invalid project membership (HTTP 403).
  void Function(int projectId)? onInvalidProjectMembership;

  GlobalCallState get state => _state;
  IncomingCallEvent? get activeIncomingCall => _activeIncomingCall;
  int? get activeCallId => _activeCallId;
  String? get errorMessage => _errorMessage;

  bool get isOverlayVisible =>
      _activeIncomingCall != null &&
      (_state == GlobalCallState.incoming ||
          _state == GlobalCallState.accepting ||
          _state == GlobalCallState.connecting ||
          _state == GlobalCallState.rejecting);

  bool get isBusy =>
      _state == GlobalCallState.accepting ||
      _state == GlobalCallState.connecting ||
      _state == GlobalCallState.rejecting;

  bool get isHandlingCall =>
      _state != GlobalCallState.idle &&
      _state != GlobalCallState.cancelled &&
      _state != GlobalCallState.expired &&
      _state != GlobalCallState.failed;

  static VideoCallController _defaultControllerFactory({
    required dynamic projectId,
    required int callId,
    required String projectName,
    required VideoCallSessionModel session,
  }) {
    return VideoCallController(
      projectId: projectId,
      callId: callId,
      projectName: projectName,
      initialMeeting: session.call,
      preloadedSession: session,
    );
  }

  static Future<void> _defaultVideoCallNavigator({
    required IncomingCallEvent event,
    required VideoCallSessionModel session,
    required VideoCallController controller,
  }) async {
    final nav = AppToast.navigatorKey.currentState;
    if (nav == null) {
      controller.dispose();
      throw StateError('Navigation state unavailable.');
    }
    unawaited(
      nav.push(
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            projectId: event.projectId,
            callId: event.callId,
            projectName: event.projectName,
            meeting: session.call,
            preloadedSession: session,
            initialMicEnabled: false,
            initialCameraEnabled: false,
            existingController: controller,
          ),
        ),
      ),
    );
  }

  /// Processes a real-time `CallStarted` event centrally.
  void handleIncomingCall(
    IncomingCallEvent event, {
    String? resolvedProjectName,
  }) {
    if (!_isLoggedInProvider()) return;
    if (event.callId <= 0 || event.projectId <= 0) return;

    final currentUserId = _currentUserIdProvider();
    if (currentUserId != null && event.hostId == currentUserId) {
      return;
    }

    // Prevent duplicate overlays for the same call ID
    if (_activeCallId == event.callId ||
        _handledCallIds.contains(event.callId) ||
        _activeLifecycleCallIdProvider() == event.callId) {
      return;
    }

    final effectiveProjectName =
        (event.projectName == 'Project Meeting' || event.projectName.trim().isEmpty) &&
                resolvedProjectName != null &&
                resolvedProjectName.trim().isNotEmpty
            ? resolvedProjectName.trim()
            : event.projectName;

    // Receiver already participating in another meeting: do not disrupt active call
    if (_hasActiveMeetingProvider() ||
        _state == GlobalCallState.connected ||
        _state == GlobalCallState.connecting ||
        _state == GlobalCallState.accepting) {
      _handledCallIds.add(event.callId);
      _showInfoToast(
        '${event.hostName} started "${event.title}" in $effectiveProjectName',
      );
      return;
    }

    // Another incoming call is already ringing on screen
    if (_state == GlobalCallState.incoming && _activeIncomingCall != null) {
      _handledCallIds.add(event.callId);
      _showInfoToast(
        'Incoming call from ${event.hostName} in $effectiveProjectName',
      );
      return;
    }

    final enriched = event.copyWith(projectName: effectiveProjectName);
    _activeIncomingCall = enriched;
    _activeCallId = enriched.callId;
    _errorMessage = null;
    _state = GlobalCallState.incoming;
    notifyListeners();

    // Monitor `private-call.{callId}` while ringing for host cancellation
    unawaited(_subscribeIncomingCallChannel(enriched.callId));

    _ringingTimer?.cancel();
    _ringingTimer = Timer(_ringingTimeout, () {
      _handleRingingExpired(enriched.callId);
    });
  }

  /// Processes remote `CallEnded` / `CallCancelled` signaling events.
  void handleCallEnded(int callId) {
    if (callId <= 0) return;
    _handledCallIds.add(callId);

    if (_activeCallId != callId) return;

    // Active VideoCallController handles call termination when already connected
    if (_state == GlobalCallState.connected) {
      return;
    }

    _ringingTimer?.cancel();
    _ringingTimer = null;
    unawaited(_unsubscribeIncomingCallChannel(callId));

    _state = GlobalCallState.cancelled;
    _activeIncomingCall = null;
    _activeCallId = null;
    _errorMessage = null;
    notifyListeners();

    _showInfoToast('The meeting was ended by the host.');

    _state = GlobalCallState.idle;
    notifyListeners();
  }

  void _handleRingingExpired(int callId) {
    if (_activeCallId != callId || _state != GlobalCallState.incoming) return;

    final title = _activeIncomingCall?.title ?? 'Video Meeting';
    _handledCallIds.add(callId);
    _ringingTimer = null;
    unawaited(_unsubscribeIncomingCallChannel(callId));

    _state = GlobalCallState.expired;
    _activeIncomingCall = null;
    _activeCallId = null;
    _errorMessage = null;
    notifyListeners();

    _showInfoToast('Missed meeting: $title');

    _state = GlobalCallState.idle;
    notifyListeners();
  }

  /// Accepts the active incoming call:
  /// 1. Prevents duplicate accept requests.
  /// 2. Validates the call is still active.
  /// 3. Calls `POST /projects/{projectId}/calls/{callId}/join`.
  /// 4. Connects to LiveKit (without auto-enabling camera or mic).
  /// 5. Opens `VideoCallScreen` above the current screen and dismisses overlay.
  Future<void> acceptIncomingCall() async {
    if (_state != GlobalCallState.incoming || _activeIncomingCall == null) {
      return;
    }

    final event = _activeIncomingCall!;
    if (_hasActiveMeetingProvider()) {
      _handledCallIds.add(event.callId);
      _ringingTimer?.cancel();
      _ringingTimer = null;
      unawaited(_unsubscribeIncomingCallChannel(event.callId));
      _activeIncomingCall = null;
      _activeCallId = null;
      _state = GlobalCallState.idle;
      notifyListeners();
      _showErrorToast('You are already participating in another meeting.');
      return;
    }

    _ringingTimer?.cancel();
    _ringingTimer = null;
    _state = GlobalCallState.accepting;
    _errorMessage = null;
    notifyListeners();

    VideoCallController? callController;
    try {
      // Validate call is still active before joining
      final details = await _api.getCallDetails(
        projectId: event.projectId,
        callId: event.callId,
      );

      if (_state != GlobalCallState.accepting || _activeCallId != event.callId) {
        return;
      }

      if (details.call.isEnded) {
        _dismissAsEnded(event.callId, 'This meeting has already ended.');
        return;
      }

      // Join call to obtain LiveKit URL and participant token
      final session = await _api.joinCall(
        projectId: event.projectId,
        callId: event.callId,
      );

      if (_state != GlobalCallState.accepting || _activeCallId != event.callId) {
        return;
      }

      if (session.call.isEnded) {
        _dismissAsEnded(event.callId, 'This meeting has already ended.');
        return;
      }

      if (!session.hasValidCredentials) {
        throw Exception('Invalid meeting credentials returned by server.');
      }

      _state = GlobalCallState.connecting;
      notifyListeners();

      callController = _controllerFactory(
        projectId: event.projectId,
        callId: event.callId,
        projectName: event.projectName,
        session: session,
      );

      await callController.joinAndConnect(
        enableMicrophone: false,
        enableCamera: false,
      );

      // Guard if caller cancelled while connecting to LiveKit
      if (_state != GlobalCallState.connecting || _activeCallId != event.callId) {
        await callController.leaveMeeting();
        callController.dispose();
        return;
      }

      if (callController.fatalError != null || callController.room == null) {
        final msg =
            callController.fatalError ?? 'Unable to connect to the video call.';
        callController.dispose();
        callController = null;
        throw Exception(msg);
      }

      _handledCallIds.add(event.callId);
      _state = GlobalCallState.connected;
      _activeIncomingCall = null;
      _errorMessage = null;

      await _videoCallNavigator(
        event: event,
        session: session,
        controller: callController,
      );
      callController = null;
      notifyListeners();
    } catch (e) {
      callController?.dispose();

      // Do not override if already cancelled externally
      if (_activeCallId != event.callId) {
        return;
      }

      final err = ApiErrorHandler.handle(e);
      _handledCallIds.add(event.callId);
      unawaited(_unsubscribeIncomingCallChannel(event.callId));

      _state = GlobalCallState.failed;
      _errorMessage = err.message;
      _activeIncomingCall = null;
      _activeCallId = null;
      notifyListeners();

      _showErrorToast(err.message);

      if (err.statusCode == 403) {
        onInvalidProjectMembership?.call(event.projectId);
      }

      _state = GlobalCallState.idle;
      notifyListeners();
    }
  }

  void _dismissAsEnded(int callId, String toastMessage) {
    _handledCallIds.add(callId);
    unawaited(_unsubscribeIncomingCallChannel(callId));
    _state = GlobalCallState.cancelled;
    _activeIncomingCall = null;
    _activeCallId = null;
    _errorMessage = null;
    notifyListeners();
    _showInfoToast(toastMessage);
    _state = GlobalCallState.idle;
    notifyListeners();
  }

  /// Declines the active incoming call locally without calling `/end`.
  /// Preserves the receiver's current screen underneath.
  Future<void> declineIncomingCall() async {
    if (_state != GlobalCallState.incoming || _activeIncomingCall == null) {
      return;
    }

    final event = _activeIncomingCall!;
    _ringingTimer?.cancel();
    _ringingTimer = null;
    _state = GlobalCallState.rejecting;
    notifyListeners();

    _handledCallIds.add(event.callId);
    unawaited(_unsubscribeIncomingCallChannel(event.callId));

    _activeIncomingCall = null;
    _activeCallId = null;
    _errorMessage = null;
    _state = GlobalCallState.idle;
    notifyListeners();
  }

  /// Called when `VideoCallScreen` closes so global call state returns to idle.
  void onVideoCallScreenClosed(int callId) {
    if (_activeCallId == callId) {
      _activeCallId = null;
      _activeIncomingCall = null;
      _errorMessage = null;
      _state = GlobalCallState.idle;
      notifyListeners();
    }
  }

  /// Resets all incoming call state and handled-call history on logout or account switch.
  void reset() {
    _ringingTimer?.cancel();
    _ringingTimer = null;
    final currentId = _activeCallId;
    if (currentId != null && _state != GlobalCallState.connected) {
      unawaited(_unsubscribeIncomingCallChannel(currentId));
    }
    _handledCallIds.clear();
    _activeIncomingCall = null;
    _activeCallId = null;
    _errorMessage = null;
    _state = GlobalCallState.idle;
    notifyListeners();
  }
}
