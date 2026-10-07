import 'dm_conversation_model.dart';

/// Direct Message (DM) Chat History Response Model
/// Consumes GET {{baseUrl}}/dm/{{userId}}?limit=40
class DmHistoryResponse {
  final DmUser partner;
  final String channelName;
  final List<DmMessageModel> messages;

  const DmHistoryResponse({
    required this.partner,
    required this.channelName,
    required this.messages,
  });

  factory DmHistoryResponse.fromJson(Map<String, dynamic> json) {
    final rawPartner = json['partner'] as Map<String, dynamic>? ?? {};
    final rawMessages = json['messages'] as List<dynamic>? ?? [];

    return DmHistoryResponse(
      partner: DmUser.fromJson(rawPartner),
      channelName: json['channel_name']?.toString() ?? '',
      messages: rawMessages
          .whereType<Map<String, dynamic>>()
          .map((m) => DmMessageModel.fromJson(m))
          .toList(),
    );
  }
}

/// Single Direct Message Model
class DmMessageModel {
  final int id;
  final int senderId;
  final int receiverId;
  final String body;
  final String type;
  final Map<String, dynamic>? metadata;
  final String? editedAt;
  final String? readAt;
  final String createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final String? fileUrl;
  final String? filePath;
  final DmMessageUser? sender;
  final DmMessageUser? receiver;

  const DmMessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.body,
    required this.type,
    this.metadata,
    this.editedAt,
    this.readAt,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.fileUrl,
    this.filePath,
    this.sender,
    this.receiver,
  });

  factory DmMessageModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? meta;
    if (json['metadata'] != null) {
      if (json['metadata'] is Map<String, dynamic>) {
        meta = json['metadata'] as Map<String, dynamic>;
      } else if (json['metadata'] is Map) {
        meta = Map<String, dynamic>.from(json['metadata'] as Map);
      }
    }

    return DmMessageModel(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      senderId: json['sender_id'] is num
          ? (json['sender_id'] as num).toInt()
          : int.tryParse(json['sender_id']?.toString() ?? '0') ?? 0,
      receiverId: json['receiver_id'] is num
          ? (json['receiver_id'] as num).toInt()
          : int.tryParse(json['receiver_id']?.toString() ?? '0') ?? 0,
      body: json['body']?.toString() ?? '',
      type: json['type']?.toString().toLowerCase().trim() ?? 'text',
      metadata: meta,
      editedAt: json['edited_at']?.toString(),
      readAt: json['read_at']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString(),
      deletedAt: json['deleted_at']?.toString(),
      fileUrl: json['file_url']?.toString(),
      filePath: json['file_path']?.toString(),
      sender: json['sender'] != null && json['sender'] is Map<String, dynamic>
          ? DmMessageUser.fromJson(json['sender'] as Map<String, dynamic>)
          : null,
      receiver:
          json['receiver'] != null && json['receiver'] is Map<String, dynamic>
              ? DmMessageUser.fromJson(json['receiver'] as Map<String, dynamic>)
              : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sender_id': senderId,
        'receiver_id': receiverId,
        'body': body,
        'type': type,
        'metadata': metadata,
        'edited_at': editedAt,
        'read_at': readAt,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted_at': deletedAt,
        'file_url': fileUrl,
        'file_path': filePath,
        if (sender != null) 'sender': sender!.toJson(),
        if (receiver != null) 'receiver': receiver!.toJson(),
      };

  /// Whether message was deleted
  bool get isDeleted => deletedAt != null && deletedAt!.isNotEmpty;

  /// Whether message was edited
  bool get isEdited => editedAt != null && editedAt!.isNotEmpty;

  /// Whether message has been read by recipient
  bool get isRead => readAt != null && readAt!.isNotEmpty;

  /// Resolves the most reliable full media URL
  String? get resolvedMediaUrl {
    if (fileUrl != null && fileUrl!.isNotEmpty && fileUrl!.startsWith('http')) {
      return fileUrl;
    }
    if (metadata != null) {
      final fullUrl = metadata!['full_url']?.toString();
      if (fullUrl != null && fullUrl.isNotEmpty && fullUrl.startsWith('http')) {
        return fullUrl;
      }
      final metaUrl = metadata!['file_url']?.toString();
      if (metaUrl != null && metaUrl.isNotEmpty && metaUrl.startsWith('http')) {
        return metaUrl;
      }
      final metaPath = metadata!['file_path']?.toString();
      if (metaPath != null &&
          metaPath.isNotEmpty &&
          metaPath.startsWith('http')) {
        return metaPath;
      }
    }
    if (filePath != null &&
        filePath!.isNotEmpty &&
        filePath!.startsWith('http')) {
      return filePath;
    }
    return fileUrl ?? filePath;
  }

  /// Resolves attachment file name
  String get fileName {
    if (metadata != null && metadata!['file_name'] != null) {
      return metadata!['file_name'].toString();
    }
    if (body.isNotEmpty && !body.startsWith('http') && body.contains('.')) {
      return body;
    }
    final url = resolvedMediaUrl;
    if (url != null && url.isNotEmpty) {
      final uri = Uri.tryParse(url);
      if (uri != null && uri.pathSegments.isNotEmpty) {
        return uri.pathSegments.last;
      }
    }
    return type == 'image' ? 'Image Attachment' : 'Document File';
  }

  /// Resolves human-readable file size
  String? get formattedFileSize {
    if (metadata != null && metadata!['file_size'] != null) {
      final bytes = int.tryParse(metadata!['file_size'].toString());
      if (bytes != null && bytes > 0) {
        if (bytes < 1024) return '$bytes B';
        if (bytes < 1024 * 1024)
          return '${(bytes / 1024).toStringAsFixed(1)} KB';
        return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
      }
    }
    return null;
  }

  /// Resolves audio duration for voice messages
  String get voiceDuration {
    if (metadata != null && metadata!['duration'] != null) {
      return metadata!['duration'].toString();
    }
    return '0:00';
  }

  /// Parses Poll Question and Options from metadata
  DmPollData? get pollData {
    if (type != 'poll' || metadata == null) return null;
    return DmPollData.fromMetadata(metadata!);
  }

  /// Formatted creation time
  DateTime? get createdDateTime {
    if (createdAt.isEmpty) return null;
    return DateTime.tryParse(createdAt)?.toLocal();
  }

  String get timeFormatted {
    final dt = createdDateTime;
    if (dt == null) return '';
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}

/// Sender or Receiver payload inside a message
class DmMessageUser {
  final int id;
  final String name;
  final String username;
  final String initials;
  final String avatarColor;
  final String? avatarUrl;

  const DmMessageUser({
    required this.id,
    required this.name,
    required this.username,
    required this.initials,
    required this.avatarColor,
    this.avatarUrl,
  });

  factory DmMessageUser.fromJson(Map<String, dynamic> json) {
    return DmMessageUser(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'User',
      username: json['username']?.toString() ?? '',
      initials: json['initials']?.toString() ?? 'U',
      avatarColor: json['avatar_color']?.toString() ?? '#6D5BD0',
      avatarUrl: json['avatar_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'initials': initials,
        'avatar_color': avatarColor,
        'avatar_url': avatarUrl,
      };
}

/// Poll data model parsed from metadata
class DmPollData {
  final String question;
  final List<DmPollOption> options;

  const DmPollData({
    required this.question,
    required this.options,
  });

  factory DmPollData.fromMetadata(Map<String, dynamic> metadata) {
    final q = metadata['question']?.toString() ?? 'Poll';
    final rawOptions = metadata['options'] as List<dynamic>? ?? [];

    final opts = <DmPollOption>[];
    for (int i = 0; i < rawOptions.length; i++) {
      final o = rawOptions[i];
      if (o is Map) {
        opts.add(DmPollOption.fromJson(Map<String, dynamic>.from(o), i));
      } else if (o is String) {
        opts.add(DmPollOption(index: i, text: o, votes: const []));
      }
    }

    return DmPollData(question: q, options: opts);
  }

  int get totalVotes =>
      options.fold<int>(0, (sum, opt) => sum + opt.votes.length);
}

/// Single Poll Option inside a poll
class DmPollOption {
  final int index;
  final String text;
  final List<int> votes;

  const DmPollOption({
    required this.index,
    required this.text,
    required this.votes,
  });

  factory DmPollOption.fromJson(Map<String, dynamic> json, int index) {
    final rawVotes = json['votes'] as List<dynamic>? ?? [];
    final vList = rawVotes
        .map((v) => int.tryParse(v.toString()) ?? 0)
        .where((v) => v > 0)
        .toList();

    return DmPollOption(
      index: index,
      text: json['text']?.toString() ?? '',
      votes: vList,
    );
  }

  bool hasVoted(int userId) => votes.contains(userId);
}
