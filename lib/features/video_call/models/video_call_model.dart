import 'call_message_model.dart';
import 'call_participant_model.dart';
import 'meeting_model.dart';

/// Response model for starting or joining a LiveKit video call.
class VideoCallSessionModel {
  final MeetingModel call;
  final String token;
  final String livekitUrl;
  final List<CallParticipantModel> participants;
  final List<CallMessageModel> messages;

  const VideoCallSessionModel({
    required this.call,
    required this.token,
    required this.livekitUrl,
    this.participants = const [],
    this.messages = const [],
  });

  bool get hasValidCredentials =>
      token.trim().isNotEmpty && livekitUrl.trim().isNotEmpty;

  factory VideoCallSessionModel.fromJson(Map<String, dynamic> json) {
    final root = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : (json['data'] is Map
            ? Map<String, dynamic>.from(json['data'] as Map)
            : json);

    final callRaw = root['call'] ?? root['meeting'] ?? root;
    final callMap = callRaw is Map
        ? Map<String, dynamic>.from(callRaw)
        : <String, dynamic>{};

    final token = (root['token'] ??
            root['livekit_token'] ??
            root['access_token'] ??
            callMap['token'] ??
            '')
        .toString();

    final livekitUrl = (root['livekitUrl'] ??
            root['livekit_url'] ??
            root['url'] ??
            root['ws_url'] ??
            callMap['livekitUrl'] ??
            callMap['livekit_url'] ??
            '')
        .toString();

    final rawParticipants = root['participants'] ?? callMap['participants'];
    final participants = rawParticipants is List
        ? rawParticipants
            .whereType<Map>()
            .map((e) => CallParticipantModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <CallParticipantModel>[];

    final rawMessages = root['messages'] ?? callMap['messages'];
    final messages = rawMessages is List
        ? rawMessages
            .whereType<Map>()
            .map((e) => CallMessageModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <CallMessageModel>[];

    return VideoCallSessionModel(
      call: MeetingModel.fromJson(callMap),
      token: token,
      livekitUrl: livekitUrl,
      participants: participants,
      messages: messages,
    );
  }
}
