import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Detailed user representation in Task Details response
class TaskDetailsUser {
  final dynamic id;
  final String name;
  final String username;
  final String email;
  final String role;
  final String title;
  final String? phone;
  final String? avatarColor;
  final String? avatarPath;
  final String status;
  final String? lastSeenAt;
  final String initials;
  final String? avatarUrl;

  const TaskDetailsUser({
    required this.id,
    required this.name,
    this.username = '',
    this.email = '',
    this.role = 'member',
    this.title = '',
    this.phone,
    this.avatarColor,
    this.avatarPath,
    this.status = 'available',
    this.lastSeenAt,
    this.initials = '',
    this.avatarUrl,
  });

  factory TaskDetailsUser.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const TaskDetailsUser(id: 0, name: 'Unknown User');
    }

    final rawName =
        json['name']?.toString() ?? json['username']?.toString() ?? 'User';

    String inits = json['initials']?.toString() ?? '';
    if (inits.isEmpty && rawName.isNotEmpty) {
      final parts = rawName.trim().split(RegExp(r'\s+'));
      inits = parts.length >= 2
          ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
          : rawName.substring(0, rawName.length >= 2 ? 2 : 1).toUpperCase();
    }

    return TaskDetailsUser(
      id: json['id'],
      name: rawName,
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'member',
      title: json['title']?.toString() ?? '',
      phone: json['phone']?.toString(),
      avatarColor: json['avatar_color']?.toString(),
      avatarPath: json['avatar_path']?.toString(),
      status: json['status']?.toString() ?? 'available',
      lastSeenAt: json['last_seen_at']?.toString(),
      initials: inits,
      avatarUrl: json['avatar_url']?.toString(),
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

/// Project member representation with pivot role
class TaskProjectMember {
  final TaskDetailsUser user;
  final String roleInProject;

  const TaskProjectMember({
    required this.user,
    this.roleInProject = 'member',
  });

  factory TaskProjectMember.fromJson(Map<String, dynamic> json) {
    final user = TaskDetailsUser.fromJson(json);
    String projectRole = user.role;
    if (json['pivot'] is Map<String, dynamic>) {
      projectRole = json['pivot']['role']?.toString() ?? projectRole;
    }
    return TaskProjectMember(
      user: user,
      roleInProject: projectRole,
    );
  }
}

/// Project metadata inside Task Details
class TaskDetailsProject {
  final dynamic id;
  final String name;
  final String description;
  final String status;
  final int progress;
  final String? deadline;
  final String? colorHex;
  final dynamic createdBy;
  final String? createdAt;
  final String? updatedAt;
  final List<TaskProjectMember> members;

  const TaskDetailsProject({
    required this.id,
    required this.name,
    this.description = '',
    this.status = 'in_progress',
    this.progress = 0,
    this.deadline,
    this.colorHex,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.members = const [],
  });

  factory TaskDetailsProject.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const TaskDetailsProject(id: 0, name: 'Project');
    }

    final List<TaskProjectMember> memberList = [];
    if (json['members'] is List) {
      for (final m in json['members']) {
        if (m is Map<String, dynamic>) {
          memberList.add(TaskProjectMember.fromJson(m));
        }
      }
    }

    int parseNum(dynamic val) {
      if (val is num) return val.toInt();
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    return TaskDetailsProject(
      id: json['id'],
      name: json['name']?.toString() ?? 'Project',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? 'in_progress',
      progress: parseNum(json['progress']),
      deadline: json['deadline']?.toString(),
      colorHex: json['color']?.toString() ?? json['color_hex']?.toString(),
      createdBy: json['created_by'],
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      members: memberList,
    );
  }

  Color get color {
    if (colorHex != null && colorHex!.isNotEmpty) {
      try {
        final clean = colorHex!.replaceAll('#', '').trim();
        if (clean.length == 6) {
          return Color(int.parse('FF$clean', radix: 16));
        } else if (clean.length == 8) {
          return Color(int.parse(clean, radix: 16));
        }
      } catch (_) {}
    }
    return colorForName(name);
  }

  String get formattedDeadline {
    if (deadline == null || deadline!.trim().isEmpty) return 'No deadline';
    try {
      final dt = DateTime.parse(deadline!.trim());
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
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return deadline!;
    }
  }

  String get statusDisplay {
    switch (status.toLowerCase()) {
      case 'in_progress':
        return 'In Progress';
      case 'active':
        return 'Active';
      case 'completed':
        return 'Completed';
      case 'on_hold':
        return 'On Hold';
      default:
        return status.replaceAll('_', ' ').toUpperCase();
    }
  }
}

/// Subtask model inside Task Details
class TaskSubtaskItem {
  final dynamic id;
  final dynamic taskId;
  final String title;
  final bool isCompleted;
  final int position;
  final String? createdAt;
  final String? updatedAt;

  const TaskSubtaskItem({
    required this.id,
    required this.taskId,
    required this.title,
    this.isCompleted = false,
    this.position = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory TaskSubtaskItem.fromJson(Map<String, dynamic> json) {
    bool parseBool(dynamic val) {
      if (val is bool) return val;
      if (val is num) return val == 1;
      if (val is String) {
        return val == '1' || val.toLowerCase() == 'true';
      }
      return false;
    }

    return TaskSubtaskItem(
      id: json['id'],
      taskId: json['task_id'],
      title: json['title']?.toString() ?? 'Subtask',
      isCompleted: parseBool(json['is_completed']),
      position: json['position'] is num
          ? (json['position'] as num).toInt()
          : int.tryParse(json['position']?.toString() ?? '0') ?? 0,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  TaskSubtaskItem copyWith({
    String? title,
    bool? isCompleted,
    int? position,
  }) {
    return TaskSubtaskItem(
      id: id,
      taskId: taskId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      position: position ?? this.position,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// Comment item model
class TaskCommentItem {
  final dynamic id;
  final String commentableType;
  final dynamic commentableId;
  final dynamic userId;
  final String body;
  final String? createdAt;
  final String? updatedAt;
  final TaskDetailsUser? user;

  const TaskCommentItem({
    required this.id,
    this.commentableType = 'App\\Models\\Task',
    this.commentableId,
    this.userId,
    required this.body,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory TaskCommentItem.fromJson(Map<String, dynamic> json) {
    return TaskCommentItem(
      id: json['id'],
      commentableType: json['commentable_type']?.toString() ?? '',
      commentableId: json['commentable_id'],
      userId: json['user_id'],
      body: json['body']?.toString() ?? '',
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      user: json['user'] is Map<String, dynamic>
          ? TaskDetailsUser.fromJson(json['user'])
          : null,
    );
  }

  String get formattedTime {
    if (createdAt == null || createdAt!.trim().isEmpty) return '';
    try {
      final dt = DateTime.parse(createdAt!.trim()).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);

      if (diff.inSeconds < 60) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';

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
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final amPm = dt.hour >= 12 ? 'PM' : 'AM';
      final min = dt.minute.toString().padLeft(2, '0');
      return '${months[dt.month - 1]} ${dt.day}, $hour:$min $amPm';
    } catch (_) {
      return createdAt!;
    }
  }

  String get formattedDateTime {
    if (createdAt == null || createdAt!.trim().isEmpty) return '';
    try {
      final dt = DateTime.parse(createdAt!.trim()).toLocal();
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
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final amPm = dt.hour >= 12 ? 'PM' : 'AM';
      final min = dt.minute.toString().padLeft(2, '0');
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year} • $hour:$min $amPm';
    } catch (_) {
      return createdAt!;
    }
  }
}

/// Activity log item model
class TaskActivityLogItem {
  final dynamic id;
  final dynamic userId;
  final dynamic projectId;
  final String action;
  final String subjectType;
  final dynamic subjectId;
  final String description;
  final dynamic metadata;
  final String? createdAt;
  final String? updatedAt;
  final TaskDetailsUser? user;

  const TaskActivityLogItem({
    required this.id,
    this.userId,
    this.projectId,
    required this.action,
    this.subjectType = 'App\\Models\\Task',
    this.subjectId,
    required this.description,
    this.metadata,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory TaskActivityLogItem.fromJson(Map<String, dynamic> json) {
    return TaskActivityLogItem(
      id: json['id'],
      userId: json['user_id'],
      projectId: json['project_id'],
      action: json['action']?.toString() ?? 'action',
      subjectType: json['subject_type']?.toString() ?? '',
      subjectId: json['subject_id'],
      description: json['description']?.toString() ?? '',
      metadata: json['metadata'],
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      user: json['user'] is Map<String, dynamic>
          ? TaskDetailsUser.fromJson(json['user'])
          : null,
    );
  }

  IconData get actionIcon {
    switch (action.toLowerCase()) {
      case 'commented_task':
      case 'commented':
      case 'comment_added':
      case 'added_comment':
      case 'created_comment':
        return Icons.chat_bubble_outline_rounded;
      case 'logged_time':
      case 'time_logged':
        return Icons.schedule_rounded;
      case 'updated_task':
      case 'task_updated':
        return Icons.edit_note_rounded;
      case 'completed_task':
      case 'task_completed':
        return Icons.check_circle_outline_rounded;
      case 'created_task':
      case 'task_created':
        return Icons.add_circle_outline_rounded;
      case 'assigned_task':
      case 'task_assigned':
        return Icons.person_add_alt_1_rounded;
      default:
        return Icons.bolt_rounded;
    }
  }

  Color get actionColor {
    switch (action.toLowerCase()) {
      case 'commented_task':
      case 'commented':
      case 'comment_added':
      case 'added_comment':
      case 'created_comment':
        return const Color(0xFF3B82F6);
      case 'logged_time':
      case 'time_logged':
        return const Color(0xFFF59E0B);
      case 'updated_task':
      case 'task_updated':
        return const Color(0xFF8B5CF6);
      case 'completed_task':
      case 'task_completed':
        return const Color(0xFF10B981);
      case 'created_task':
      case 'task_created':
        return const Color(0xFF06B6D4);
      default:
        return const Color(0xFF64748B);
    }
  }

  String get formattedTime {
    if (createdAt == null || createdAt!.trim().isEmpty) return '';
    try {
      final dt = DateTime.parse(createdAt!.trim()).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);

      if (diff.inSeconds < 60) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';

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
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final amPm = dt.hour >= 12 ? 'PM' : 'AM';
      final min = dt.minute.toString().padLeft(2, '0');
      return '${months[dt.month - 1]} ${dt.day}, $hour:$min $amPm';
    } catch (_) {
      return createdAt!;
    }
  }
}

/// Linked Issue item model
class TaskLinkedIssueItem {
  final dynamic id;
  final String title;
  final String status;
  final String priority;

  const TaskLinkedIssueItem({
    required this.id,
    required this.title,
    this.status = 'open',
    this.priority = 'medium',
  });

  factory TaskLinkedIssueItem.fromJson(Map<String, dynamic> json) {
    return TaskLinkedIssueItem(
      id: json['id'],
      title: json['title']?.toString() ?? 'Issue',
      status: json['status']?.toString() ?? 'open',
      priority: json['priority']?.toString() ?? 'medium',
    );
  }
}

/// Source Message model
class TaskSourceMessageItem {
  final dynamic id;
  final String content;
  final dynamic senderId;
  final String? createdAt;

  const TaskSourceMessageItem({
    required this.id,
    required this.content,
    this.senderId,
    this.createdAt,
  });

  factory TaskSourceMessageItem.fromJson(Map<String, dynamic> json) {
    return TaskSourceMessageItem(
      id: json['id'],
      content: json['content']?.toString() ?? json['message']?.toString() ?? '',
      senderId: json['sender_id'] ?? json['user_id'],
      createdAt: json['created_at']?.toString(),
    );
  }
}

/// Complete Task object inside Task Details
class TaskDetailsItem {
  final dynamic id;
  final dynamic projectId;
  final String title;
  final String? description;
  final String status;
  final String priority;
  final dynamic assignedTo;
  final dynamic createdBy;
  final String? deadline;
  final String? completedAt;
  final double? estimatedHours;
  final double loggedHours;
  final dynamic sourceMessageId;
  final int position;
  final String? createdAt;
  final String? updatedAt;
  final TaskDetailsProject? project;
  final TaskDetailsUser? assignee;
  final TaskDetailsUser? creator;
  final List<TaskSubtaskItem> subtasks;
  final List<dynamic> labels;
  final List<TaskCommentItem> comments;
  final TaskSourceMessageItem? sourceMessage;

  const TaskDetailsItem({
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
    this.sourceMessageId,
    this.position = 0,
    this.createdAt,
    this.updatedAt,
    this.project,
    this.assignee,
    this.creator,
    this.subtasks = const [],
    this.labels = const [],
    this.comments = const [],
    this.sourceMessage,
  });

  factory TaskDetailsItem.fromJson(Map<String, dynamic> json) {
    // Parse subtasks
    final List<TaskSubtaskItem> subtasksList = [];
    if (json['subtasks'] is List) {
      for (final s in json['subtasks']) {
        if (s is Map<String, dynamic>) {
          subtasksList.add(TaskSubtaskItem.fromJson(s));
        }
      }
    }

    // Parse comments
    final List<TaskCommentItem> commentsList = [];
    if (json['comments'] is List) {
      for (final c in json['comments']) {
        if (c is Map<String, dynamic>) {
          commentsList.add(TaskCommentItem.fromJson(c));
        }
      }
    }

    double? parseDouble(dynamic val) {
      if (val == null) return null;
      if (val is num) return val.toDouble();
      if (val is String) return double.tryParse(val);
      return null;
    }

    int parseInt(dynamic val) {
      if (val is num) return val.toInt();
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    return TaskDetailsItem(
      id: json['id'],
      projectId: json['project_id'],
      title: json['title']?.toString() ?? 'Task Details',
      description: json['description']?.toString(),
      status: json['status']?.toString().toLowerCase().trim() ?? 'todo',
      priority: json['priority']?.toString().toLowerCase().trim() ?? 'medium',
      assignedTo: json['assigned_to'],
      createdBy: json['created_by'],
      deadline: json['deadline']?.toString(),
      completedAt: json['completed_at']?.toString(),
      estimatedHours: parseDouble(json['estimated_hours']),
      loggedHours: parseDouble(json['logged_hours']) ?? 0.0,
      sourceMessageId: json['source_message_id'],
      position: parseInt(json['position']),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      project: json['project'] is Map<String, dynamic>
          ? TaskDetailsProject.fromJson(json['project'])
          : null,
      assignee: json['assignee'] is Map<String, dynamic>
          ? TaskDetailsUser.fromJson(json['assignee'])
          : null,
      creator: json['creator'] is Map<String, dynamic>
          ? TaskDetailsUser.fromJson(json['creator'])
          : null,
      subtasks: subtasksList,
      labels: json['labels'] is List ? json['labels'] as List : const [],
      comments: commentsList,
      sourceMessage: json['source_message'] is Map<String, dynamic>
          ? TaskSourceMessageItem.fromJson(json['source_message'])
          : null,
    );
  }

  TaskDetailsItem copyWith({
    String? title,
    String? description,
    String? status,
    String? priority,
    double? estimatedHours,
    double? loggedHours,
    int? position,
    List<TaskSubtaskItem>? subtasks,
    List<TaskCommentItem>? comments,
    String? completedAt,
  }) {
    return TaskDetailsItem(
      id: id,
      projectId: projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      assignedTo: assignedTo,
      createdBy: createdBy,
      deadline: deadline,
      completedAt: completedAt ?? this.completedAt,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      loggedHours: loggedHours ?? this.loggedHours,
      sourceMessageId: sourceMessageId,
      position: position ?? this.position,
      createdAt: createdAt,
      updatedAt: updatedAt,
      project: project,
      assignee: assignee,
      creator: creator,
      subtasks: subtasks ?? this.subtasks,
      labels: labels,
      comments: comments ?? this.comments,
      sourceMessage: sourceMessage,
    );
  }

  bool get isCompleted => status.toLowerCase() == 'completed';

  bool get isOverdue {
    if (isCompleted) return false;
    if (deadline == null || deadline!.trim().isEmpty) return false;
    try {
      final dt = DateTime.parse(deadline!.trim());
      final endOfDay = DateTime(dt.year, dt.month, dt.day, 23, 59, 59);
      return DateTime.now().isAfter(endOfDay);
    } catch (_) {
      return false;
    }
  }

  String get statusDisplay {
    switch (status.toLowerCase()) {
      case 'todo':
        return 'To Do';
      case 'in_progress':
        return 'In Progress';
      case 'review':
        return 'Review';
      case 'testing':
        return 'Testing';
      case 'completed':
        return 'Completed';
      case 'blocked':
        return 'Blocked';
      default:
        return status.replaceAll('_', ' ').toUpperCase();
    }
  }

  String get priorityDisplay {
    switch (priority.toLowerCase()) {
      case 'urgent':
        return 'Urgent';
      case 'high':
        return 'High';
      case 'medium':
        return 'Medium';
      case 'low':
      default:
        return 'Low';
    }
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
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
        return const Color(0xFF64748B);
    }
  }

  Color get priorityColor {
    switch (priority.toLowerCase()) {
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

  String get formattedDeadline {
    if (deadline == null || deadline!.trim().isEmpty) return 'No deadline';
    try {
      final dt = DateTime.parse(deadline!.trim());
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
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return deadline!;
    }
  }

  String get formattedCreatedAt {
    if (createdAt == null || createdAt!.trim().isEmpty) return '';
    try {
      final dt = DateTime.parse(createdAt!.trim());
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
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return createdAt!;
    }
  }

  int get completedSubtasksCount => subtasks.where((s) => s.isCompleted).length;

  double get subtasksProgress =>
      subtasks.isEmpty ? 0.0 : (completedSubtasksCount / subtasks.length);
}

/// Root data object parsed from GET /tasks/{id}
class TaskDetailsData {
  final TaskDetailsItem task;
  final List<TaskLinkedIssueItem> linkedIssues;
  final List<TaskActivityLogItem> activityLogs;

  const TaskDetailsData({
    required this.task,
    this.linkedIssues = const [],
    this.activityLogs = const [],
  });

  factory TaskDetailsData.fromJson(Map<String, dynamic> json) {
    // If wrapped in { "data": { "task": ..., "activity_logs": ... } }
    Map<String, dynamic> root = json;
    if (json.containsKey('data') && json['data'] is Map<String, dynamic>) {
      root = json['data'] as Map<String, dynamic>;
    }

    final taskJson = root['task'] is Map<String, dynamic>
        ? root['task'] as Map<String, dynamic>
        : root;

    final List<TaskLinkedIssueItem> issuesList = [];
    if (root['linked_issues'] is List) {
      for (final item in root['linked_issues']) {
        if (item is Map<String, dynamic>) {
          issuesList.add(TaskLinkedIssueItem.fromJson(item));
        }
      }
    }

    final List<TaskActivityLogItem> logsList = [];
    if (root['activity_logs'] is List) {
      for (final item in root['activity_logs']) {
        if (item is Map<String, dynamic>) {
          logsList.add(TaskActivityLogItem.fromJson(item));
        }
      }
    }

    return TaskDetailsData(
      task: TaskDetailsItem.fromJson(taskJson),
      linkedIssues: issuesList,
      activityLogs: logsList,
    );
  }

  TaskDetailsData copyWith({
    TaskDetailsItem? task,
    List<TaskLinkedIssueItem>? linkedIssues,
    List<TaskActivityLogItem>? activityLogs,
  }) {
    return TaskDetailsData(
      task: task ?? this.task,
      linkedIssues: linkedIssues ?? this.linkedIssues,
      activityLogs: activityLogs ?? this.activityLogs,
    );
  }
}
