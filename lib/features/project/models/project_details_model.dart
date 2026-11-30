import 'package:flutter/material.dart';
import 'package:projectchat/core/config/api_endpoints.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'project_member_model.dart';
import 'project_model.dart';

/// Creator model for Project / Issue / Task
class ProjectCreatorModel {
  final int id;
  final String name;
  final String email;
  final String? avatarColor;
  final String? avatarPath;
  final String? avatarUrl;
  final String initials;
  final String username;

  const ProjectCreatorModel({
    required this.id,
    required this.name,
    this.email = '',
    this.avatarColor,
    this.avatarPath,
    this.avatarUrl,
    this.initials = '',
    this.username = '',
  });

  factory ProjectCreatorModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProjectCreatorModel(id: 0, name: 'Unknown');
    final name = json['name']?.toString() ?? 'Unknown';
    String inits = json['initials']?.toString() ?? '';
    if (inits.isEmpty && name.isNotEmpty) {
      final parts = name.trim().split(RegExp(r'\s+'));
      inits = parts.length >= 2
          ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
          : name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
    }

    return ProjectCreatorModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: name,
      email: json['email']?.toString() ?? '',
      avatarColor: json['avatar_color']?.toString(),
      avatarPath: json['avatar_path']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      initials: inits,
      username: json['username']?.toString() ?? '',
    );
  }

  Color get color {
    if (avatarColor != null && avatarColor!.isNotEmpty) {
      try {
        final clean = avatarColor!.replaceAll('#', '').trim();
        if (clean.length == 6) {
          return Color(int.parse('FF$clean', radix: 16));
        } else if (clean.length == 8) {
          return Color(int.parse(clean, radix: 16));
        }
      } catch (_) {}
    }
    return colorForName(name);
  }
}

/// Subtask model inside ProjectTaskDetailModel
class ProjectSubtaskModel {
  final int id;
  final int taskId;
  final String title;
  final bool isCompleted;
  final int position;
  final String? createdAt;
  final String? updatedAt;

  const ProjectSubtaskModel({
    required this.id,
    required this.taskId,
    required this.title,
    this.isCompleted = false,
    this.position = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory ProjectSubtaskModel.fromJson(Map<String, dynamic> json) {
    return ProjectSubtaskModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      taskId: json['task_id'] is int
          ? json['task_id']
          : int.tryParse(json['task_id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? '',
      isCompleted: json['is_completed'] == true || json['is_completed'] == 1,
      position: json['position'] is int
          ? json['position']
          : int.tryParse(json['position']?.toString() ?? '0') ?? 0,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

/// Task model inside Project details
class ProjectTaskDetailModel {
  final int id;
  final int projectId;
  final String title;
  final String? description;
  final String
      status; // 'todo', 'in_progress', 'review', 'testing', 'blocked', 'completed'
  final String priority; // 'low', 'medium', 'high', 'urgent'
  final int? assignedTo;
  final int? createdBy;
  final String? deadline;
  final String? completedAt;
  final double? estimatedHours;
  final double loggedHours;
  final int position;
  final String? createdAt;
  final String? updatedAt;
  final ProjectCreatorModel? assignee;
  final List<dynamic> labels;
  final List<ProjectSubtaskModel> subtasks;

  const ProjectTaskDetailModel({
    required this.id,
    required this.projectId,
    required this.title,
    this.description,
    this.status = 'todo',
    this.priority = 'medium',
    this.assignedTo,
    this.createdBy,
    this.deadline,
    this.completedAt,
    this.estimatedHours,
    this.loggedHours = 0.0,
    this.position = 0,
    this.createdAt,
    this.updatedAt,
    this.assignee,
    this.labels = const [],
    this.subtasks = const [],
  });

  factory ProjectTaskDetailModel.fromJson(Map<String, dynamic> json) {
    List<ProjectSubtaskModel> subList = [];
    if (json['subtasks'] is List) {
      subList = (json['subtasks'] as List)
          .whereType<Map<String, dynamic>>()
          .map((s) => ProjectSubtaskModel.fromJson(s))
          .toList();
    }

    return ProjectTaskDetailModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      projectId: json['project_id'] is int
          ? json['project_id']
          : int.tryParse(json['project_id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? 'Untitled Task',
      description: json['description']?.toString(),
      status: json['status']?.toString().toLowerCase() ?? 'todo',
      priority: json['priority']?.toString().toLowerCase() ?? 'medium',
      assignedTo: json['assigned_to'] is int
          ? json['assigned_to']
          : int.tryParse(json['assigned_to']?.toString() ?? ''),
      createdBy: json['created_by'] is int
          ? json['created_by']
          : int.tryParse(json['created_by']?.toString() ?? ''),
      deadline: json['deadline']?.toString(),
      completedAt: json['completed_at']?.toString(),
      estimatedHours: json['estimated_hours'] != null
          ? double.tryParse(json['estimated_hours'].toString())
          : null,
      loggedHours: json['logged_hours'] != null
          ? double.tryParse(json['logged_hours'].toString()) ?? 0.0
          : 0.0,
      position: json['position'] is int
          ? json['position']
          : int.tryParse(json['position']?.toString() ?? '0') ?? 0,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      assignee: json['assignee'] is Map<String, dynamic>
          ? ProjectCreatorModel.fromJson(json['assignee'])
          : null,
      labels: json['labels'] is List ? json['labels'] as List : const [],
      subtasks: subList,
    );
  }

  Color get priorityColor {
    switch (priority) {
      case 'urgent':
        return const Color(0xFFEF4444);
      case 'high':
        return const Color(0xFFF97316);
      case 'medium':
        return const Color(0xFFF59E0B);
      case 'low':
      default:
        return const Color(0xFF10B981);
    }
  }

  Color get statusColor {
    switch (status) {
      case 'completed':
        return const Color(0xFF10B981);
      case 'in_progress':
        return const Color(0xFF3B82F6);
      case 'review':
        return const Color(0xFF8B5CF6);
      case 'testing':
        return const Color(0xFF06B6D4);
      case 'blocked':
        return const Color(0xFFEF4444);
      case 'todo':
      default:
        return const Color(0xFF6B7280);
    }
  }

  String get formattedStatus {
    switch (status) {
      case 'in_progress':
        return 'In Progress';
      case 'todo':
        return 'To Do';
      case 'review':
        return 'Review';
      case 'testing':
        return 'Testing';
      case 'blocked':
        return 'Blocked';
      case 'completed':
        return 'Completed';
      default:
        return status.replaceAll('_', ' ').toUpperCase();
    }
  }

  String get formattedDeadline {
    if (deadline == null || deadline!.trim().isEmpty) return 'No deadline';
    try {
      final dt = DateTime.parse(deadline!);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return deadline!;
    }
  }

  bool get isCompleted => status.toLowerCase() == 'completed';

  String get priorityDisplay => priority.toUpperCase();

  String get statusDisplay => formattedStatus;

  String get dueDateFormatted => formattedDeadline;
}

/// Issue model inside Project details
class ProjectIssueDetailModel {
  final int id;
  final int projectId;
  final String title;
  final String? description;
  final String priority; // 'critical', 'high', 'medium', 'low'
  final String status; // 'open', 'resolved', 'closed'
  final int? assignedTo;
  final int? reportedBy;
  final int? linkedTaskId;
  final String? createdAt;
  final String? updatedAt;
  final ProjectCreatorModel? assignee;
  final ProjectCreatorModel? reporter;

  const ProjectIssueDetailModel({
    required this.id,
    required this.projectId,
    required this.title,
    this.description,
    this.priority = 'medium',
    this.status = 'open',
    this.assignedTo,
    this.reportedBy,
    this.linkedTaskId,
    this.createdAt,
    this.updatedAt,
    this.assignee,
    this.reporter,
  });

  factory ProjectIssueDetailModel.fromJson(Map<String, dynamic> json) {
    return ProjectIssueDetailModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      projectId: json['project_id'] is int
          ? json['project_id']
          : int.tryParse(json['project_id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? 'Untitled Issue',
      description: json['description']?.toString(),
      priority: json['priority']?.toString().toLowerCase() ?? 'medium',
      status: json['status']?.toString().toLowerCase() ?? 'open',
      assignedTo: json['assigned_to'] is int
          ? json['assigned_to']
          : int.tryParse(json['assigned_to']?.toString() ?? ''),
      reportedBy: json['reported_by'] is int
          ? json['reported_by']
          : int.tryParse(json['reported_by']?.toString() ?? ''),
      linkedTaskId: json['linked_task_id'] is int
          ? json['linked_task_id']
          : int.tryParse(json['linked_task_id']?.toString() ?? ''),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      assignee: json['assignee'] is Map<String, dynamic>
          ? ProjectCreatorModel.fromJson(json['assignee'])
          : null,
      reporter: json['reporter'] is Map<String, dynamic>
          ? ProjectCreatorModel.fromJson(json['reporter'])
          : null,
    );
  }

  Color get priorityColor {
    switch (priority) {
      case 'critical':
        return const Color(0xFFDC2626);
      case 'high':
        return const Color(0xFFF97316);
      case 'medium':
        return const Color(0xFFF59E0B);
      case 'low':
      default:
        return const Color(0xFF10B981);
    }
  }

  Color get statusColor {
    switch (status) {
      case 'resolved':
        return const Color(0xFF10B981);
      case 'closed':
        return const Color(0xFF6B7280);
      case 'open':
      default:
        return const Color(0xFFEF4444);
    }
  }

  String get formattedStatus {
    switch (status) {
      case 'resolved':
        return 'Resolved';
      case 'closed':
        return 'Closed';
      case 'open':
      default:
        return 'Open';
    }
  }
}

/// File model inside Project details
class ProjectFileDetailModel {
  final int id;
  final int projectId;
  final int? uploadedBy;
  final int? messageId;
  final String name;
  final String path;
  final String mimeType;
  final int size;
  final String category; // 'video', 'document', 'image', 'audio', etc.
  final String? createdAt;
  final String? updatedAt;
  final ProjectCreatorModel? uploader;

  const ProjectFileDetailModel({
    required this.id,
    required this.projectId,
    this.uploadedBy,
    this.messageId,
    required this.name,
    required this.path,
    this.mimeType = '',
    this.size = 0,
    this.category = 'document',
    this.createdAt,
    this.updatedAt,
    this.uploader,
  });

  factory ProjectFileDetailModel.fromJson(Map<String, dynamic> json) {
    return ProjectFileDetailModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      projectId: json['project_id'] is int
          ? json['project_id']
          : int.tryParse(json['project_id']?.toString() ?? '0') ?? 0,
      uploadedBy: json['uploaded_by'] is int
          ? json['uploaded_by']
          : int.tryParse(json['uploaded_by']?.toString() ?? ''),
      messageId: json['message_id'] is int
          ? json['message_id']
          : int.tryParse(json['message_id']?.toString() ?? ''),
      name: json['name']?.toString() ??
          json['file_name']?.toString() ??
          json['filename']?.toString() ??
          json['original_name']?.toString() ??
          'Untitled File',
      path: json['path']?.toString() ??
          json['file_url']?.toString() ??
          json['url']?.toString() ??
          json['file_path']?.toString() ??
          '',
      mimeType: json['mime_type']?.toString() ??
          json['mime']?.toString() ??
          json['content_type']?.toString() ??
          '',
      size: json['size'] is int
          ? json['size']
          : int.tryParse(json['size']?.toString() ?? '0') ?? 0,
      category: json['category']?.toString().toLowerCase() ??
          json['type']?.toString().toLowerCase() ??
          'document',
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      uploader: json['uploader'] is Map<String, dynamic>
          ? ProjectCreatorModel.fromJson(json['uploader'])
          : null,
    );
  }

  String get formattedSize {
    if (size <= 0) return '0 B';
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String get downloadUrl => resolvedUrl;

  String get resolvedUrl {
    final raw = path.trim();
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    if (raw.startsWith('/storage/')) {
      return '${ApiConfig.domain}$raw';
    }
    if (raw.startsWith('storage/')) {
      return '${ApiConfig.domain}/$raw';
    }
    if (raw.startsWith('/')) {
      return '${ApiConfig.domain}$raw';
    }
    return '${ApiConfig.domain}/storage/$raw';
  }

  bool get isImage {
    final cat = category.toLowerCase().trim();
    if (cat == 'image' || cat == 'photo' || cat == 'picture') return true;
    final m = mimeType.toLowerCase().trim();
    if (m.startsWith('image/')) return true;
    final n = name.toLowerCase().trim();
    final p = path.toLowerCase().trim();
    for (final ext in const [
      '.jpg',
      '.jpeg',
      '.png',
      '.webp',
      '.gif',
      '.bmp',
      '.heic',
      '.heif',
      '.svg'
    ]) {
      if (n.endsWith(ext) || p.endsWith(ext)) return true;
    }
    return false;
  }

  bool get isVoice {
    final cat = category.toLowerCase().trim();
    if (cat == 'voice' || cat == 'audio' || cat == 'recording') return true;
    final m = mimeType.toLowerCase().trim();
    if (m.startsWith('audio/')) return true;
    final n = name.toLowerCase().trim();
    final p = path.toLowerCase().trim();
    for (final ext in const [
      '.m4a',
      '.mp3',
      '.wav',
      '.aac',
      '.ogg',
      '.opus',
      '.oga',
      '.flac',
      '.wma',
      '.amr'
    ]) {
      if (n.endsWith(ext) || p.endsWith(ext)) return true;
    }
    return false;
  }

  bool get isPdf {
    final m = mimeType.toLowerCase().trim();
    if (m.contains('pdf')) return true;
    final n = name.toLowerCase().trim();
    final p = path.toLowerCase().trim();
    return n.endsWith('.pdf') || p.endsWith('.pdf');
  }

  String get fileExtension {
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < name.length - 1) {
      return name.substring(dotIndex + 1).toUpperCase();
    }
    final pathDot = path.lastIndexOf('.');
    if (pathDot != -1 && pathDot < path.length - 1) {
      return path.substring(pathDot + 1).toUpperCase();
    }
    if (isVoice) return 'VOICE';
    if (isImage) return 'IMAGE';
    return category.toUpperCase();
  }

  String get formattedDate {
    if (createdAt == null || createdAt!.isEmpty) return '';
    try {
      final dt = DateTime.parse(createdAt!).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inDays == 0 && dt.day == now.day) {
        final hour =
            dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
        final minute = dt.minute.toString().padLeft(2, '0');
        final ampm = dt.hour >= 12 ? 'PM' : 'AM';
        return 'Today, $hour:$minute $ampm';
      }
      if (diff.inDays == 1 || (diff.inDays == 0 && dt.day != now.day)) {
        return 'Yesterday';
      }
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return createdAt!;
    }
  }

  IconData get iconData {
    if (isImage) return Icons.image_rounded;
    if (isVoice) return Icons.mic_rounded;
    if (isPdf) return Icons.picture_as_pdf_rounded;

    final lowerName = name.toLowerCase();
    if (lowerName.endsWith('.docx') || lowerName.endsWith('.doc')) {
      return Icons.description_rounded;
    }
    if (lowerName.endsWith('.xlsx') ||
        lowerName.endsWith('.xls') ||
        lowerName.endsWith('.csv')) {
      return Icons.table_chart_rounded;
    }
    if (lowerName.endsWith('.pptx') || lowerName.endsWith('.ppt')) {
      return Icons.slideshow_rounded;
    }
    if (lowerName.endsWith('.zip') ||
        lowerName.endsWith('.rar') ||
        lowerName.endsWith('.7z') ||
        lowerName.endsWith('.tar')) {
      return Icons.folder_zip_rounded;
    }
    if (lowerName.endsWith('.txt') ||
        lowerName.endsWith('.rtf') ||
        lowerName.endsWith('.md')) {
      return Icons.article_rounded;
    }
    if (category.toLowerCase() == 'video' ||
        lowerName.endsWith('.mp4') ||
        lowerName.endsWith('.webm') ||
        lowerName.endsWith('.mov')) {
      return Icons.videocam_rounded;
    }
    return Icons.insert_drive_file_rounded;
  }

  Color get iconColor {
    if (isImage) return const Color(0xFF10B981);
    if (isVoice) return const Color(0xFF8B5CF6);
    if (isPdf) return const Color(0xFFEF4444);

    final lowerName = name.toLowerCase();
    if (lowerName.endsWith('.docx') || lowerName.endsWith('.doc')) {
      return const Color(0xFF2563EB);
    }
    if (lowerName.endsWith('.xlsx') ||
        lowerName.endsWith('.xls') ||
        lowerName.endsWith('.csv')) {
      return const Color(0xFF059669);
    }
    if (lowerName.endsWith('.pptx') || lowerName.endsWith('.ppt')) {
      return const Color(0xFFEA580C);
    }
    if (lowerName.endsWith('.zip') ||
        lowerName.endsWith('.rar') ||
        lowerName.endsWith('.7z') ||
        lowerName.endsWith('.tar')) {
      return const Color(0xFFD97706);
    }
    if (lowerName.endsWith('.txt') ||
        lowerName.endsWith('.rtf') ||
        lowerName.endsWith('.md')) {
      return const Color(0xFF64748B);
    }
    if (category.toLowerCase() == 'video' ||
        lowerName.endsWith('.mp4') ||
        lowerName.endsWith('.webm') ||
        lowerName.endsWith('.mov')) {
      return const Color(0xFFEC4899);
    }
    return const Color(0xFF6366F1);
  }
}

/// Calendar event model inside Project details
class ProjectCalendarEventModel {
  final int id;
  final int projectId;
  final String title;
  final String type;
  final String? eventDate;
  final String? eventTime;
  final String priority;
  final int? assignedTo;
  final String? notes;
  final int? createdBy;
  final String? createdAt;
  final String? updatedAt;

  const ProjectCalendarEventModel({
    required this.id,
    required this.projectId,
    required this.title,
    this.type = 'task',
    this.eventDate,
    this.eventTime,
    this.priority = 'normal',
    this.assignedTo,
    this.notes,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  factory ProjectCalendarEventModel.fromJson(Map<String, dynamic> json) {
    return ProjectCalendarEventModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      projectId: json['project_id'] is int
          ? json['project_id']
          : int.tryParse(json['project_id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? '',
      type: json['type']?.toString() ?? 'task',
      eventDate: json['event_date']?.toString(),
      eventTime: json['event_time']?.toString(),
      priority: json['priority']?.toString().toLowerCase() ?? 'normal',
      assignedTo: json['assigned_to'] is int
          ? json['assigned_to']
          : int.tryParse(json['assigned_to']?.toString() ?? ''),
      notes: json['notes']?.toString(),
      createdBy: json['created_by'] is int
          ? json['created_by']
          : int.tryParse(json['created_by']?.toString() ?? ''),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

/// Activity Log model inside Project details
class ProjectActivityLogModel {
  final int id;
  final int? userId;
  final int? projectId;
  final String action;
  final String? subjectType;
  final int? subjectId;
  final String description;
  final dynamic metadata;
  final String? createdAt;
  final String? updatedAt;
  final ProjectCreatorModel? user;

  const ProjectActivityLogModel({
    required this.id,
    this.userId,
    this.projectId,
    required this.action,
    this.subjectType,
    this.subjectId,
    required this.description,
    this.metadata,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory ProjectActivityLogModel.fromJson(Map<String, dynamic> json) {
    return ProjectActivityLogModel(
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
      subjectType: json['subject_type']?.toString(),
      subjectId: json['subject_id'] is int
          ? json['subject_id']
          : int.tryParse(json['subject_id']?.toString() ?? ''),
      description: json['description']?.toString() ?? '',
      metadata: json['metadata'],
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      user: json['user'] is Map<String, dynamic>
          ? ProjectCreatorModel.fromJson(json['user'])
          : null,
    );
  }

  String get timeAgo {
    if (createdAt == null || createdAt!.isEmpty) return '';
    try {
      final dt = DateTime.parse(createdAt!).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inSeconds < 60) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return '${dt.month}/${dt.day}/${dt.year}';
    } catch (_) {
      return createdAt!;
    }
  }

  IconData get actionIcon {
    if (action.contains('task')) return Icons.check_circle_outline_rounded;
    if (action.contains('issue')) return Icons.bug_report_outlined;
    if (action.contains('message') || action.contains('pinned'))
      return Icons.chat_bubble_outline_rounded;
    if (action.contains('progress')) return Icons.trending_up_rounded;
    if (action.contains('file')) return Icons.attach_file_rounded;
    return Icons.history_rounded;
  }
}

/// Metrics model returned by GET /projects/{id}
class ProjectMetricsModel {
  final int totalTasks;
  final int completedTasks;
  final int inProgressTasks;
  final int reviewTasks;
  final int todoTasks;
  final int blockedTasks;
  final int overdueTasks;
  final double taskCompletionRate;
  final double totalEstimatedHours;
  final double totalLoggedHours;
  final int totalIssues;
  final int openIssues;
  final int resolvedIssues;
  final int criticalIssues;
  final int totalMembers;
  final int totalFiles;
  final int totalFileBytes;

  const ProjectMetricsModel({
    this.totalTasks = 0,
    this.completedTasks = 0,
    this.inProgressTasks = 0,
    this.reviewTasks = 0,
    this.todoTasks = 0,
    this.blockedTasks = 0,
    this.overdueTasks = 0,
    this.taskCompletionRate = 0.0,
    this.totalEstimatedHours = 0.0,
    this.totalLoggedHours = 0.0,
    this.totalIssues = 0,
    this.openIssues = 0,
    this.resolvedIssues = 0,
    this.criticalIssues = 0,
    this.totalMembers = 0,
    this.totalFiles = 0,
    this.totalFileBytes = 0,
  });

  factory ProjectMetricsModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProjectMetricsModel();
    return ProjectMetricsModel(
      totalTasks: _parseInt(json['total_tasks']),
      completedTasks: _parseInt(json['completed_tasks']),
      inProgressTasks: _parseInt(json['in_progress_tasks']),
      reviewTasks: _parseInt(json['review_tasks']),
      todoTasks: _parseInt(json['todo_tasks']),
      blockedTasks: _parseInt(json['blocked_tasks']),
      overdueTasks: _parseInt(json['overdue_tasks']),
      taskCompletionRate: _parseDouble(json['task_completion_rate']),
      totalEstimatedHours: _parseDouble(json['total_estimated_hours']),
      totalLoggedHours: _parseDouble(json['total_logged_hours']),
      totalIssues: _parseInt(json['total_issues']),
      openIssues: _parseInt(json['open_issues']),
      resolvedIssues: _parseInt(json['resolved_issues']),
      criticalIssues: _parseInt(json['critical_issues']),
      totalMembers: _parseInt(json['total_members']),
      totalFiles: _parseInt(json['total_files']),
      totalFileBytes: _parseInt(json['total_file_bytes']),
    );
  }

  static int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }

  static double _parseDouble(dynamic val) {
    if (val is num) return val.toDouble();
    return double.tryParse(val?.toString() ?? '0') ?? 0.0;
  }

  String get formattedFileBytes {
    if (totalFileBytes <= 0) return '0 B';
    if (totalFileBytes < 1024) return '$totalFileBytes B';
    if (totalFileBytes < 1024 * 1024)
      return '${(totalFileBytes / 1024).toStringAsFixed(1)} KB';
    return '${(totalFileBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Member stats returned inside data.member_stats
class ProjectMemberStatModel {
  final int userId;
  final String name;
  final String role;
  final String? avatarColor;
  final String? avatarUrl;
  final String initials;
  final int assignedTasksCount;
  final int completedTasksCount;
  final double loggedHours;

  const ProjectMemberStatModel({
    required this.userId,
    required this.name,
    this.role = 'member',
    this.avatarColor,
    this.avatarUrl,
    this.initials = '',
    this.assignedTasksCount = 0,
    this.completedTasksCount = 0,
    this.loggedHours = 0.0,
  });

  factory ProjectMemberStatModel.fromJson(Map<String, dynamic> json) {
    return ProjectMemberStatModel(
      userId: json['user_id'] is int
          ? json['user_id']
          : int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Member',
      role: json['role']?.toString().toLowerCase() ?? 'member',
      avatarColor: json['avatar_color']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      initials: json['initials']?.toString() ?? '',
      assignedTasksCount: json['assigned_tasks_count'] is int
          ? json['assigned_tasks_count']
          : int.tryParse(json['assigned_tasks_count']?.toString() ?? '0') ?? 0,
      completedTasksCount: json['completed_tasks_count'] is int
          ? json['completed_tasks_count']
          : int.tryParse(json['completed_tasks_count']?.toString() ?? '0') ?? 0,
      loggedHours: json['logged_hours'] != null
          ? double.tryParse(json['logged_hours'].toString()) ?? 0.0
          : 0.0,
    );
  }
}

/// Milestone model returned inside data.milestones
class ProjectMilestoneModel {
  final String id;
  final String title;
  final String date;
  final String type;
  final String priority;
  final String? assignee;

  const ProjectMilestoneModel({
    required this.id,
    required this.title,
    required this.date,
    this.type = 'task',
    this.priority = 'normal',
    this.assignee,
  });

  factory ProjectMilestoneModel.fromJson(Map<String, dynamic> json) {
    return ProjectMilestoneModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      type: json['type']?.toString() ?? 'task',
      priority: json['priority']?.toString().toLowerCase() ?? 'normal',
      assignee: json['assignee']?.toString(),
    );
  }

  String get formattedDate {
    if (date.isEmpty) return '';
    try {
      final dt = DateTime.parse(date);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return date;
    }
  }
}

/// Project details object parsed directly from `data.project`
class ProjectDetailModel {
  final int id;
  final String name;
  final String description;
  final String status;
  final int progress;
  final String? deadline;
  final String colorHex;
  final int? createdBy;
  final String? createdAt;
  final String? updatedAt;
  final ProjectCreatorModel? creator;
  final List<ProjectMemberModel> members;
  final List<ProjectTaskDetailModel> tasks;
  final List<ProjectIssueDetailModel> issues;
  final List<ProjectFileDetailModel> files;
  final List<ProjectCalendarEventModel> calendarEvents;
  final List<ProjectActivityLogModel> activityLogs;

  const ProjectDetailModel({
    required this.id,
    required this.name,
    this.description = '',
    this.status = 'active',
    this.progress = 0,
    this.deadline,
    this.colorHex = '#209D77',
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.creator,
    this.members = const [],
    this.tasks = const [],
    this.issues = const [],
    this.files = const [],
    this.calendarEvents = const [],
    this.activityLogs = const [],
  });

  factory ProjectDetailModel.fromJson(Map<String, dynamic> json) {
    final rawId =
        json['id'] ?? json['project_id'] ?? json['projectId'] ?? json['_id'];
    int parsedId = 0;
    if (rawId is int) {
      parsedId = rawId;
    } else if (rawId != null) {
      parsedId = int.tryParse(rawId.toString()) ?? 0;
    }

    // Parse members
    List<ProjectMemberModel> memberList = [];
    if (json['members'] is List) {
      memberList = (json['members'] as List)
          .whereType<Map<String, dynamic>>()
          .map((m) => ProjectMemberModel.fromJson(m))
          .toList();
    }

    // Parse tasks
    List<ProjectTaskDetailModel> taskList = [];
    if (json['tasks'] is List) {
      taskList = (json['tasks'] as List)
          .whereType<Map<String, dynamic>>()
          .map((t) => ProjectTaskDetailModel.fromJson(t))
          .toList();
    }

    // Parse issues
    List<ProjectIssueDetailModel> issueList = [];
    if (json['issues'] is List) {
      issueList = (json['issues'] as List)
          .whereType<Map<String, dynamic>>()
          .map((i) => ProjectIssueDetailModel.fromJson(i))
          .toList();
    }

    // Parse files
    List<ProjectFileDetailModel> fileList = [];
    if (json['files'] is List) {
      fileList = (json['files'] as List)
          .whereType<Map<String, dynamic>>()
          .map((f) => ProjectFileDetailModel.fromJson(f))
          .toList();
    }

    // Parse calendar events
    List<ProjectCalendarEventModel> eventList = [];
    if (json['calendar_events'] is List) {
      eventList = (json['calendar_events'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => ProjectCalendarEventModel.fromJson(e))
          .toList();
    }

    // Parse activity logs
    List<ProjectActivityLogModel> logList = [];
    if (json['activity_logs'] is List) {
      logList = (json['activity_logs'] as List)
          .whereType<Map<String, dynamic>>()
          .map((l) => ProjectActivityLogModel.fromJson(l))
          .toList();
    }

    return ProjectDetailModel(
      id: parsedId,
      name: json['name']?.toString() ?? 'Untitled Project',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString().toLowerCase() ?? 'active',
      progress: json['progress'] is int
          ? json['progress']
          : int.tryParse(json['progress']?.toString() ?? '0') ?? 0,
      deadline: json['deadline']?.toString(),
      colorHex: json['color']?.toString() ?? '#209D77',
      createdBy: json['created_by'] is int
          ? json['created_by']
          : int.tryParse(json['created_by']?.toString() ?? ''),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      creator: json['creator'] is Map<String, dynamic>
          ? ProjectCreatorModel.fromJson(json['creator'])
          : null,
      members: memberList,
      tasks: taskList,
      issues: issueList,
      files: fileList,
      calendarEvents: eventList,
      activityLogs: logList,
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
        : 'PR';
  }

  String get formattedDeadline {
    if (deadline == null || deadline!.trim().isEmpty) return 'No deadline';
    try {
      final dt = DateTime.parse(deadline!);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return deadline!;
    }
  }

  String get formattedCreatedAt {
    if (createdAt == null || createdAt!.trim().isEmpty) return '';
    try {
      final dt = DateTime.parse(createdAt!);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return createdAt!;
    }
  }

  /// Convert to ProjectModel for compatibility with other components
  ProjectModel toProjectModel() {
    return ProjectModel(
      id: id,
      name: name,
      description: description,
      status: status,
      progress: progress,
      deadline: deadline,
      colorHex: colorHex,
      createdBy: createdBy,
      createdAt: createdAt,
      updatedAt: updatedAt,
      membersCount: members.length,
      tasksCount: tasks.length,
      issuesCount: issues.length,
    );
  }

  ProjectDetailModel copyWith({
    int? id,
    String? name,
    String? description,
    String? status,
    int? progress,
    String? deadline,
    String? colorHex,
    int? createdBy,
    String? createdAt,
    String? updatedAt,
    ProjectCreatorModel? creator,
    List<ProjectMemberModel>? members,
    List<ProjectTaskDetailModel>? tasks,
    List<ProjectIssueDetailModel>? issues,
    List<ProjectFileDetailModel>? files,
    List<ProjectCalendarEventModel>? calendarEvents,
    List<ProjectActivityLogModel>? activityLogs,
  }) {
    return ProjectDetailModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      deadline: deadline ?? this.deadline,
      colorHex: colorHex ?? this.colorHex,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      creator: creator ?? this.creator,
      members: members ?? this.members,
      tasks: tasks ?? this.tasks,
      issues: issues ?? this.issues,
      files: files ?? this.files,
      calendarEvents: calendarEvents ?? this.calendarEvents,
      activityLogs: activityLogs ?? this.activityLogs,
    );
  }
}

/// Container data model for the complete `GET /projects/{id}` payload
class ProjectDetailsData {
  final ProjectDetailModel project;
  final ProjectMetricsModel metrics;
  final List<ProjectMemberStatModel> memberStats;
  final List<ProjectMilestoneModel> milestones;

  const ProjectDetailsData({
    required this.project,
    this.metrics = const ProjectMetricsModel(),
    this.memberStats = const [],
    this.milestones = const [],
  });

  ProjectDetailsData copyWith({
    ProjectDetailModel? project,
    ProjectMetricsModel? metrics,
    List<ProjectMemberStatModel>? memberStats,
    List<ProjectMilestoneModel>? milestones,
  }) {
    return ProjectDetailsData(
      project: project ?? this.project,
      metrics: metrics ?? this.metrics,
      memberStats: memberStats ?? this.memberStats,
      milestones: milestones ?? this.milestones,
    );
  }

  factory ProjectDetailsData.fromJson(Map<String, dynamic> json) {
    final projJson = (json['project'] is Map<String, dynamic>)
        ? json['project'] as Map<String, dynamic>
        : json;

    final metricsJson = (json['metrics'] is Map<String, dynamic>)
        ? json['metrics'] as Map<String, dynamic>
        : null;

    List<ProjectMemberStatModel> stats = [];
    if (json['member_stats'] is List) {
      stats = (json['member_stats'] as List)
          .whereType<Map<String, dynamic>>()
          .map((s) => ProjectMemberStatModel.fromJson(s))
          .toList();
    }

    List<ProjectMilestoneModel> mList = [];
    if (json['milestones'] is List) {
      mList = (json['milestones'] as List)
          .whereType<Map<String, dynamic>>()
          .map((m) => ProjectMilestoneModel.fromJson(m))
          .toList();
    }

    return ProjectDetailsData(
      project: ProjectDetailModel.fromJson(projJson),
      metrics: ProjectMetricsModel.fromJson(metricsJson),
      memberStats: stats,
      milestones: mList,
    );
  }
}

/// Full API response envelope for `GET /projects/{id}`
class ProjectDetailsResponse {
  final bool success;
  final String message;
  final ProjectDetailsData? data;

  const ProjectDetailsResponse({
    this.success = false,
    this.message = '',
    this.data,
  });

  factory ProjectDetailsResponse.fromJson(Map<String, dynamic> json) {
    ProjectDetailsData? parsedData;
    if (json['data'] is Map<String, dynamic>) {
      parsedData =
          ProjectDetailsData.fromJson(json['data'] as Map<String, dynamic>);
    } else if (json['project'] is Map<String, dynamic>) {
      parsedData = ProjectDetailsData.fromJson(json);
    }

    return ProjectDetailsResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: parsedData,
    );
  }
}
