import 'package:flutter/material.dart';
import 'issue_model.dart';

/// Represents a comment on an Issue
class IssueComment {
  final int id;
  final int? issueId;
  final int? userId;
  final String body;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final IssueUser? user;

  const IssueComment({
    required this.id,
    this.issueId,
    this.userId,
    required this.body,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory IssueComment.fromJson(Map<String, dynamic> json) {
    DateTime? created;
    if (json['created_at'] != null) {
      created = DateTime.tryParse(json['created_at'].toString());
    }

    DateTime? updated;
    if (json['updated_at'] != null) {
      updated = DateTime.tryParse(json['updated_at'].toString());
    }

    return IssueComment(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      issueId: json['commentable_id'] is int
          ? json['commentable_id']
          : int.tryParse(json['commentable_id']?.toString() ?? ''),
      userId: json['user_id'] is int
          ? json['user_id']
          : int.tryParse(json['user_id']?.toString() ?? ''),
      body: json['body']?.toString() ?? '',
      createdAt: created,
      updatedAt: updated,
      user: json['user'] != null && json['user'] is Map<String, dynamic>
          ? IssueUser.fromJson(json['user'])
          : null,
    );
  }

  String get timeAgo {
    if (createdAt == null) return '';
    final diff = DateTime.now().difference(createdAt!);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}';
  }
}

/// Represents an activity log entry on an Issue
class IssueActivityLog {
  final int id;
  final int? userId;
  final int? projectId;
  final String action;
  final String description;
  final DateTime? createdAt;
  final IssueUser? user;

  const IssueActivityLog({
    required this.id,
    this.userId,
    this.projectId,
    required this.action,
    required this.description,
    this.createdAt,
    this.user,
  });

  factory IssueActivityLog.fromJson(Map<String, dynamic> json) {
    DateTime? created;
    if (json['created_at'] != null) {
      created = DateTime.tryParse(json['created_at'].toString());
    }

    return IssueActivityLog(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      userId: json['user_id'] is int
          ? json['user_id']
          : int.tryParse(json['user_id']?.toString() ?? ''),
      projectId: json['project_id'] is int
          ? json['project_id']
          : int.tryParse(json['project_id']?.toString() ?? ''),
      action: json['action']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      createdAt: created,
      user: json['user'] != null && json['user'] is Map<String, dynamic>
          ? IssueUser.fromJson(json['user'])
          : null,
    );
  }

  String get timeAgo {
    if (createdAt == null) return '';
    final diff = DateTime.now().difference(createdAt!);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}';
  }

  String get formattedTime => timeAgo;

  IconData get actionIcon {
    final a = action.toLowerCase();
    if (a.contains('comment')) return Icons.chat_bubble_outline_rounded;
    if (a.contains('status')) return Icons.flag_outlined;
    if (a.contains('priority')) return Icons.priority_high_rounded;
    if (a.contains('assign')) return Icons.person_outline_rounded;
    if (a.contains('update')) return Icons.edit_outlined;
    if (a.contains('create') || a.contains('report'))
      return Icons.add_circle_outline_rounded;
    if (a.contains('delete') || a.contains('remove'))
      return Icons.delete_outline_rounded;
    return Icons.history_rounded;
  }

  Color get actionColor {
    final a = action.toLowerCase();
    if (a.contains('comment')) return const Color(0xFF3A7BD5);
    if (a.contains('status')) return const Color(0xFF10B981);
    if (a.contains('priority')) return const Color(0xFFE08A2E);
    if (a.contains('assign')) return const Color(0xFF8B5CF6);
    if (a.contains('update')) return const Color(0xFF6366F1);
    if (a.contains('delete')) return const Color(0xFFEF4444);
    return const Color(0xFF64748B);
  }
}

/// Complete issue details wrapper including issue model, comments and activity logs
class IssueDetailsData {
  final IssueModel issue;
  final List<IssueComment> comments;
  final List<IssueActivityLog> activityLogs;

  const IssueDetailsData({
    required this.issue,
    this.comments = const [],
    this.activityLogs = const [],
  });

  factory IssueDetailsData.fromJson(Map<String, dynamic> data) {
    final issueJson = data['issue'] is Map<String, dynamic>
        ? data['issue'] as Map<String, dynamic>
        : data;
    final parsedIssue = IssueModel.fromJson(issueJson);

    final List<IssueComment> parsedComments = [];
    final rawComments = issueJson['comments'] ?? data['comments'];
    if (rawComments is List) {
      for (final c in rawComments) {
        if (c is Map<String, dynamic>) {
          parsedComments.add(IssueComment.fromJson(c));
        }
      }
    }

    final List<IssueActivityLog> parsedLogs = [];
    final rawLogs = data['activity_logs'];
    if (rawLogs is List) {
      for (final log in rawLogs) {
        if (log is Map<String, dynamic>) {
          parsedLogs.add(IssueActivityLog.fromJson(log));
        }
      }
    }

    return IssueDetailsData(
      issue: parsedIssue,
      comments: parsedComments,
      activityLogs: parsedLogs,
    );
  }
}
