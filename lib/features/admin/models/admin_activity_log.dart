import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/shared/models/user.dart';

/// Admin Activity Log model
enum ActivityStatus { success, warning, info, failed }

class AdminActivityLog {
  final String id;
  final String userId;
  final String userName;
  final String userUsername;
  final UserRole userRole;
  final String? userAvatarColor;
  final String? userAvatarUrl;
  final String? userInitials;
  final dynamic projectId;
  final String? projectName;
  final String action;
  final String formattedAction;
  final String module;
  final DateTime timestamp;
  final String timeFormatted;
  final ActivityStatus status;
  final String details;
  final String ipAddress;
  final String? subjectType;
  final dynamic subjectId;

  const AdminActivityLog({
    required this.id,
    required this.userId,
    required this.userName,
    this.userUsername = '',
    required this.userRole,
    this.userAvatarColor,
    this.userAvatarUrl,
    this.userInitials,
    this.projectId,
    this.projectName,
    required this.action,
    String? formattedAction,
    required this.module,
    required this.timestamp,
    required this.timeFormatted,
    this.status = ActivityStatus.success,
    this.details = '',
    this.ipAddress = '',
    this.subjectType,
    this.subjectId,
  }) : formattedAction = formattedAction ?? action;

  factory AdminActivityLog.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] as Map<String, dynamic>?;
    final projMap = json['project'] as Map<String, dynamic>?;
    final dt = DateTime.tryParse(json['created_at']?.toString() ?? '') ??
        DateTime.now();

    final diff = DateTime.now().difference(dt);
    String timeStr;
    if (diff.inSeconds < 60) {
      timeStr = 'Just now';
    } else if (diff.inMinutes < 60) {
      timeStr = '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      timeStr = '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      timeStr = '${diff.inDays}d ago';
    } else {
      timeStr =
          '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    }

    final rawAction = json['action']?.toString() ?? 'Workspace Activity';
    final actLower = rawAction.toLowerCase();

    ActivityStatus st = ActivityStatus.info;
    if (actLower.contains('delete') ||
        actLower.contains('remove') ||
        actLower.contains('revoke')) {
      st = ActivityStatus.warning;
    } else if (actLower.contains('create') ||
        actLower.contains('add') ||
        actLower.contains('upload') ||
        actLower.contains('join') ||
        actLower.contains('send') ||
        actLower.contains('complete')) {
      st = ActivityStatus.success;
    }

    String mod = 'System';
    if (projMap != null &&
        projMap['name'] != null &&
        projMap['name'].toString().isNotEmpty) {
      mod = projMap['name'].toString();
    } else if (actLower.startsWith('wiki')) {
      mod = 'Wiki';
    } else if (actLower.contains('event')) {
      mod = 'Calendar';
    } else if (actLower.contains('file')) {
      mod = 'Files';
    } else if (actLower.contains('task')) {
      mod = 'Tasks';
    } else if (actLower.contains('issue')) {
      mod = 'Issues';
    } else if (actLower.contains('user') || actLower.contains('invitation')) {
      mod = 'Team & Users';
    } else if (json['subject_type'] != null) {
      final parts = json['subject_type'].toString().split('\\');
      mod = parts.isNotEmpty ? parts.last : 'System';
    }

    String humanAction = rawAction
        .replaceAll('.', ' ')
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) =>
            w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
        .join(' ')
        .trim();

    return AdminActivityLog(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      userName: userMap?['name']?.toString() ?? 'System User',
      userUsername: userMap?['username']?.toString() ?? '',
      userRole: UserRole.admin,
      userAvatarColor: userMap?['avatar_color']?.toString(),
      userAvatarUrl: userMap?['avatar_url']?.toString(),
      userInitials: userMap?['initials']?.toString(),
      projectId: json['project_id'],
      projectName: projMap?['name']?.toString(),
      action: rawAction,
      formattedAction: humanAction,
      module: mod,
      timestamp: dt,
      timeFormatted: timeStr,
      status: st,
      details: json['description']?.toString() ?? '',
      ipAddress: json['metadata'] is Map
          ? (json['metadata']['ip']?.toString() ?? '')
          : '',
      subjectType: json['subject_type']?.toString(),
      subjectId: json['subject_id'],
    );
  }
}
