import 'package:flutter/material.dart';
import 'package:projectchat/core/config/api_endpoints.dart';

import '../../../core/storage/session_manager.dart';

/// Message Sender User Model
class MessageUser {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? avatarUrl;
  final String colorHex;

  const MessageUser({
    required this.id,
    required this.name,
    this.email = '',
    this.role = 'member',
    this.avatarUrl,
    this.colorHex = '#209D77',
  });

  factory MessageUser.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const MessageUser(id: 0, name: 'Team Member');
    }
    return MessageUser(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Team Member',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'member',
      avatarUrl: json['avatar_url']?.toString(),
      colorHex: json['avatar_color']?.toString() ??
          json['color']?.toString() ??
          '#209D77',
    );
  }

  Color get color {
    try {
      final clean = colorHex.replaceAll('#', '').trim();
      if (clean.length == 6) {
        return Color(int.parse('FF$clean', radix: 16));
      } else if (clean.length == 8) {
        return Color(int.parse(clean, radix: 16));
      }
    } catch (_) {}
    return const Color(0xFF209D77);
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty
        ? name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase()
        : 'U';
  }
}

/// Message Attachment Model for files, docs, and media with automatic URL resolution
class MessageAttachment {
  final int? id;
  final String name;
  final String? fileName;
  final int? fileSize;
  final String formattedSize;
  final String mimeType;
  final String? url;

  const MessageAttachment({
    this.id,
    required this.name,
    this.fileName,
    this.fileSize,
    this.formattedSize = '',
    this.mimeType = '',
    this.url,
  });

  /// Automatically resolves relative or partial paths to absolute backend URLs.
  static String resolveUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return '';
    final trimmed = rawUrl.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final domain = ApiConfig.domain.endsWith('/')
        ? ApiConfig.domain.substring(0, ApiConfig.domain.length - 1)
        : ApiConfig.domain;
    if (trimmed.startsWith('/')) {
      return '$domain$trimmed';
    }
    return '$domain/$trimmed';
  }

  factory MessageAttachment.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const MessageAttachment(name: 'attachment');

    final rawSize = json['file_size'] is int
        ? json['file_size']
        : int.tryParse(
            json['file_size']?.toString() ?? json['size']?.toString() ?? '');

    String formatSize(int? bytes) {
      if (bytes == null || bytes <= 0)
        return json['formatted_size']?.toString() ?? '';
      if (bytes < 1024) return '$bytes B';
      if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }

    // Check all potential keys for the file URL
    final rawUrl = json['url']?.toString() ??
        json['file_url']?.toString() ??
        json['full_url']?.toString() ??
        json['attachment_url']?.toString() ??
        json['path']?.toString() ??
        json['file_path']?.toString() ??
        json['media_url']?.toString() ??
        json['download_url']?.toString() ??
        json['link']?.toString() ??
        json['src']?.toString();

    final resolvedUrl = resolveUrl(rawUrl);

    // Derive file name
    String resolvedName =
        json['name']?.toString() ?? json['file_name']?.toString() ?? '';
    if (resolvedName.isEmpty && resolvedUrl.isNotEmpty) {
      resolvedName = resolvedUrl.split('?').first.split('/').last;
    }
    if (resolvedName.isEmpty) resolvedName = 'File';

    // Derive MIME type
    String resolvedMime =
        json['mime_type']?.toString() ?? json['type']?.toString() ?? '';
    if (resolvedMime.isEmpty && resolvedName.contains('.')) {
      final ext = resolvedName.split('.').last.toLowerCase();
      if (ext == 'png') {
        resolvedMime = 'image/png';
      } else if (ext == 'jpg' || ext == 'jpeg') {
        resolvedMime = 'image/jpeg';
      } else if (ext == 'gif') {
        resolvedMime = 'image/gif';
      } else if (ext == 'webp') {
        resolvedMime = 'image/webp';
      } else if (ext == 'pdf') {
        resolvedMime = 'application/pdf';
      } else if (ext == 'mp4' ||
          ext == 'mov' ||
          ext == 'avi' ||
          ext == 'mkv' ||
          ext == '3gp') {
        resolvedMime = 'video/$ext';
      } else if (ext == 'm4a' ||
          ext == 'mp3' ||
          ext == 'wav' ||
          ext == 'ogg' ||
          ext == 'opus') {
        resolvedMime = 'audio/$ext';
      } else if (ext == 'webm') {
        resolvedMime = 'audio/webm';
      }
    }

    final rawId = json['id'] ?? json['file_id'];
    final parsedId = rawId is int
        ? rawId
        : int.tryParse(rawId?.toString() ?? '');

    return MessageAttachment(
      id: parsedId,
      name: resolvedName,
      fileName: json['file_name']?.toString() ?? resolvedName,
      fileSize: rawSize,
      formattedSize: json['formatted_size']?.toString() ?? formatSize(rawSize),
      mimeType: resolvedMime,
      url: resolvedUrl.isNotEmpty ? resolvedUrl : null,
    );
  }

  /// Creates a MessageAttachment directly from a string URL
  factory MessageAttachment.fromUrl(String rawUrl,
      {String? type, String? name}) {
    final resolvedUrl = resolveUrl(rawUrl);
    final derivedName = name ??
        (resolvedUrl.isNotEmpty
            ? resolvedUrl.split('?').first.split('/').last
            : 'File');

    String mime = '';
    final lowerName = derivedName.toLowerCase();
    if (lowerName.endsWith('.png')) {
      mime = 'image/png';
    } else if (lowerName.endsWith('.jpg') || lowerName.endsWith('.jpeg')) {
      mime = 'image/jpeg';
    } else if (lowerName.endsWith('.gif')) {
      mime = 'image/gif';
    } else if (lowerName.endsWith('.webp')) {
      mime = 'image/webp';
    } else if (lowerName.endsWith('.pdf')) {
      mime = 'application/pdf';
    } else if (lowerName.endsWith('.mp4') ||
        lowerName.endsWith('.mov') ||
        lowerName.endsWith('.avi') ||
        lowerName.endsWith('.mkv') ||
        lowerName.endsWith('.webm') ||
        lowerName.endsWith('.3gp')) {
      mime = 'video/mp4';
    } else if (lowerName.endsWith('.m4a') || lowerName.endsWith('.mp3')) {
      mime = 'audio/m4a';
    } else if (lowerName.endsWith('.webm')) {
      mime = 'audio/webm';
    } else if (lowerName.endsWith('.ogg') || lowerName.endsWith('.opus')) {
      mime = 'audio/ogg';
    }

    return MessageAttachment(
      name: derivedName,
      fileName: derivedName,
      mimeType: mime,
      url: resolvedUrl.isNotEmpty ? resolvedUrl : null,
    );
  }

  bool get isVideo {
    final lower = (fileName ?? name).toLowerCase();
    final u = (url ?? '').toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.avi') ||
        lower.endsWith('.mkv') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.3gp') ||
        u.contains('.mp4') ||
        u.contains('.mov') ||
        u.contains('.avi') ||
        u.contains('.mkv') ||
        u.contains('.3gp') ||
        mimeType.startsWith('video/');
  }

  bool get isImage {
    if (isVideo) return false;
    final lower = (fileName ?? name).toLowerCase();
    final u = (url ?? '').toLowerCase();
    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.bmp') ||
        lower.endsWith('.svg') ||
        u.contains('.png') ||
        u.contains('.jpg') ||
        u.contains('.jpeg') ||
        u.contains('.gif') ||
        u.contains('.webp') ||
        mimeType.startsWith('image/');
  }

  bool get isVoice {
    if (isVideo) return false;
    final lower = (fileName ?? name).toLowerCase();
    final u = (url ?? '').toLowerCase();
    return lower.endsWith('.m4a') ||
        lower.endsWith('.mp3') ||
        lower.endsWith('.ogg') ||
        lower.endsWith('.wav') ||
        lower.endsWith('.aac') ||
        lower.endsWith('.opus') ||
        (lower.endsWith('.webm') && mimeType.startsWith('audio/')) ||
        u.contains('.m4a') ||
        u.contains('.mp3') ||
        u.contains('.ogg') ||
        u.contains('.wav') ||
        mimeType.startsWith('audio/');
  }

  bool get isPdf =>
      (fileName ?? name).toLowerCase().endsWith('.pdf') ||
      (url ?? '').toLowerCase().contains('.pdf') ||
      mimeType.contains('pdf');

  bool get isZip =>
      (fileName ?? name).toLowerCase().endsWith('.zip') ||
      (fileName ?? name).toLowerCase().endsWith('.rar');
}

/// Message Poll Option
class MessagePollOption {
  final dynamic id;
  final String title;
  final int votesCount;
  final bool votedByMe;

  const MessagePollOption({
    required this.id,
    required this.title,
    this.votesCount = 0,
    this.votedByMe = false,
  });

  factory MessagePollOption.fromJson(Map<String, dynamic> json) {
    return MessagePollOption(
      id: json['id'],
      title: json['title']?.toString() ?? json['option']?.toString() ?? '',
      votesCount: json['votes_count'] is int
          ? json['votes_count']
          : int.tryParse(json['votes_count']?.toString() ?? '0') ?? 0,
      votedByMe: json['voted_by_me'] == true || json['is_voted'] == true,
    );
  }
}

/// Message Poll Model
class MessagePoll {
  final dynamic id;
  final String question;
  final List<MessagePollOption> options;
  final int totalVotes;
  final bool isClosed;

  const MessagePoll({
    this.id,
    required this.question,
    this.options = const [],
    this.totalVotes = 0,
    this.isClosed = false,
  });

  factory MessagePoll.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const MessagePoll(question: '');
    final rawOptions = json['options'];
    List<MessagePollOption> optionsList = [];
    if (rawOptions is List) {
      optionsList = rawOptions
          .whereType<Map<String, dynamic>>()
          .map((o) => MessagePollOption.fromJson(o))
          .toList();
    }

    final total = json['total_votes'] is int
        ? json['total_votes']
        : int.tryParse(json['total_votes']?.toString() ?? '0') ??
            optionsList.fold<int>(0, (sum, o) => sum + o.votesCount);

    return MessagePoll(
      id: json['id'],
      question: json['question']?.toString() ?? 'Poll',
      options: optionsList,
      totalVotes: total,
      isClosed: json['is_closed'] == true,
    );
  }
}

/// Reaction Badge Model
class MessageReaction {
  final String emoji;
  final int count;
  final bool reactedByMe;

  const MessageReaction({
    required this.emoji,
    this.count = 1,
    this.reactedByMe = false,
  });

  factory MessageReaction.fromJson(Map<String, dynamic> json) {
    return MessageReaction(
      emoji: json['emoji']?.toString() ?? json['reaction']?.toString() ?? '👍',
      count: json['count'] is int
          ? json['count']
          : int.tryParse(json['count']?.toString() ?? '1') ?? 1,
      reactedByMe: json['reacted_by_me'] == true || json['is_reacted'] == true,
    );
  }

  MessageReaction copyWith({
    String? emoji,
    int? count,
    bool? reactedByMe,
  }) {
    return MessageReaction(
      emoji: emoji ?? this.emoji,
      count: count ?? this.count,
      reactedByMe: reactedByMe ?? this.reactedByMe,
    );
  }
}

/// Reply-To Reference Model
class MessageReplyTo {
  final int id;
  final String userName;
  final String body;

  const MessageReplyTo({
    required this.id,
    required this.userName,
    required this.body,
  });

  factory MessageReplyTo.fromJson(Map<String, dynamic>? json) {
    if (json == null)
      return const MessageReplyTo(id: 0, userName: '', body: '');
    return MessageReplyTo(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      userName: json['user_name']?.toString() ??
          json['user']?['name']?.toString() ??
          'Team Member',
      body: json['body']?.toString() ?? json['text']?.toString() ?? '',
    );
  }
}

/// Core Project Message Model
class ProjectMessage {
  final int id;
  final int projectId;
  final int userId;
  final String type; // text, file, poll, voice, image
  final String body;
  final bool isPinned;
  final bool isEdited;
  final String createdAt;
  final String? editedAt;
  final String? updatedAt;
  final String? deletedAt;
  final int? replyToId;
  final MessageUser user;
  final MessageAttachment? attachment;
  final List<MessageAttachment> images;
  final MessagePoll? poll;
  final MessageReplyTo? replyTo;
  final List<MessageReaction> reactions;
  final int? taskId;
  final bool isConvertedToTask;

  /// Raw metadata map (used by poll messages from the new API shape).
  /// Contains `question` and `options` for poll messages.
  final Map<String, dynamic>? metadata;

  const ProjectMessage({
    required this.id,
    required this.projectId,
    required this.userId,
    this.type = 'text',
    required this.body,
    this.isPinned = false,
    this.isEdited = false,
    required this.createdAt,
    this.editedAt,
    this.updatedAt,
    this.deletedAt,
    this.replyToId,
    required this.user,
    this.attachment,
    this.images = const [],
    this.poll,
    this.replyTo,
    this.reactions = const [],
    this.taskId,
    this.isConvertedToTask = false,
    this.metadata,
  });

  bool get isDeleted => deletedAt != null && deletedAt!.isNotEmpty;
  bool get showEdited => isEdited || (editedAt != null && editedAt!.isNotEmpty);

  bool get hasMultipleImages => images.length > 1;

  List<MessageAttachment> get allImages {
    if (images.isNotEmpty) return images;
    if (attachment != null && attachment!.isImage) return [attachment!];
    return const [];
  }

  bool get isImage {
    if (type == 'image') return true;
    if (images.isNotEmpty) return true;
    if (attachment != null && attachment!.isImage) return true;
    if (metadata != null) {
      if (metadata!['images'] is List &&
          (metadata!['images'] as List).isNotEmpty) {
        return true;
      }
      final mime = metadata!['mime_type']?.toString().toLowerCase() ?? '';
      final ext = metadata!['file_ext']?.toString().toLowerCase() ?? '';
      final cat = metadata!['category']?.toString().toLowerCase() ?? '';
      if (mime.startsWith('image/') ||
          cat == 'image' ||
          ext == 'png' ||
          ext == 'jpg' ||
          ext == 'jpeg' ||
          ext == 'webp' ||
          ext == 'gif') {
        return true;
      }
    }
    return false;
  }

  bool get isVideo {
    if (type == 'video') return true;
    if (attachment != null && attachment!.isVideo) return true;
    final b = body.toLowerCase().trim();
    if (b.endsWith('.mp4') ||
        b.endsWith('.mov') ||
        b.endsWith('.avi') ||
        b.endsWith('.mkv') ||
        b.endsWith('.webm') ||
        b.endsWith('.3gp')) {
      return true;
    }
    if (metadata != null) {
      final mime = metadata!['mime_type']?.toString().toLowerCase() ?? '';
      final ext = metadata!['file_ext']?.toString().toLowerCase() ?? '';
      final name = metadata!['file_name']?.toString().toLowerCase() ?? '';
      final cat = metadata!['category']?.toString().toLowerCase() ?? '';
      if (mime.startsWith('video/') ||
          cat == 'video' ||
          ext == 'mp4' ||
          ext == 'mov' ||
          ext == 'webm' ||
          ext == 'avi' ||
          ext == 'mkv' ||
          name.endsWith('.mp4') ||
          name.endsWith('.mov') ||
          name.endsWith('.webm')) {
        return true;
      }
    }
    return false;
  }

  ProjectMessage copyWith({
    int? id,
    int? projectId,
    int? userId,
    String? type,
    String? body,
    bool? isPinned,
    bool? isEdited,
    String? createdAt,
    String? editedAt,
    String? updatedAt,
    String? deletedAt,
    int? replyToId,
    MessageUser? user,
    MessageAttachment? attachment,
    List<MessageAttachment>? images,
    MessagePoll? poll,
    MessageReplyTo? replyTo,
    List<MessageReaction>? reactions,
    int? taskId,
    bool? isConvertedToTask,
    Map<String, dynamic>? metadata,
  }) {
    return ProjectMessage(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      body: body ?? this.body,
      isPinned: isPinned ?? this.isPinned,
      isEdited: isEdited ?? this.isEdited,
      createdAt: createdAt ?? this.createdAt,
      editedAt: editedAt ?? this.editedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      replyToId: replyToId ?? this.replyToId,
      user: user ?? this.user,
      attachment: attachment ?? this.attachment,
      images: images ?? this.images,
      poll: poll ?? this.poll,
      replyTo: replyTo ?? this.replyTo,
      reactions: reactions ?? this.reactions,
      taskId: taskId ?? this.taskId,
      isConvertedToTask: isConvertedToTask ?? this.isConvertedToTask,
      metadata: metadata ?? this.metadata,
    );
  }

  factory ProjectMessage.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'] is Map<String, dynamic> ? json['user'] : null;
    final rawPoll = json['poll'] is Map<String, dynamic> ? json['poll'] : null;
    final rawReply =
        json['reply_to'] is Map<String, dynamic> ? json['reply_to'] : null;
    final rawMetadata = json['metadata'] is Map<String, dynamic>
        ? json['metadata'] as Map<String, dynamic>
        : null;

    // Resolve attachment from:
    // 1. json['attachment'] (Map or String)
    // 2. json['file'] (Map or String)
    // 3. json['media'] (Map or String)
    // 4. json['file_url'] / json['attachment_url'] / json['path'] / json['file_path']
    // 5. json['metadata']
    MessageAttachment? resolvedAttachment;
    if (json['attachment'] is Map<String, dynamic>) {
      resolvedAttachment = MessageAttachment.fromJson(
          json['attachment'] as Map<String, dynamic>);
    } else if (json['attachment'] is String &&
        (json['attachment'] as String).trim().isNotEmpty) {
      resolvedAttachment = MessageAttachment.fromUrl(
          json['attachment'] as String,
          type: json['type']?.toString());
    } else if (json['file'] is Map<String, dynamic>) {
      resolvedAttachment =
          MessageAttachment.fromJson(json['file'] as Map<String, dynamic>);
    } else if (json['file'] is String &&
        (json['file'] as String).trim().isNotEmpty) {
      resolvedAttachment = MessageAttachment.fromUrl(json['file'] as String,
          type: json['type']?.toString());
    } else if (json['media'] is Map<String, dynamic>) {
      resolvedAttachment =
          MessageAttachment.fromJson(json['media'] as Map<String, dynamic>);
    } else if (json['media'] is String &&
        (json['media'] as String).trim().isNotEmpty) {
      resolvedAttachment = MessageAttachment.fromUrl(json['media'] as String,
          type: json['type']?.toString());
    } else if (json['file_url'] != null ||
        json['attachment_url'] != null ||
        json['file_path'] != null) {
      resolvedAttachment = MessageAttachment.fromJson(json);
    } else if (rawMetadata != null) {
      if (rawMetadata['attachment'] is Map<String, dynamic>) {
        resolvedAttachment = MessageAttachment.fromJson(
            rawMetadata['attachment'] as Map<String, dynamic>);
      } else if (rawMetadata['attachment'] is String &&
          (rawMetadata['attachment'] as String).trim().isNotEmpty) {
        resolvedAttachment = MessageAttachment.fromUrl(
            rawMetadata['attachment'] as String,
            type: json['type']?.toString());
      } else if (rawMetadata['file_url'] != null ||
          rawMetadata['url'] != null ||
          rawMetadata['path'] != null) {
        resolvedAttachment = MessageAttachment.fromJson(rawMetadata);
      }
    }

    // Resolve multiple images from root 'images' or 'metadata.images'
    List<MessageAttachment> imagesList = [];
    final rawImages = json['images'] ?? rawMetadata?['images'];
    if (rawImages is List) {
      for (final img in rawImages) {
        if (img is Map<String, dynamic>) {
          imagesList.add(MessageAttachment.fromJson(img));
        } else if (img is String && img.trim().isNotEmpty) {
          imagesList.add(MessageAttachment.fromUrl(img, type: 'image'));
        }
      }
    }

    if (resolvedAttachment == null && imagesList.isNotEmpty) {
      resolvedAttachment = imagesList.first;
    } else if (imagesList.isEmpty &&
        resolvedAttachment != null &&
        resolvedAttachment.isImage) {
      imagesList = [resolvedAttachment];
    }

    final rawReactions = json['reactions'];
    List<MessageReaction> reactionsList = [];
    if (rawReactions is List) {
      final currentUserId = SessionManager.instance.currentUser?.id;
      final hasCount =
          rawReactions.any((r) => r is Map && r.containsKey('count'));
      if (hasCount) {
        reactionsList = rawReactions
            .whereType<Map<String, dynamic>>()
            .map((r) => MessageReaction.fromJson(r))
            .toList();
      } else {
        final Map<String, int> counts = {};
        final Map<String, bool> byMe = {};
        for (final r in rawReactions) {
          if (r is Map) {
            final emoji =
                r['emoji']?.toString() ?? r['reaction']?.toString() ?? '';
            if (emoji.isEmpty) continue;
            counts[emoji] = (counts[emoji] ?? 0) + 1;
            final uId = r['user_id'] ?? r['userId'];
            if (currentUserId != null &&
                uId != null &&
                uId.toString() == currentUserId.toString()) {
              byMe[emoji] = true;
            } else if (r['reacted_by_me'] == true || r['is_reacted'] == true) {
              byMe[emoji] = true;
            }
          } else if (r is String) {
            counts[r] = (counts[r] ?? 0) + 1;
          }
        }
        counts.forEach((emoji, count) {
          reactionsList.add(MessageReaction(
            emoji: emoji,
            count: count,
            reactedByMe: byMe[emoji] == true,
          ));
        });
      }
    } else if (rawReactions is Map) {
      rawReactions.forEach((key, val) {
        reactionsList.add(MessageReaction(
          emoji: key.toString(),
          count: val is int ? val : int.tryParse(val.toString()) ?? 1,
        ));
      });
    }

    // Resolve accurate message type
    String resolvedType = json['type']?.toString().toLowerCase() ?? '';
    if (imagesList.isNotEmpty) {
      resolvedType = 'image';
    } else if (resolvedType.isEmpty || resolvedType == 'text') {
      if (rawPoll != null ||
          (rawMetadata != null && rawMetadata.containsKey('question'))) {
        resolvedType = 'poll';
      } else if (resolvedAttachment != null &&
          resolvedAttachment.url != null &&
          resolvedAttachment.url!.isNotEmpty) {
        if (resolvedAttachment.isVideo) {
          resolvedType = 'video';
        } else if (resolvedAttachment.isImage) {
          resolvedType = 'image';
        } else if (resolvedAttachment.isVoice) {
          resolvedType = 'voice';
        } else {
          resolvedType = 'file';
        }
      } else {
        resolvedType = 'text';
      }
    } else if (resolvedType == 'file' && resolvedAttachment != null) {
      if (resolvedAttachment.isVideo) {
        resolvedType = 'video';
      } else if (resolvedAttachment.isImage) {
        resolvedType = 'image';
      } else if (resolvedAttachment.isVoice) {
        resolvedType = 'voice';
      }
    }

    // Synthesise MessagePoll from metadata when dedicated poll key is absent
    MessagePoll? resolvedPoll =
        rawPoll != null ? MessagePoll.fromJson(rawPoll) : null;
    if (resolvedPoll == null && resolvedType == 'poll' && rawMetadata != null) {
      resolvedPoll = _buildPollFromMetadata(rawMetadata);
    }

    final rawTaskId = json['task_id'] ??
        json['task']?['id'] ??
        (rawMetadata != null ? rawMetadata['task_id'] : null);
    final parsedTaskId = rawTaskId is int
        ? rawTaskId
        : int.tryParse(rawTaskId?.toString() ?? '');
    final bool isConverted = json['is_task'] == true ||
        json['is_converted_to_task'] == true ||
        json['converted_to_task'] == true ||
        parsedTaskId != null ||
        (rawMetadata != null &&
            (rawMetadata['is_task'] == true ||
                rawMetadata['converted_to_task'] == true ||
                rawMetadata['task_id'] != null));

    final rawEditedAt = json['edited_at']?.toString();
    final rawUpdatedAt = json['updated_at']?.toString();
    final rawDeletedAt = json['deleted_at']?.toString();
    final rawReplyToId = json['reply_to_id'] is int
        ? json['reply_to_id'] as int
        : int.tryParse(json['reply_to_id']?.toString() ?? '');
    final bool resolvedIsEdited = json['is_edited'] == true ||
        (rawEditedAt != null && rawEditedAt.isNotEmpty);

    final msgId = json['id'] is int
        ? json['id'] as int
        : int.tryParse(json['id']?.toString() ?? '0') ?? 0;

    if (resolvedAttachment != null && resolvedAttachment.url != null) {
      debugPrint(
          '[MessageModel] Message $msgId parsed with type "$resolvedType" and URL: ${resolvedAttachment.url} (images: ${imagesList.length})');
    }

    return ProjectMessage(
      id: msgId,
      projectId: json['project_id'] is int
          ? json['project_id']
          : int.tryParse(json['project_id']?.toString() ?? '0') ?? 0,
      userId: json['user_id'] is int
          ? json['user_id']
          : int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
      type: resolvedType,
      body: json['body']?.toString() ?? json['text']?.toString() ?? '',
      isPinned: json['is_pinned'] == true || json['pinned'] == true,
      isEdited: resolvedIsEdited,
      createdAt:
          json['created_at']?.toString() ?? DateTime.now().toIso8601String(),
      editedAt: rawEditedAt,
      updatedAt: rawUpdatedAt,
      deletedAt: rawDeletedAt,
      replyToId: rawReplyToId,
      user: MessageUser.fromJson(rawUser),
      attachment: resolvedAttachment,
      images: imagesList,
      poll: resolvedPoll,
      replyTo: rawReply != null ? MessageReplyTo.fromJson(rawReply) : null,
      reactions: reactionsList,
      taskId: parsedTaskId,
      isConvertedToTask: isConverted,
      metadata: rawMetadata,
    );
  }

  /// Builds a [MessagePoll] from the new API `metadata` shape:
  /// `{ "question": "...", "options": [{"text": "...", "votes": []}] }`
  static MessagePoll _buildPollFromMetadata(Map<String, dynamic> metadata) {
    final question = metadata['question']?.toString() ?? '';
    final rawOptions = metadata['options'];
    final List<MessagePollOption> options = [];
    if (rawOptions is List) {
      for (int i = 0; i < rawOptions.length; i++) {
        final o = rawOptions[i];
        if (o is Map<String, dynamic>) {
          final votes = o['votes'];
          final voteCount = votes is List
              ? votes.length
              : (votes is int
                  ? votes
                  : int.tryParse(votes?.toString() ?? '0') ?? 0);
          options.add(MessagePollOption(
            id: i,
            title: o['text']?.toString() ?? o['option']?.toString() ?? '',
            votesCount: voteCount,
          ));
        }
      }
    }
    return MessagePoll(
      question: question,
      options: options,
      totalVotes: options.fold<int>(0, (sum, o) => sum + o.votesCount),
    );
  }

  /// Whether this message was sent by the authenticated current user
  bool isMe(int? currentUserId) {
    if (currentUserId == null || currentUserId <= 0) return false;
    return userId == currentUserId || user.id == currentUserId;
  }

  /// Formatted timestamp (e.g. 10:45 AM)
  String get formattedTime {
    try {
      final dt = DateTime.parse(createdAt).toLocal();
      final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
      final minute = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $period';
    } catch (_) {
      return '';
    }
  }

  /// Alias for formattedTime
  String get timeFormatted => formattedTime;

  /// Alias for user
  MessageUser get sender => user;

  /// Date group key for WhatsApp-style chat day headers
  String get dateGroupKey {
    try {
      final dt = DateTime.parse(createdAt).toLocal();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final msgDate = DateTime(dt.year, dt.month, dt.day);

      if (msgDate == today) return 'Today';
      if (msgDate == yesterday) return 'Yesterday';

      final months = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December'
      ];
      if (dt.year == now.year) {
        return '${months[dt.month - 1]} ${dt.day}';
      }
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return 'Recent';
    }
  }
}

/// Paginated API Response for Project Messages
class ProjectMessagesResponse {
  final bool success;
  final String message;
  final List<ProjectMessage> data;
  final int currentPage;
  final int lastPage;
  final int total;

  const ProjectMessagesResponse({
    this.success = false,
    this.message = '',
    this.data = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
  });

  factory ProjectMessagesResponse.fromJson(Map<String, dynamic> json) {
    dynamic rawData = json['data'];
    int current = 1;
    int last = 1;
    int totalCount = 0;

    // Handle Laravel paginator structure where data is inside data.data or meta
    if (rawData is Map<String, dynamic>) {
      current = rawData['current_page'] is int ? rawData['current_page'] : 1;
      last = rawData['last_page'] is int ? rawData['last_page'] : 1;
      totalCount = rawData['total'] is int ? rawData['total'] : 0;
      rawData = rawData['data'];
    } else if (json['meta'] is Map<String, dynamic>) {
      final meta = json['meta'];
      current = meta['current_page'] is int ? meta['current_page'] : 1;
      last = meta['last_page'] is int ? meta['last_page'] : 1;
      totalCount = meta['total'] is int ? meta['total'] : 0;
    }

    List<ProjectMessage> messages = [];
    if (rawData is List) {
      messages = rawData
          .whereType<Map<String, dynamic>>()
          .map((m) => ProjectMessage.fromJson(m))
          .toList();
    }

    return ProjectMessagesResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: messages,
      currentPage: current,
      lastPage: last,
      total: totalCount > 0 ? totalCount : messages.length,
    );
  }
}
