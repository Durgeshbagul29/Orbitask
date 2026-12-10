import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:projectchat/core/error/api_error_handler.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/data/services/permission_service.dart';

import '../models/call_message_model.dart';
import '../models/call_participant_model.dart';
import '../models/call_reaction_model.dart';
import '../models/meeting_model.dart';
import '../models/video_call_model.dart';
import '../services/call_audio_service.dart';
import '../services/call_lifecycle_service.dart';
import '../services/call_realtime_service.dart';
import '../services/livekit_service.dart';
import '../services/video_call_api_service.dart';
import 'call_connection_controller.dart';
import 'participant_controller.dart';
import 'screen_share_controller.dart';

export '../models/call_reaction_model.dart'
    show CallReactionOption, FloatingReaction;

/// Primary controller for an active LiveKit video meeting session.
/// Coordinates [LiveKitService], [ParticipantController], [ScreenShareController],
/// [CallConnectionController], and [CallLifecycleService].
class VideoCallController extends ChangeNotifier {
  final dynamic projectId;
  final int callId;
  final String projectName;
  final VideoCallApiService _api;
  final LiveKitService _liveKit;
  final CallConnectionController connectionController;
  final ParticipantController participantController;
  final ScreenShareController screenShareController;

  factory VideoCallController({
    required dynamic projectId,
    required int callId,
    required String projectName,
    MeetingModel? initialMeeting,
    VideoCallSessionModel? preloadedSession,
    VideoCallApiService? api,
    LiveKitService? liveKit,
  }) {
    final lk = liveKit ?? LiveKitService();
    return VideoCallController._internal(
      projectId: projectId,
      callId: callId,
      projectName: projectName,
      initialMeeting: initialMeeting,
      preloadedSession: preloadedSession,
      api: api ?? const VideoCallApiService(),
      liveKit: lk,
      connectionController: CallConnectionController(),
      participantController: ParticipantController(),
      screenShareController: ScreenShareController(liveKit: lk),
    );
  }

  VideoCallController._internal({
    required this.projectId,
    required this.callId,
    required this.projectName,
    MeetingModel? initialMeeting,
    VideoCallSessionModel? preloadedSession,
    required VideoCallApiService api,
    required LiveKitService liveKit,
    required this.connectionController,
    required this.participantController,
    required this.screenShareController,
  })  : _meeting = initialMeeting,
        _session = preloadedSession,
        _api = api,
        _liveKit = liveKit {
    connectionController.onNetworkRestored = _handleNetworkRestored;
    participantController.addListener(_safeNotify);
    screenShareController.addListener(_safeNotify);
  }

  bool _disposed = false;
  bool _isJoining = false;
  bool _isLeaving = false;
  bool _hasLeft = false;
  bool _endedByHost = false;
  bool _callEndedRemotely = false;
  bool _remoteCleanupComplete = false;
  String? _fatalError;

  MeetingModel? _meeting;
  VideoCallSessionModel? _session;
  Room? _room;

  // Media controls
  bool _micEnabled = false;
  bool _cameraEnabled = false;
  bool _mutedByAudioInterruption = false;
  CameraPosition _cameraPosition = CameraPosition.front;

  // Duration timer
  Timer? _durationTimer;
  Duration _elapsed = Duration.zero;

  // Chat & Reactions
  final List<CallMessageModel> _messages = [];
  final List<FloatingReaction> _floatingReactions = [];
  bool _isLoadingMessages = false;
  String? _messagesError;
  bool _isSendingMessage = false;

  VoidCallback? get onSystemScreenShareStoppedNotice =>
      screenShareController.onSystemScreenShareStoppedNotice;
  set onSystemScreenShareStoppedNotice(VoidCallback? value) {
    screenShareController.onSystemScreenShareStoppedNotice = value;
  }

  // Getters
  MeetingModel? get meeting => _meeting;
  Room? get room => _room;
  bool get isJoining => _isJoining;
  bool get isLeaving => _isLeaving;
  bool get hasLeft => _hasLeft;
  bool get endedByHost => _endedByHost;
  bool get callEndedRemotely => _callEndedRemotely;
  bool get remoteCleanupComplete => _remoteCleanupComplete;
  bool get isMeetingEnded => _endedByHost || _callEndedRemotely;
  String? get fatalError => _fatalError;

  bool get micEnabled => _micEnabled;
  bool get cameraEnabled => _cameraEnabled;
  bool get screenShareEnabled => screenShareController.isEnabled;
  bool get isTogglingScreenShare => screenShareController.isToggling;
  bool get handRaised => participantController.localHandRaised;
  CameraPosition get cameraPosition => _cameraPosition;
  CallVideoQuality get videoQuality => _liveKit.videoQuality;
  String? get selectedVideoDeviceId => _liveKit.selectedVideoDeviceId;
  Duration get elapsed => _elapsed;

  List<CallMessageModel> get messages => List.unmodifiable(_messages);
  List<FloatingReaction> get floatingReactions =>
      List.unmodifiable(_floatingReactions);
  bool get isLoadingMessages => _isLoadingMessages;
  String? get messagesError => _messagesError;
  bool get isSendingMessage => _isSendingMessage;

  bool get isHost {
    final uid = SessionManager.instance.userId;
    if (uid == null) return false;
    if (_meeting?.hostId == uid) return true;
    final me = participantController.backendMetaByUserId(uid);
    return me?.isHost == true || me?.isCoHost == true;
  }

  bool get canEndForEveryone =>
      isHost || PermissionService.hasPermission('calls.end_all');

  bool get canKickParticipants =>
      isHost || PermissionService.hasPermission('calls.kick');

  /// All LiveKit participants (local + remote).
  List<Participant> get livekitParticipants => participantController.participants;

  int get participantCount => participantController.count;

  /// Returns the currently active screen share track & participant, if any.
  ({Participant participant, TrackPublication publication})?
      get activeScreenShare =>
          screenShareController.findActiveScreenShare(livekitParticipants);

  bool isParticipantHandRaised(Participant p) =>
      participantController.isHandRaised(p);

  bool isParticipantSpeaking(Participant p) =>
      participantController.isSpeaking(p);

  bool isParticipantScreenSharing(Participant p) =>
      participantController.isScreenSharing(p);

  CallParticipantModel? backendMetaFor(Participant p) =>
      participantController.backendMetaFor(p);

  String? get pinnedParticipantIdentity =>
      participantController.pinnedParticipantIdentity;
  Participant? get pinnedParticipant => participantController.pinnedParticipant;
  String? get fullScreenParticipantIdentity =>
      participantController.fullScreenParticipantIdentity;
  Participant? get fullScreenParticipant =>
      participantController.fullScreenParticipant;

  bool isParticipantPinned(Participant p) =>
      participantController.pinnedParticipantIdentity == p.identity;

  void togglePinParticipant(Participant p) =>
      participantController.togglePinParticipant(p.identity);

  void unpinParticipant() => participantController.unpinParticipant();

  void enterFullScreen(Participant p) =>
      participantController.enterFullScreen(p.identity);

  void exitFullScreen() => participantController.exitFullScreen();

  void toggleFullScreen(Participant p) =>
      participantController.toggleFullScreen(p.identity);

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  dynamic get _effectiveProjectId {
    final isMissing = projectId == null ||
        projectId == 0 ||
        projectId.toString().trim().isEmpty ||
        projectId.toString().trim() == '0';
    if (isMissing && (_meeting?.projectId ?? 0) > 0) {
      return _meeting!.projectId;
    }
    return projectId;
  }

  /// Joins the meeting via Laravel API (if needed) and connects to LiveKit.
  Future<void> joinAndConnect({
    required bool enableMicrophone,
    required bool enableCamera,
    CameraPosition cameraPosition = CameraPosition.front,
  }) async {
    if (_isJoining || _hasLeft) return;
    _isJoining = true;
    _fatalError = null;
    _micEnabled = enableMicrophone;
    _cameraEnabled = enableCamera;
    _cameraPosition = cameraPosition;
    _safeNotify();

    try {
      // 1. Obtain valid LiveKit credentials from backend if not preloaded
      if (_session == null || !_session!.hasValidCredentials) {
        _session = await _api.joinCall(
          projectId: _effectiveProjectId,
          callId: callId,
        );
      }

      final session = _session!;
      _meeting = session.call;
      participantController.syncBackendParticipants(
        session.participants,
        syncHandRaise: true,
      );
      if (session.messages.isNotEmpty) {
        _messages
          ..clear()
          ..addAll(session.messages);
      }

      // 2. Validate credentials
      final validationError = connectionController.validateCredentials(
        livekitUrl: session.livekitUrl,
        token: session.token,
      );
      if (validationError != null) {
        _fatalError = validationError;
        connectionController.setFailed(validationError);
        _isJoining = false;
        _safeNotify();
        return;
      }

      // 3. Register active meeting with centralized lifecycle & task-removal guard
      await CallLifecycleService.instance.registerActiveMeeting(
        callId: callId,
        projectId: projectId,
        cleanupHandler: (reason) => _cleanupResources(reason: reason),
      );

      // 4. Initialize audio routing & phone-call interruption handling
      CallAudioService.instance.onAudioInterruptionChanged =
          _handleAudioInterruption;
      await CallAudioService.instance.initialize(defaultSpeaker: true);

      // 5. Connect to LiveKit with bounded retries
      final connected = await connectionController.executeWithRetry(() async {
        _room = await _liveKit.connect(
          url: session.livekitUrl,
          token: session.token,
          enableMicrophone: _micEnabled,
          enableCamera: _cameraEnabled,
          cameraPosition: _cameraPosition,
          onRoomEvent: _onRoomEvent,
        );
      });

      if (!connected) {
        _fatalError = connectionController.errorMessage ??
            'Failed to connect to the video call.';
        await CallLifecycleService.instance.cleanupActiveMeeting(
          reason: 'connection_lost',
        );
        _isJoining = false;
        _safeNotify();
        return;
      }

      participantController.attachRoom(_room);
      final lp = _room?.localParticipant;
      if (lp != null) {
        _micEnabled = lp.isMicrophoneEnabled();
        _cameraEnabled = lp.isCameraEnabled();
        screenShareController.syncFromLocalParticipant(lp);
      }

      // 6. Start call duration timer
      _startTimer();

      // 7. Subscribe to Pusher private-call.{callId}
      await CallRealtimeService.instance.subscribeToCall(
        callId,
        onCallEnded: (_) => _handleRemoteCallEnded(),
        onParticipantJoined: (_) => refreshParticipants(),
        onParticipantLeft: (_) => refreshParticipants(),
        onCallMessage: _handleRemoteChatMessage,
        onCallReaction: _handleRemoteReaction,
      );

      // 8. Fetch initial messages & participants
      refreshParticipants();
      fetchMessages();
    } catch (e) {
      final err = ApiErrorHandler.handle(e);
      _fatalError = err.message;
      connectionController.setFailed(err.message);
      await CallLifecycleService.instance.clearRegistration();
    } finally {
      _isJoining = false;
      _safeNotify();
    }
  }

  Future<void> retryConnection() async {
    _fatalError = null;
    _session = null; // Fetch fresh token on retry
    await joinAndConnect(
      enableMicrophone: _micEnabled,
      enableCamera: _cameraEnabled,
      cameraPosition: _cameraPosition,
    );
  }

  void _handleNetworkRestored() {
    if (_disposed || _hasLeft || _isJoining) return;
    if (!(_liveKit.isConnected)) {
      retryConnection();
    }
  }

  Future<void> _handleAudioInterruption(bool interrupted) async {
    if (_disposed || _hasLeft || _isLeaving) return;
    if (interrupted && _micEnabled) {
      _mutedByAudioInterruption = true;
      try {
        await _liveKit.setMicrophoneEnabled(false);
        _micEnabled = false;
        _safeNotify();
      } catch (_) {}
    } else if (!interrupted && _mutedByAudioInterruption) {
      _mutedByAudioInterruption = false;
      try {
        await _liveKit.setMicrophoneEnabled(true);
        _micEnabled = true;
        _safeNotify();
      } catch (_) {}
    }
  }

  void _startTimer() {
    _durationTimer?.cancel();
    final startedAt = _meeting?.startedAt;
    if (startedAt != null) {
      final diff = DateTime.now().difference(startedAt);
      _elapsed = diff.isNegative ? Duration.zero : diff;
    } else {
      _elapsed = Duration.zero;
    }
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed) return;
      _elapsed += const Duration(seconds: 1);
      _safeNotify();
    });
  }

  // ---------------------------------------------------------------------------
  // LiveKit Room Events
  // ---------------------------------------------------------------------------

  void _onRoomEvent(RoomEvent event) {
    if (_disposed) return;

    if (event is RoomReconnectingEvent) {
      connectionController.setReconnecting('Reconnecting to meeting...');
    } else if (event is RoomReconnectedEvent) {
      connectionController.setConnected();
    } else if (event is RoomDisconnectedEvent) {
      if (event.reason == DisconnectReason.roomDeleted) {
        _handleRemoteCallEnded();
        return;
      }
      if (!_isLeaving && !_hasLeft && !_callEndedRemotely) {
        connectionController
            .setFailed('Disconnected from meeting. Tap Retry to rejoin.');
      }
    } else if (event is ParticipantDisconnectedEvent) {
      participantController
          .handleParticipantDisconnected(event.participant.identity);
    } else if (event is ActiveSpeakersChangedEvent) {
      participantController.updateActiveSpeakers(event.speakers);
    } else if (event is DataReceivedEvent) {
      _handleLiveKitData(event);
    } else if (event is LocalTrackUnpublishedEvent) {
      if (event.publication.source == TrackSource.screenShareVideo) {
        screenShareController.handleLocalTrackUnpublished();
      }
    }

    _safeNotify();
  }

  void _handleLiveKitData(DataReceivedEvent event) {
    try {
      final raw = utf8.decode(event.data);
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final type = decoded['type']?.toString();
      final senderName = event.participant?.name.isNotEmpty == true
          ? event.participant!.name
          : (decoded['sender_name']?.toString() ?? 'Participant');

      if (type == 'reaction') {
        final emoji = decoded['emoji']?.toString() ?? '👍';
        _addFloatingReaction(emoji, senderName);
      } else if (type == 'hand_raise') {
        final raised = decoded['raised'] == true;
        final identity = event.participant?.identity ?? '';
        participantController.setRemoteHandRaised(identity, raised);
      }
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Media & Settings Controls
  // ---------------------------------------------------------------------------

  Future<void> toggleMicrophone() async {
    final target = !_micEnabled;
    _mutedByAudioInterruption = false;
    try {
      await _liveKit.setMicrophoneEnabled(target);
      _micEnabled = target;
      _safeNotify();
    } catch (e) {
      debugPrint('[VideoCallController] toggleMicrophone error: $e');
      rethrow;
    }
  }

  Future<void> toggleCamera() async {
    final target = !_cameraEnabled;
    try {
      await _liveKit.setCameraEnabled(target);
      _cameraEnabled = target;
      _safeNotify();
    } catch (e) {
      debugPrint('[VideoCallController] toggleCamera error: $e');
      rethrow;
    }
  }

  Future<void> switchCamera() async {
    final next = _cameraPosition == CameraPosition.front
        ? CameraPosition.back
        : CameraPosition.front;
    try {
      await _liveKit.switchCamera(next);
      _cameraPosition = next;
      _safeNotify();
    } catch (e) {
      debugPrint('[VideoCallController] switchCamera error: $e');
      rethrow;
    }
  }

  Future<void> selectVideoInput(MediaDevice device) async {
    try {
      await _liveKit.selectVideoInput(device);
      _safeNotify();
    } catch (e) {
      debugPrint('[VideoCallController] selectVideoInput error: $e');
      rethrow;
    }
  }

  Future<void> selectAudioInput(MediaDevice device) async {
    try {
      await CallAudioService.instance.selectAudioInput(device);
      await _liveKit.selectAudioInput(device);
      _safeNotify();
    } catch (e) {
      debugPrint('[VideoCallController] selectAudioInput error: $e');
      rethrow;
    }
  }

  Future<void> setVideoQuality(CallVideoQuality quality) async {
    try {
      await _liveKit.setVideoQuality(quality);
      _safeNotify();
    } catch (e) {
      debugPrint('[VideoCallController] setVideoQuality error: $e');
      rethrow;
    }
  }

  Future<bool> toggleScreenShare() {
    return screenShareController.toggle(canToggle: !_isLeaving && !_hasLeft);
  }

  // ---------------------------------------------------------------------------
  // Hand Raise & Emoji Reactions
  // ---------------------------------------------------------------------------

  Future<void> toggleHandRaise() async {
    final next = !participantController.localHandRaised;
    participantController.setLocalHandRaised(next);

    try {
      await _liveKit.publishData({
        'type': 'hand_raise',
        'raised': next,
        'sender_name': SessionManager.instance.currentUser?.name ?? 'You',
      });
    } catch (_) {}

    try {
      await _api.sendReaction(
        projectId: _effectiveProjectId,
        callId: callId,
        reaction: next ? 'hand_raise' : 'hand_lower',
      );
    } catch (_) {}
  }

  Future<void> sendEmojiReaction(String emoji, {String? backendKey}) async {
    final name = SessionManager.instance.currentUser?.name ?? 'You';
    _addFloatingReaction(emoji, name);

    try {
      await _liveKit.publishData({
        'type': 'reaction',
        'emoji': emoji,
        'sender_name': name,
      });
    } catch (_) {}

    if (backendKey != null) {
      try {
        await _api.sendReaction(
          projectId: _effectiveProjectId,
          callId: callId,
          reaction: backendKey,
        );
      } catch (_) {}
    }
  }

  void _addFloatingReaction(String emoji, String senderName) {
    final item = FloatingReaction(
      id: '${DateTime.now().microsecondsSinceEpoch}_$emoji',
      emoji: emoji,
      senderName: senderName,
      createdAt: DateTime.now(),
    );
    _floatingReactions.add(item);
    _safeNotify();

    Future.delayed(const Duration(seconds: 3), () {
      if (_disposed) return;
      _floatingReactions.removeWhere((r) => r.id == item.id);
      _safeNotify();
    });
  }

  // ---------------------------------------------------------------------------
  // Participants & In-Call Chat
  // ---------------------------------------------------------------------------

  Future<void> refreshParticipants() async {
    try {
      final list = await _api.getParticipants(
        projectId: _effectiveProjectId,
        callId: callId,
      );
      participantController.syncBackendParticipants(list);
    } catch (_) {}
  }

  Future<void> kickParticipant(int userId) async {
    await _api.kickParticipant(
      projectId: _effectiveProjectId,
      callId: callId,
      userId: userId,
    );
    participantController.removeBackendParticipant(userId);
  }

  Future<void> fetchMessages() async {
    _isLoadingMessages = true;
    _messagesError = null;
    _safeNotify();

    try {
      final msgs = await _api.getMessages(
        projectId: _effectiveProjectId,
        callId: callId,
      );
      _messages
        ..clear()
        ..addAll(msgs);
    } catch (e) {
      _messagesError = ApiErrorHandler.handle(e).message;
    } finally {
      _isLoadingMessages = false;
      _safeNotify();
    }
  }

  Future<void> sendChatMessage(String body) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty || _isSendingMessage) return;

    _isSendingMessage = true;
    _safeNotify();

    try {
      final msg = await _api.sendMessage(
        projectId: _effectiveProjectId,
        callId: callId,
        body: trimmed,
      );
      if (!_messages.any((m) => m.id == msg.id)) {
        _messages.add(msg);
      }
    } finally {
      _isSendingMessage = false;
      _safeNotify();
    }
  }

  void _handleRemoteChatMessage(Map<String, dynamic> data) {
    final raw = data['message'] is Map
        ? Map<String, dynamic>.from(data['message'] as Map)
        : data;
    final msg = CallMessageModel.fromJson(raw);
    if (msg.body.isNotEmpty && !_messages.any((m) => m.id == msg.id)) {
      _messages.add(msg);
      _safeNotify();
    }
  }

  void _handleRemoteReaction(Map<String, dynamic> data) {
    final reaction = data['reaction']?.toString() ?? '';
    final sender = data['user_name']?.toString() ??
        data['sender_name']?.toString() ??
        'Participant';
    if (reaction == 'hand_raise') {
      final uid = data['user_id']?.toString() ?? '';
      participantController.setRemoteHandRaised(uid, true);
    } else if (reaction == 'hand_lower') {
      final uid = data['user_id']?.toString() ?? '';
      participantController.setRemoteHandRaised(uid, false);
    } else if (reaction.isNotEmpty) {
      _addFloatingReaction(CallReactionOption.emojiForKey(reaction), sender);
    }
  }

  void _handleRemoteCallEnded() {
    if (_hasLeft || _isLeaving || _callEndedRemotely) return;
    _callEndedRemotely = true;
    _isLeaving = true;
    _safeNotify();
    unawaited(_finishRemoteCallEnded());
  }

  Future<void> _finishRemoteCallEnded() async {
    try {
      await CallLifecycleService.instance.cleanupActiveMeeting(
        reason: 'meeting_ended',
      );
    } catch (e) {
      debugPrint('[VideoCallController] remote cleanup error: $e');
    } finally {
      _session = null;
      _hasLeft = true;
      _isLeaving = false;
      _remoteCleanupComplete = true;
      _safeNotify();
    }
  }

  // ---------------------------------------------------------------------------
  // Leave / End & Centralized Cleanup
  // ---------------------------------------------------------------------------

  Future<void> leaveMeeting() async {
    if (_isLeaving || _hasLeft) return;
    _isLeaving = true;
    _safeNotify();

    try {
      await CallLifecycleService.instance.cleanupActiveMeeting(
        reason: 'user_left',
      );
      await _api.leaveCall(projectId: _effectiveProjectId, callId: callId);
    } catch (e) {
      debugPrint('[VideoCallController] leaveCall API error: $e');
    } finally {
      _session = null;
      _hasLeft = true;
      _isLeaving = false;
      _safeNotify();
    }
  }

  Future<void> endMeetingForEveryone() async {
    if (_isLeaving || _hasLeft) return;
    _isLeaving = true;
    _safeNotify();

    try {
      await _api.endCall(projectId: _effectiveProjectId, callId: callId);
      _endedByHost = true;
      await CallLifecycleService.instance.cleanupActiveMeeting(
        reason: 'meeting_ended',
      );
      _session = null;
      _hasLeft = true;
      _isLeaving = false;
      _safeNotify();
    } catch (e) {
      _isLeaving = false;
      _safeNotify();
      throw ApiErrorHandler.handle(e);
    }
  }

  Future<void> _cleanupResources({String reason = 'user_left'}) async {
    debugPrint('[VideoCallController] Cleaning up active meeting ($reason)');
    _durationTimer?.cancel();
    _durationTimer = null;
    _micEnabled = false;
    _cameraEnabled = false;
    _mutedByAudioInterruption = false;

    await CallRealtimeService.instance.unsubscribeFromCall(callId);
    await screenShareController.reset();
    await _liveKit.disconnect();
    await CallAudioService.instance.disposeAudio();
    participantController.clear();
    _room = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _durationTimer?.cancel();
    participantController.removeListener(_safeNotify);
    screenShareController.removeListener(_safeNotify);
    unawaited(
      CallLifecycleService.instance
          .cleanupActiveMeeting(reason: 'controller_disposed')
          .whenComplete(() {
        _liveKit.dispose();
        participantController.dispose();
        screenShareController.dispose();
        connectionController.dispose();
      }),
    );
    super.dispose();
  }
}
