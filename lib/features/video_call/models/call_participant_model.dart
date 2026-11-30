/// Participant in a video call (combines backend participant metadata + LiveKit media state).
class CallParticipantModel {
  final int userId;
  final String name;
  final String? avatarUrl;
  final String? avatarColor;
  final String role;
  final bool isHost;
  final bool isCoHost;
  final bool isMuted;
  final bool isCameraOff;
  final bool isScreenSharing;
  final bool isHandRaised;
  final bool isSpeaking;
  final bool isLocal;
  final String? livekitIdentity;
  final DateTime? joinedAt;

  const CallParticipantModel({
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.avatarColor,
    this.role = 'participant',
    this.isHost = false,
    this.isCoHost = false,
    this.isMuted = false,
    this.isCameraOff = true,
    this.isScreenSharing = false,
    this.isHandRaised = false,
    this.isSpeaking = false,
    this.isLocal = false,
    this.livekitIdentity,
    this.joinedAt,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (name.trim().isNotEmpty) {
      final clean = name.trim();
      return clean.substring(0, clean.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'U';
  }

  factory CallParticipantModel.fromJson(Map<String, dynamic> json) {
    final userRaw = json['user'];
    final userMap = userRaw is Map ? Map<String, dynamic>.from(userRaw) : null;

    final uid = _parseInt(json['user_id'] ?? userMap?['id'] ?? json['id']) ?? 0;
    final name = json['name']?.toString() ??
        userMap?['name']?.toString() ??
        'Participant';
    final role = (json['role'] ?? userMap?['role'] ?? 'participant')
        .toString()
        .toLowerCase();

    return CallParticipantModel(
      userId: uid,
      name: name,
      avatarUrl: json['avatar_url']?.toString() ??
          userMap?['avatar_url']?.toString() ??
          json['avatar']?.toString(),
      avatarColor:
          json['avatar_color']?.toString() ?? userMap?['avatar_color']?.toString(),
      role: role,
      isHost: json['is_host'] == true || role == 'host',
      isCoHost: json['is_co_host'] == true || role == 'co_host' || role == 'co-host',
      isMuted: json['is_muted'] == true,
      isCameraOff: json['is_camera_off'] == true,
      isScreenSharing: json['is_screen_sharing'] == true,
      isHandRaised: json['is_hand_raised'] == true || json['hand_raised'] == true,
      livekitIdentity:
          json['identity']?.toString() ?? json['livekit_identity']?.toString(),
      joinedAt: json['joined_at'] != null
          ? DateTime.tryParse(json['joined_at'].toString())
          : null,
    );
  }

  CallParticipantModel copyWith({
    String? name,
    String? avatarUrl,
    String? avatarColor,
    String? role,
    bool? isHost,
    bool? isCoHost,
    bool? isMuted,
    bool? isCameraOff,
    bool? isScreenSharing,
    bool? isHandRaised,
    bool? isSpeaking,
    bool? isLocal,
    String? livekitIdentity,
  }) {
    return CallParticipantModel(
      userId: userId,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarColor: avatarColor ?? this.avatarColor,
      role: role ?? this.role,
      isHost: isHost ?? this.isHost,
      isCoHost: isCoHost ?? this.isCoHost,
      isMuted: isMuted ?? this.isMuted,
      isCameraOff: isCameraOff ?? this.isCameraOff,
      isScreenSharing: isScreenSharing ?? this.isScreenSharing,
      isHandRaised: isHandRaised ?? this.isHandRaised,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      isLocal: isLocal ?? this.isLocal,
      livekitIdentity: livekitIdentity ?? this.livekitIdentity,
      joinedAt: joinedAt,
    );
  }
}

int? _parseInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v != null) return int.tryParse(v.toString());
  return null;
}
