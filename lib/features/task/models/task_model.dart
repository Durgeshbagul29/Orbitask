import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Assignee model for Task
class TaskAssignee {
  final dynamic id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String? avatarColor;
  final String initials;

  const TaskAssignee({
    required this.id,
    required this.name,
    this.email = '',
    this.avatarUrl,
    this.avatarColor,
    this.initials = '',
  });

  factory TaskAssignee.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const TaskAssignee(id: 0, name: 'Unassigned', initials: 'UN');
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

    return TaskAssignee(
      id: json['id'],
      name: rawName,
      email: json['email']?.toString() ?? '',
      avatarUrl: json['avatar_url']?.toString() ?? json['avatar']?.toString(),
      avatarColor: json['avatar_color']?.toString(),
      initials: inits,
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

/// Project summary attached to a task
class TaskProjectSummary {
  final dynamic id;
  final String name;
  final String? colorHex;

  const TaskProjectSummary({
    required this.id,
    required this.name,
    this.colorHex,
  });

  factory TaskProjectSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const TaskProjectSummary(id: 0, name: 'General Project');
    }
    return TaskProjectSummary(
      id: json['id'],
      name: json['name']?.toString() ?? 'Project',
      colorHex: json['color']?.toString() ?? json['color_hex']?.toString(),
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
}

/// Task item model representing tasks from GET /tasks & GET /tasks/mine
class TaskModel {
  final dynamic id;
  final dynamic projectId;
  final String title;
  final String? description;
  final String
      status; // 'todo', 'in_progress', 'review', 'testing', 'completed', 'blocked'
  final String priority; // 'low', 'medium', 'high', 'urgent'
  final dynamic assignedTo;
  final dynamic createdBy;
  final String? deadline;
  final String? completedAt;
  final int progress;
  final double loggedHours;
  final double? estimatedHours;
  final int position;
  final TaskAssignee? assignee;
  final List<TaskAssignee> assignees;
  final TaskAssignee? creator;
  final TaskProjectSummary? project;
  final String? createdAt;
  final String? updatedAt;

  const TaskModel({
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
    this.progress = 0,
    this.loggedHours = 0.0,
    this.estimatedHours,
    this.position = 0,
    this.assignee,
    this.assignees = const [],
    this.creator,
    this.project,
    this.createdAt,
    this.updatedAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    // Parse assignees list or single assignee
    final List<TaskAssignee> assigneeList = [];
    if (json['assignees'] is List) {
      for (final a in json['assignees']) {
        if (a is Map<String, dynamic>) {
          assigneeList.add(TaskAssignee.fromJson(a));
        }
      }
    }

    TaskAssignee? primaryAssignee;
    if (json['assignee'] is Map<String, dynamic>) {
      primaryAssignee = TaskAssignee.fromJson(json['assignee']);
    } else if (assigneeList.isNotEmpty) {
      primaryAssignee = assigneeList.first;
    }

    // Parse project
    TaskProjectSummary? projectSummary;
    if (json['project'] is Map<String, dynamic>) {
      projectSummary = TaskProjectSummary.fromJson(json['project']);
    } else if (json['project_name'] != null) {
      projectSummary = TaskProjectSummary(
        id: json['project_id'],
        name: json['project_name'].toString(),
        colorHex: json['project_color']?.toString(),
      );
    }

    // Normalizing status string
    String rawStatus =
        json['status']?.toString().toLowerCase().trim() ?? 'todo';
    if (rawStatus == 'to do' || rawStatus == 'to_do') rawStatus = 'todo';
    if (rawStatus == 'in progress') rawStatus = 'in_progress';

    // Normalizing priority string
    String rawPriority =
        json['priority']?.toString().toLowerCase().trim() ?? 'medium';

    // Progress computation
    int parsedProgress = 0;
    if (json['progress'] != null) {
      parsedProgress = int.tryParse(json['progress'].toString()) ?? 0;
    } else if (rawStatus == 'completed') {
      parsedProgress = 100;
    }

    double parseDouble(dynamic val) {
      if (val is num) return val.toDouble();
      if (val is String) return double.tryParse(val) ?? 0.0;
      return 0.0;
    }

    int parseInt(dynamic val) {
      if (val is num) return val.toInt();
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    return TaskModel(
      id: json['id'],
      projectId: json['project_id'],
      title: json['title']?.toString() ?? 'Untitled Task',
      description: json['description']?.toString(),
      status: rawStatus,
      priority: rawPriority,
      assignedTo: json['assigned_to'],
      createdBy: json['created_by'],
      deadline: json['deadline']?.toString(),
      completedAt: json['completed_at']?.toString(),
      progress: parsedProgress,
      loggedHours: parseDouble(json['logged_hours']),
      estimatedHours: json['estimated_hours'] != null
          ? parseDouble(json['estimated_hours'])
          : null,
      position: parseInt(json['position']),
      assignee: primaryAssignee,
      assignees: assigneeList.isNotEmpty
          ? assigneeList
          : (primaryAssignee != null ? [primaryAssignee] : const []),
      creator: json['creator'] is Map<String, dynamic>
          ? TaskAssignee.fromJson(json['creator'])
          : null,
      project: projectSummary,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  TaskModel copyWith({
    String? status,
    String? priority,
    int? progress,
    String? deadline,
    TaskAssignee? creator,
  }) {
    return TaskModel(
      id: id,
      projectId: projectId,
      title: title,
      description: description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      assignedTo: assignedTo,
      createdBy: createdBy,
      deadline: deadline ?? this.deadline,
      completedAt: completedAt,
      progress: progress ?? this.progress,
      loggedHours: loggedHours,
      estimatedHours: estimatedHours,
      position: position,
      assignee: assignee,
      assignees: assignees,
      creator: creator ?? this.creator,
      project: project,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Whether the task is completed
  bool get isCompleted => status.toLowerCase() == 'completed';

  /// Whether the task deadline is overdue
  bool get isOverdue {
    if (isCompleted) return false;
    if (deadline == null || deadline!.trim().isEmpty) return false;
    try {
      final dt = DateTime.parse(deadline!.trim());
      // End of deadline date
      final endOfDeadline = DateTime(dt.year, dt.month, dt.day, 23, 59, 59);
      return DateTime.now().isAfter(endOfDeadline);
    } catch (_) {
      return false;
    }
  }

  /// User-friendly label for Status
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

  /// User-friendly label for Priority
  String get priorityDisplay {
    switch (priority.toLowerCase()) {
      case 'low':
        return 'Low';
      case 'medium':
        return 'Medium';
      case 'high':
        return 'High';
      case 'urgent':
        return 'Urgent';
      default:
        return priority.substring(0, 1).toUpperCase() + priority.substring(1);
    }
  }

  /// Theme colors for status
  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF10B981); // Emerald
      case 'in_progress':
        return const Color(0xFF3B82F6); // Blue
      case 'review':
        return const Color(0xFF8B5CF6); // Violet
      case 'testing':
        return const Color(0xFF06B6D4); // Cyan
      case 'blocked':
        return const Color(0xFFEF4444); // Red
      case 'todo':
      default:
        return const Color(0xFF64748B); // Slate
    }
  }

  /// Theme colors for priority
  Color get priorityColor {
    switch (priority.toLowerCase()) {
      case 'urgent':
        return const Color(0xFFEF4444); // Crimson
      case 'high':
        return const Color(0xFFF97316); // Orange
      case 'medium':
        return const Color(0xFFF59E0B); // Amber
      case 'low':
      default:
        return const Color(0xFF10B981); // Green
    }
  }

  /// Formatted deadline e.g. "Oct 15, 2026" or "Today" or "Yesterday"
  String get formattedDeadline {
    if (deadline == null || deadline!.trim().isEmpty) return 'No deadline';
    try {
      final dt = DateTime.parse(deadline!.trim());
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final taskDate = DateTime(dt.year, dt.month, dt.day);

      final diffDays = taskDate.difference(today).inDays;
      if (diffDays == 0) return 'Today';
      if (diffDays == 1) return 'Tomorrow';
      if (diffDays == -1) return 'Yesterday';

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

  /// Clean project display name with fallbacks
  String get projectName {
    if (project != null && project!.name.isNotEmpty) {
      return project!.name;
    }
    if (projectId != null) {
      return 'Project #$projectId';
    }
    return 'General Project';
  }

  /// Project display color
  Color get projectColor {
    if (project != null) {
      return project!.color;
    }
    return colorForName(projectName);
  }
}

/// Response wrapper for task listing APIs
class TaskListResponse {
  final bool success;
  final String message;
  final List<TaskModel> data;

  const TaskListResponse({
    this.success = false,
    this.message = '',
    this.data = const [],
  });

  factory TaskListResponse.fromJson(Map<String, dynamic> json) {
    dynamic rawList = json['data'];

    // If data is a Map, check for 'tasks' or 'data' (e.g. { "data": { "tasks": [...] } })
    if (rawList is Map<String, dynamic>) {
      if (rawList.containsKey('tasks') && rawList['tasks'] is List) {
        rawList = rawList['tasks'];
      } else if (rawList.containsKey('data') && rawList['data'] is List) {
        rawList = rawList['data'];
      }
    } else if (json.containsKey('tasks') && json['tasks'] is List) {
      rawList = json['tasks'];
    }

    final tasks = <TaskModel>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          try {
            tasks.add(TaskModel.fromJson(item));
          } catch (e) {
            debugPrint('⚠️ [TaskListResponse] Error parsing TaskModel: $e');
          }
        }
      }
    }

    return TaskListResponse(
      success: json['success'] == true || tasks.isNotEmpty,
      message: json['message']?.toString() ?? '',
      data: tasks,
    );
  }
}
