/// Direct Message (DM) Conversation Data Models
/// Consumes GET {{baseUrl}}/dm/conversations
class DmConversationModel {
  final DmUser user;
  final DmLastMessage? lastMessage;
  final int unreadCount;

  const DmConversationModel({
    required this.user,
    this.lastMessage,
    this.unreadCount = 0,
  });

  factory DmConversationModel.fromJson(Map<String, dynamic> json) {
    return DmConversationModel(
      user: DmUser.fromJson(json['user'] as Map<String, dynamic>? ?? {}),
      lastMessage: json['last_message'] != null &&
              json['last_message'] is Map<String, dynamic>
          ? DmLastMessage.fromJson(json['last_message'] as Map<String, dynamic>)
          : null,
      unreadCount: json['unread_count'] is num
          ? (json['unread_count'] as num).toInt()
          : int.tryParse(json['unread_count']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'user': user.toJson(),
        if (lastMessage != null) 'last_message': lastMessage!.toJson(),
        'unread_count': unreadCount,
      };

  DmConversationModel copyWith({
    DmUser? user,
    DmLastMessage? lastMessage,
    int? unreadCount,
  }) {
    return DmConversationModel(
      user: user ?? this.user,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

/// User details associated with a direct conversation
class DmUser {
  final int id;
  final String name;
  final String username;
  final String initials;
  final String avatarColor;
  final String? avatarUrl;
  final String status;
  final String role;
  final String? title;

  const DmUser({
    required this.id,
    required this.name,
    required this.username,
    required this.initials,
    required this.avatarColor,
    this.avatarUrl,
    required this.status,
    required this.role,
    this.title,
  });

  factory DmUser.fromJson(Map<String, dynamic> json) {
    final rawName = json['name']?.toString().trim() ?? 'User';
    final rawInitials = json['initials']?.toString().trim();
    String fallbackInitials = 'U';
    if (rawInitials != null && rawInitials.isNotEmpty) {
      fallbackInitials = rawInitials;
    } else if (rawName.isNotEmpty) {
      final parts = rawName.split(' ').where((p) => p.isNotEmpty).toList();
      if (parts.length >= 2) {
        fallbackInitials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else {
        fallbackInitials =
            rawName.substring(0, rawName.length >= 2 ? 2 : 1).toUpperCase();
      }
    }

    return DmUser(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: rawName,
      username: json['username']?.toString() ?? '',
      initials: fallbackInitials,
      avatarColor: json['avatar_color']?.toString() ?? '#6D5BD0',
      avatarUrl: json['avatar_url']?.toString(),
      status: json['status']?.toString() ?? 'offline',
      role: json['role']?.toString() ?? 'employee',
      title: json['title']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'initials': initials,
        'avatar_color': avatarColor,
        'avatar_url': avatarUrl,
        'status': status,
        'role': role,
        'title': title,
      };

  bool get isOnline {
    final s = status.toLowerCase().trim();
    return s == 'available' || s == 'online';
  }

  bool get isBusy {
    final s = status.toLowerCase().trim();
    return s == 'busy' || s == 'in_meeting' || s == 'dnd';
  }

  bool get isAway {
    final s = status.toLowerCase().trim();
    return s == 'away' || s == 'idle';
  }
}

/// Last message summary for conversation previews
class DmLastMessage {
  final int id;
  final String body;
  final String type;
  final String time;
  final String? createdAt;
  final bool isMine;

  const DmLastMessage({
    required this.id,
    required this.body,
    required this.type,
    required this.time,
    this.createdAt,
    this.isMine = false,
  });

  factory DmLastMessage.fromJson(Map<String, dynamic> json) {
    return DmLastMessage(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      body: json['body']?.toString() ?? '',
      type: json['type']?.toString().toLowerCase().trim() ?? 'text',
      time: json['time']?.toString() ?? '',
      createdAt: json['created_at']?.toString(),
      isMine: json['is_mine'] == true ||
          json['is_mine'] == 1 ||
          json['is_mine']?.toString() == 'true',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'body': body,
        'type': type,
        'time': time,
        'created_at': createdAt,
        'is_mine': isMine,
      };

  /// Returns professional formatted preview string based on message type
  String get formattedPreview {
    String base;
    switch (type) {
      case 'image':
        base = body.isNotEmpty && !body.startsWith('http')
            ? '📷 $body'
            : '📷 Photo';
        break;
      case 'file':
      case 'document':
        base = body.isNotEmpty && !body.startsWith('http')
            ? '📎 $body'
            : '📎 Document';
        break;
      case 'voice':
        base = '🎤 Voice message';
        break;
      case 'poll':
        base = '📊 Poll';
        break;
      case 'text':
      default:
        base = body.isNotEmpty ? body : 'Message';
        break;
    }

    if (isMine) {
      return 'You: $base';
    }
    return base;
  }
}
