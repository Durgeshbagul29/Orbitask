import 'package:flutter/material.dart';

/// Project summary attached to calendar event
class CalendarProject {
  final int id;
  final String name;
  final String colorHex;

  const CalendarProject({
    required this.id,
    required this.name,
    this.colorHex = '#209D77',
  });

  factory CalendarProject.fromJson(Map<String, dynamic> json) {
    return CalendarProject(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? 'Project',
      colorHex: json['color']?.toString() ??
          json['color_hex']?.toString() ??
          '#209D77',
    );
  }

  Color get parsedColor {
    try {
      final clean = colorHex.replaceAll('#', '').trim();
      if (clean.length == 6) {
        return Color(int.parse('0xFF$clean'));
      }
      return const Color(0xFF209D77);
    } catch (_) {
      return const Color(0xFF209D77);
    }
  }
}

/// Assignee summary attached to calendar event
class CalendarAssignee {
  final int id;
  final String name;
  final String? username;
  final String? avatarUrl;
  final String? avatarPath;
  final String? avatarColor;
  final String? initials;

  const CalendarAssignee({
    required this.id,
    required this.name,
    this.username,
    this.avatarUrl,
    this.avatarPath,
    this.avatarColor,
    this.initials,
  });

  factory CalendarAssignee.fromJson(Map<String, dynamic> json) {
    return CalendarAssignee(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? 'User',
      username: json['username']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      avatarPath: json['avatar_path']?.toString(),
      avatarColor: json['avatar_color']?.toString(),
      initials: json['initials']?.toString() ??
          (json['name'] != null && json['name'].toString().isNotEmpty
              ? json['name'].toString().substring(0, 1).toUpperCase()
              : 'U'),
    );
  }

  Color get parsedAvatarColor {
    try {
      if (avatarColor != null && avatarColor!.isNotEmpty) {
        final clean = avatarColor!.replaceAll('#', '').trim();
        if (clean.length == 6) {
          return Color(int.parse('0xFF$clean'));
        }
      }
    } catch (_) {}
    return const Color(0xFF6D5BD0);
  }
}

/// Core Calendar Event Model mapping OrbiTask API
class CalendarEventModel {
  final dynamic id; // int or String (e.g. "task-12")
  final String title;
  final String
      type; // 'meeting', 'task', 'task_deadline', 'release', 'milestone', 'other'
  final String eventDate; // e.g. "2026-09-30" or ISO
  final String? eventTime; // e.g. "15:00" or ISO or null
  final String priority; // 'low', 'normal', 'medium', 'high', 'urgent'
  final String? notes; // description or notes
  final CalendarProject? project;
  final CalendarAssignee? assignee;
  final bool isTask;
  final int? taskId;
  final String? status; // task status when isTask is true

  const CalendarEventModel({
    required this.id,
    required this.title,
    required this.type,
    required this.eventDate,
    this.eventTime,
    this.priority = 'normal',
    this.notes,
    this.project,
    this.assignee,
    this.isTask = false,
    this.taskId,
    this.status,
  });

  factory CalendarEventModel.fromJson(Map<String, dynamic> json) {
    return CalendarEventModel(
      id: json['id'] ?? 0,
      title: json['title']?.toString() ?? 'Untitled Event',
      type: json['type']?.toString().toLowerCase() ?? 'task',
      eventDate: json['event_date']?.toString() ?? '',
      eventTime: json['event_time']?.toString(),
      priority: json['priority']?.toString().toLowerCase() ?? 'normal',
      notes: json['notes']?.toString() ?? json['description']?.toString(),
      project: json['project'] is Map<String, dynamic>
          ? CalendarProject.fromJson(json['project'] as Map<String, dynamic>)
          : null,
      assignee: json['assignee'] is Map<String, dynamic>
          ? CalendarAssignee.fromJson(json['assignee'] as Map<String, dynamic>)
          : null,
      isTask: json['is_task'] == true ||
          (json['id'] != null && json['id'].toString().startsWith('task-')),
      taskId: json['task_id'] is int
          ? json['task_id']
          : int.tryParse(json['task_id']?.toString() ?? ''),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'type': type,
        'event_date': eventDate,
        'event_time': eventTime,
        'priority': priority,
        'notes': notes,
        'is_task': isTask,
        if (taskId != null) 'task_id': taskId,
        if (status != null) 'status': status,
      };

  /// Parses date into a pure [DateTime] normalized to midnight
  DateTime get date {
    try {
      if (eventDate.isNotEmpty) {
        final parsed = DateTime.parse(eventDate);
        return DateTime(parsed.year, parsed.month, parsed.day);
      }
    } catch (_) {}
    return DateTime(1970);
  }

  /// Formatted date string (e.g. "Sep 30, 2026")
  String get formattedDate {
    final d = date;
    if (d.year == 1970) return eventDate;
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
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  /// Formatted time string (e.g. "11:30 AM" or "3:00 PM")
  String get formattedTime {
    if (eventTime == null || eventTime!.isEmpty) return '';

    // If it's a simple HH:mm string (e.g. "15:00")
    if (eventTime!.contains(':') && !eventTime!.contains('T')) {
      final parts = eventTime!.split(':');
      if (parts.length >= 2) {
        final hour = int.tryParse(parts[0]) ?? 0;
        final minute = int.tryParse(parts[1]) ?? 0;
        final period = hour >= 12 ? 'PM' : 'AM';
        final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
        final displayMinute = minute.toString().padLeft(2, '0');
        return '$displayHour:$displayMinute $period';
      }
    }

    // If it's an ISO timestamp (e.g. "2026-10-03T12:00:00.000000Z")
    try {
      final dt = DateTime.parse(eventTime!).toLocal();
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      final displayHour =
          dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
      final displayMinute = dt.minute.toString().padLeft(2, '0');
      return '$displayHour:$displayMinute $period';
    } catch (_) {
      return eventTime!;
    }
  }

  /// Event Type Color
  Color get typeColor {
    switch (type) {
      case 'meeting':
        return const Color(0xFF3B82F6); // Blue
      case 'task':
        return const Color(0xFF10B981); // Emerald
      case 'task_deadline':
        return const Color(0xFFF59E0B); // Amber
      case 'release':
      case 'milestone':
        return const Color(0xFF8B5CF6); // Purple
      default:
        return const Color(0xFF6B7280); // Gray
    }
  }

  /// Event Type Icon
  IconData get typeIcon {
    switch (type) {
      case 'meeting':
        return Icons.videocam_rounded;
      case 'task':
        return Icons.check_circle_outline_rounded;
      case 'task_deadline':
        return Icons.alarm_rounded;
      case 'release':
        return Icons.rocket_launch_rounded;
      case 'milestone':
        return Icons.flag_rounded;
      default:
        return Icons.event_rounded;
    }
  }

  /// Event Type Display Label
  String get typeLabel {
    switch (type) {
      case 'meeting':
        return 'Meeting';
      case 'task':
        return 'Task';
      case 'task_deadline':
        return 'Task Deadline';
      case 'release':
        return 'Release';
      case 'milestone':
        return 'Milestone';
      default:
        return type.isEmpty
            ? 'Event'
            : '${type[0].toUpperCase()}${type.substring(1)}';
    }
  }

  /// Priority Color
  Color get priorityColor {
    switch (priority) {
      case 'urgent':
        return const Color(0xFFEF4444);
      case 'high':
        return const Color(0xFFF97316);
      case 'medium':
        return const Color(0xFFEAB308);
      case 'low':
        return const Color(0xFF3B82F6);
      case 'normal':
      default:
        return const Color(0xFF10B981);
    }
  }
}

/// Response wrapper for calendar endpoints
class CalendarListResponse {
  final bool success;
  final String message;
  final List<CalendarEventModel> data;

  const CalendarListResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory CalendarListResponse.fromJson(Map<String, dynamic> json) {
    final list = json['data'] is List ? json['data'] as List : [];
    return CalendarListResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: list
          .whereType<Map<String, dynamic>>()
          .map((m) => CalendarEventModel.fromJson(m))
          .toList(),
    );
  }
}
