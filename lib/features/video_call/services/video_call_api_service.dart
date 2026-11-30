import 'package:projectchat/core/config/api_endpoints.dart';
import 'package:projectchat/core/network/api_client.dart';

import '../models/call_message_model.dart';
import '../models/call_participant_model.dart';
import '../models/meeting_model.dart';
import '../models/video_call_model.dart';

/// REST API service for Video Calls & Scheduled Meetings.
/// Reuses [ApiClient] and [ApiEndpoints] with Sanctum Bearer authentication.
class VideoCallApiService {
  const VideoCallApiService();

  /// GET /projects/{projectId}/calls
  Future<ProjectMeetingsResponse> listProjectCalls(dynamic projectId) async {
    final json = await ApiClient.get(ApiEndpoints.projectVideoCalls(projectId));
    return ProjectMeetingsResponse.fromJson(json);
  }

  /// POST /projects/{projectId}/calls
  Future<VideoCallSessionModel> startInstantCall({
    required dynamic projectId,
    required String title,
  }) async {
    final json = await ApiClient.post(
      ApiEndpoints.startVideoCall(projectId),
      body: {'title': title.trim()},
    );
    return VideoCallSessionModel.fromJson(json);
  }

  /// POST /projects/{projectId}/calls/schedule
  Future<MeetingModel> scheduleMeeting({
    required dynamic projectId,
    required String title,
    required String scheduledAt,
    required int durationMinutes,
    String? description,
    bool createCalendarEvent = true,
  }) async {
    final body = <String, dynamic>{
      'title': title.trim(),
      'scheduled_at': scheduledAt,
      'duration_minutes': durationMinutes,
      'create_calendar_event': createCalendarEvent,
    };
    if (description != null && description.trim().isNotEmpty) {
      body['description'] = description.trim();
    }

    final json = await ApiClient.post(
      ApiEndpoints.scheduleVideoCall(projectId),
      body: body,
    );

    final data = json['data'];
    if (data is Map<String, dynamic>) {
      final callMap = data['call'] is Map<String, dynamic>
          ? data['call'] as Map<String, dynamic>
          : data;
      return MeetingModel.fromJson(callMap);
    }
    return MeetingModel.fromJson(json);
  }

  /// GET /projects/{projectId}/calls/{callId}
  Future<VideoCallSessionModel> getCallDetails({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    final json = await ApiClient.get(
      ApiEndpoints.videoCallDetails(projectId, callId),
    );
    return VideoCallSessionModel.fromJson(json);
  }

  /// POST /projects/{projectId}/calls/{callId}/join
  Future<VideoCallSessionModel> joinCall({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    final json = await ApiClient.post(
      ApiEndpoints.joinVideoCall(projectId, callId),
    );
    return VideoCallSessionModel.fromJson(json);
  }

  /// POST /projects/{projectId}/calls/{callId}/leave
  Future<void> leaveCall({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    await ApiClient.post(
      ApiEndpoints.leaveVideoCall(projectId, callId),
      maxRetries: 0,
    );
  }

  /// POST /projects/{projectId}/calls/{callId}/end
  Future<void> endCall({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    await ApiClient.post(
      ApiEndpoints.endVideoCall(projectId, callId),
      maxRetries: 0,
    );
  }

  /// GET /projects/{projectId}/calls/{callId}/participants
  Future<List<CallParticipantModel>> getParticipants({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    final json = await ApiClient.get(
      ApiEndpoints.callParticipants(projectId, callId),
    );
    final raw = json['data'] ?? json['participants'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => CallParticipantModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    if (raw is Map && raw['participants'] is List) {
      return (raw['participants'] as List)
          .whereType<Map>()
          .map((e) => CallParticipantModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return const [];
  }

  /// GET /projects/{projectId}/calls/{callId}/messages
  Future<List<CallMessageModel>> getMessages({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    final json = await ApiClient.get(
      ApiEndpoints.callMessages(projectId, callId),
    );
    final raw = json['data'] ?? json['messages'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => CallMessageModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    if (raw is Map && raw['messages'] is List) {
      return (raw['messages'] as List)
          .whereType<Map>()
          .map((e) => CallMessageModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return const [];
  }

  /// POST /projects/{projectId}/calls/{callId}/messages
  Future<CallMessageModel> sendMessage({
    required dynamic projectId,
    required dynamic callId,
    required String body,
  }) async {
    final json = await ApiClient.post(
      ApiEndpoints.sendCallMessage(projectId, callId),
      body: {'body': body.trim()},
    );
    final raw = json['data'] ?? json['message'] ?? json;
    if (raw is Map) {
      return CallMessageModel.fromJson(Map<String, dynamic>.from(raw));
    }
    return CallMessageModel(
      id: DateTime.now().millisecondsSinceEpoch,
      callId: int.tryParse(callId.toString()) ?? 0,
      userId: 0,
      senderName: 'You',
      body: body.trim(),
      createdAt: DateTime.now(),
    );
  }

  /// POST /projects/{projectId}/calls/{callId}/react
  Future<void> sendReaction({
    required dynamic projectId,
    required dynamic callId,
    required String reaction,
  }) async {
    await ApiClient.post(
      ApiEndpoints.sendCallReaction(projectId, callId),
      body: {'reaction': reaction},
      maxRetries: 0,
    );
  }

  /// POST /projects/{projectId}/calls/{callId}/kick/{userId}
  Future<void> kickParticipant({
    required dynamic projectId,
    required dynamic callId,
    required dynamic userId,
  }) async {
    await ApiClient.post(
      ApiEndpoints.kickCallParticipant(projectId, callId, userId),
      maxRetries: 0,
    );
  }
}
