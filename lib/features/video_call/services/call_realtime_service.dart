import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/data/services/realtime_chat_service.dart';

/// Payload emitted when a project member starts an instant meeting.
class IncomingCallEvent {
  final int callId;
  final int projectId;
  final String projectName;
  final String title;
  final String callType;
  final int? hostId;
  final String hostName;
  final String? hostAvatarUrl;
  final String? hostAvatarColor;

  const IncomingCallEvent({
    required this.callId,
    required this.projectId,
    required this.projectName,
    required this.title,
    this.callType = 'Video Call',
    this.hostId,
    required this.hostName,
    this.hostAvatarUrl,
    this.hostAvatarColor,
  });

  IncomingCallEvent copyWith({
    String? projectName,
    String? title,
    String? callType,
    String? hostName,
    String? hostAvatarUrl,
    String? hostAvatarColor,
  }) {
    return IncomingCallEvent(
      callId: callId,
      projectId: projectId,
      projectName: projectName ?? this.projectName,
      title: title ?? this.title,
      callType: callType ?? this.callType,
      hostId: hostId,
      hostName: hostName ?? this.hostName,
      hostAvatarUrl: hostAvatarUrl ?? this.hostAvatarUrl,
      hostAvatarColor: hostAvatarColor ?? this.hostAvatarColor,
    );
  }

  factory IncomingCallEvent.fromJson(
    Map<String, dynamic> json, {
    int? fallbackProjectId,
  }) {
    final root = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final callRaw = root['call'] is Map
        ? Map<String, dynamic>.from(root['call'] as Map)
        : (root['meeting'] is Map
            ? Map<String, dynamic>.from(root['meeting'] as Map)
            : root);
    final hostRaw = callRaw['host'] ??
        root['host'] ??
        callRaw['started_by'] ??
        root['started_by'];
    final hostMap =
        hostRaw is Map ? Map<String, dynamic>.from(hostRaw) : null;
    final projectRaw = callRaw['project'] ?? root['project'];
    final projectMap =
        projectRaw is Map ? Map<String, dynamic>.from(projectRaw) : null;

    final resolvedProjectId = _parseInt(
          callRaw['project_id'] ??
              callRaw['projectId'] ??
              root['project_id'] ??
              root['projectId'] ??
              projectMap?['id'] ??
              fallbackProjectId,
        ) ??
        0;

    final rawType = (callRaw['call_type'] ??
            callRaw['type'] ??
            root['call_type'] ??
            root['type'] ??
            '')
        .toString()
        .trim()
        .toLowerCase();
    final resolvedCallType = switch (rawType) {
      'audio' || 'voice' => 'Audio Call',
      'scheduled' => 'Scheduled Video Call',
      'instant' || 'video' || '' => 'Video Call',
      _ => rawType[0].toUpperCase() + rawType.substring(1),
    };

    return IncomingCallEvent(
      callId: _parseInt(
            callRaw['id'] ??
                callRaw['call_id'] ??
                root['call_id'] ??
                root['id'],
          ) ??
          0,
      projectId: resolvedProjectId,
      projectName: callRaw['project_name']?.toString() ??
          root['project_name']?.toString() ??
          projectMap?['name']?.toString() ??
          'Project Meeting',
      title: callRaw['title']?.toString() ??
          root['title']?.toString() ??
          'Instant Video Call',
      callType: resolvedCallType,
      hostId: _parseInt(callRaw['host_id'] ?? root['host_id'] ?? hostMap?['id']),
      hostName: callRaw['host_name']?.toString() ??
          root['host_name']?.toString() ??
          hostMap?['name']?.toString() ??
          'Team Member',
      hostAvatarUrl: hostMap?['avatar_url']?.toString() ??
          hostMap?['avatar']?.toString() ??
          callRaw['host_avatar_url']?.toString() ??
          root['host_avatar_url']?.toString(),
      hostAvatarColor: hostMap?['avatar_color']?.toString(),
    );
  }
}

/// Real-time call event coordinator layered on top of [RealtimeChatService].
/// Uses Pusher for app-level call signaling & incoming call notifications;
/// LiveKit remains the authoritative source for media connectivity.
class CallRealtimeService {
  CallRealtimeService._() {
    RealtimeChatService.instance.onCallEvent = _handlePusherEvent;
  }

  static final CallRealtimeService instance = CallRealtimeService._();

  final Set<int> _seenIncomingCallIds = {};
  final StreamController<IncomingCallEvent> _incomingCallController =
      StreamController<IncomingCallEvent>.broadcast();
  final StreamController<int> _callEndedController =
      StreamController<int>.broadcast();

  Stream<IncomingCallEvent> get incomingCalls => _incomingCallController.stream;
  Stream<int> get callEndedIds => _callEndedController.stream;

  // Active call listeners keyed by callId
  final Map<int, void Function(Map<String, dynamic>)> _onCallEnded = {};
  final Map<int, void Function(Map<String, dynamic>)> _onParticipantJoined = {};
  final Map<int, void Function(Map<String, dynamic>)> _onParticipantLeft = {};
  final Map<int, void Function(Map<String, dynamic>)> _onCallMessage = {};
  final Map<int, void Function(Map<String, dynamic>)> _onCallReaction = {};

  /// Subscribes to `private-call.{callId}` for real-time call lifecycle events.
  Future<void> subscribeToCall(
    int callId, {
    void Function(Map<String, dynamic>)? onCallEnded,
    void Function(Map<String, dynamic>)? onParticipantJoined,
    void Function(Map<String, dynamic>)? onParticipantLeft,
    void Function(Map<String, dynamic>)? onCallMessage,
    void Function(Map<String, dynamic>)? onCallReaction,
  }) async {
    if (onCallEnded != null) _onCallEnded[callId] = onCallEnded;
    if (onParticipantJoined != null) {
      _onParticipantJoined[callId] = onParticipantJoined;
    }
    if (onParticipantLeft != null) {
      _onParticipantLeft[callId] = onParticipantLeft;
    }
    if (onCallMessage != null) _onCallMessage[callId] = onCallMessage;
    if (onCallReaction != null) _onCallReaction[callId] = onCallReaction;

    try {
      await RealtimeChatService.instance
          .subscribeChannel('private-call.$callId');
    } catch (e) {
      debugPrint(
          '[CallRealtimeService] Failed to subscribe private-call.$callId: $e');
    }
  }

  /// Subscribes to `private-call.{callId}` while an incoming call is ringing so
  /// host cancellations (`CallEnded`) are delivered immediately.
  Future<void> subscribeIncomingCallChannel(int callId) async {
    try {
      await RealtimeChatService.instance
          .subscribeChannel('private-call.$callId');
    } catch (e) {
      debugPrint(
          '[CallRealtimeService] Incoming call monitor subscribe failed ($callId): $e');
    }
  }

  /// Unsubscribes from `private-call.{callId}` if not actively in the call.
  Future<void> unsubscribeIncomingCallChannel(int callId) async {
    if (_onCallEnded.containsKey(callId)) return;
    await RealtimeChatService.instance
        .unsubscribeChannel('private-call.$callId', force: true);
  }

  /// Unsubscribes from `private-call.{callId}` and clears its callbacks.
  Future<void> unsubscribeFromCall(int callId) async {
    _onCallEnded.remove(callId);
    _onParticipantJoined.remove(callId);
    _onParticipantLeft.remove(callId);
    _onCallMessage.remove(callId);
    _onCallReaction.remove(callId);

    await RealtimeChatService.instance
        .unsubscribeChannel('private-call.$callId', force: true);
  }

  /// Subscribes persistently to `presence-project.{projectId}` so project
  /// members receive `CallStarted` events from any screen.
  Future<bool> ensureProjectCallSubscription(
    dynamic projectId, {
    bool persistent = true,
  }) async {
    try {
      await RealtimeChatService.instance.subscribeChannel(
        'presence-project.$projectId',
        persistent: persistent,
      );
      return true;
    } catch (e) {
      debugPrint(
          '[CallRealtimeService] Project channel subscription skipped ($projectId): $e');
      return false;
    }
  }

  /// Unsubscribes a persistent project channel (e.g. membership removed or logout).
  Future<void> removeProjectCallSubscription(dynamic projectId) async {
    await RealtimeChatService.instance.unsubscribeChannel(
      'presence-project.$projectId',
      force: true,
    );
  }

  void markCallSeen(int callId) {
    _seenIncomingCallIds.add(callId);
  }

  /// Clears seen call IDs and active call callbacks on logout or account switch.
  void reset() {
    _seenIncomingCallIds.clear();
    _onCallEnded.clear();
    _onParticipantJoined.clear();
    _onParticipantLeft.clear();
    _onCallMessage.clear();
    _onCallReaction.clear();
  }

  void _handlePusherEvent(
    String channelName,
    String eventName,
    Map<String, dynamic> data,
  ) {
    final normalized = eventName.replaceAll(r'App\Events\', '').toLowerCase();
    final callIdFromChannel = _extractCallId(channelName);
    final projectIdFromChannel = _extractProjectId(channelName);
    final dataRoot = data['data'] is Map
        ? Map<String, dynamic>.from(data['data'] as Map)
        : data;
    final nestedCall = dataRoot['call'] is Map
        ? Map<String, dynamic>.from(dataRoot['call'] as Map)
        : (data['call'] is Map
            ? Map<String, dynamic>.from(data['call'] as Map)
            : null);
    final callId = callIdFromChannel ??
        _parseInt(
          dataRoot['call_id'] ??
              dataRoot['id'] ??
              nestedCall?['id'] ??
              nestedCall?['call_id'] ??
              data['call_id'],
        );

    switch (normalized) {
      case 'callstarted':
      case 'call.started':
        final incoming = IncomingCallEvent.fromJson(
          data,
          fallbackProjectId: projectIdFromChannel,
        );
        final currentUserId = SessionManager.instance.userId;
        if (incoming.callId > 0 &&
            incoming.hostId != currentUserId &&
            !_seenIncomingCallIds.contains(incoming.callId)) {
          _seenIncomingCallIds.add(incoming.callId);
          _incomingCallController.add(incoming);
        }
        break;
      case 'callended':
      case 'call.ended':
      case 'callcancelled':
      case 'call.cancelled':
        if (callId != null && callId > 0) {
          _onCallEnded[callId]?.call(data);
          _callEndedController.add(callId);
        }
        break;
      case 'callparticipantjoined':
      case 'participantjoined':
      case 'call.participant.joined':
        if (callId != null) _onParticipantJoined[callId]?.call(data);
        break;
      case 'callparticipantleft':
      case 'participantleft':
      case 'call.participant.left':
      case 'callparticipantkicked':
        if (callId != null) _onParticipantLeft[callId]?.call(data);
        break;
      case 'callmessagesent':
      case 'call.message.sent':
        if (callId != null) _onCallMessage[callId]?.call(data);
        break;
      case 'callreaction':
      case 'call.reaction':
      case 'callhandraised':
        if (callId != null) _onCallReaction[callId]?.call(data);
        break;
      default:
        debugPrint('[CallRealtimeService] Unhandled event $eventName on $channelName');
    }
  }

  int? _extractCallId(String channelName) {
    if (!channelName.startsWith('private-call.')) return null;
    return int.tryParse(channelName.replaceFirst('private-call.', ''));
  }

  int? _extractProjectId(String channelName) {
    if (channelName.startsWith('presence-project.')) {
      return int.tryParse(channelName.replaceFirst('presence-project.', ''));
    }
    if (channelName.startsWith('private-project.')) {
      return int.tryParse(channelName.replaceFirst('private-project.', ''));
    }
    return null;
  }
}

int? _parseInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v != null) return int.tryParse(v.toString());
  return null;
}
