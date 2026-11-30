/// In-call chat message model
class CallMessageModel {
  final int id;
  final int callId;
  final int userId;
  final String senderName;
  final String? senderAvatarUrl;
  final String? senderAvatarColor;
  final String body;
  final DateTime createdAt;

  const CallMessageModel({
    required this.id,
    required this.callId,
    required this.userId,
    required this.senderName,
    this.senderAvatarUrl,
    this.senderAvatarColor,
    required this.body,
    required this.createdAt,
  });

  factory CallMessageModel.fromJson(Map<String, dynamic> json) {
    final userRaw = json['user'] ?? json['sender'];
    final userMap = userRaw is Map ? Map<String, dynamic>.from(userRaw) : null;

    return CallMessageModel(
      id: _parseInt(json['id']) ?? 0,
      callId: _parseInt(json['call_id'] ?? json['video_call_id']) ?? 0,
      userId: _parseInt(json['user_id'] ?? userMap?['id']) ?? 0,
      senderName: json['sender_name']?.toString() ??
          userMap?['name']?.toString() ??
          'Participant',
      senderAvatarUrl: json['sender_avatar_url']?.toString() ??
          userMap?['avatar_url']?.toString(),
      senderAvatarColor: json['sender_avatar_color']?.toString() ??
          userMap?['avatar_color']?.toString(),
      body: json['body']?.toString() ?? json['message']?.toString() ?? '',
      createdAt: (json['created_at'] != null
              ? DateTime.tryParse(json['created_at'].toString())
              : null) ??
          DateTime.now(),
    );
  }
}

int? _parseInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v != null) return int.tryParse(v.toString());
  return null;
}
