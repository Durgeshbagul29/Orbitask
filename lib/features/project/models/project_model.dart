import 'package:flutter/material.dart';

/// Project Pivot metadata returned from the API
class ProjectPivot {
  final int? userId;
  final int? projectId;
  final String role;
  final String? createdAt;
  final String? updatedAt;

  const ProjectPivot({
    this.userId,
    this.projectId,
    this.role = 'member',
    this.createdAt,
    this.updatedAt,
  });

  factory ProjectPivot.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProjectPivot();
    return ProjectPivot(
      userId: json['user_id'] is int
          ? json['user_id']
          : int.tryParse(json['user_id']?.toString() ?? ''),
      projectId: json['project_id'] is int
          ? json['project_id']
          : int.tryParse(json['project_id']?.toString() ?? ''),
      role: json['role']?.toString() ?? 'member',
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'project_id': projectId,
        'role': role,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}

/// Core Project Model synchronized with OrbiTask API
class ProjectModel {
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
  final int membersCount;
  final int tasksCount;
  final int messagesCount;
  final int issuesCount;
  final ProjectPivot? pivot;

  const ProjectModel({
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
    this.membersCount = 0,
    this.tasksCount = 0,
    this.messagesCount = 0,
    this.issuesCount = 0,
    this.pivot,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    final map = (json['project'] is Map<String, dynamic>)
        ? json['project'] as Map<String, dynamic>
        : json;

    final rawId =
        map['id'] ?? map['project_id'] ?? map['projectId'] ?? map['_id'];
    int parsedId = 0;
    if (rawId is int) {
      parsedId = rawId;
    } else if (rawId != null) {
      parsedId = int.tryParse(rawId.toString()) ?? 0;
    }

    return ProjectModel(
      id: parsedId,
      name: map['name']?.toString() ?? 'Untitled Project',
      description: map['description']?.toString() ?? '',
      status: map['status']?.toString().toLowerCase() ?? 'active',
      progress: map['progress'] is int
          ? map['progress']
          : int.tryParse(map['progress']?.toString() ?? '0') ?? 0,
      deadline: map['deadline']?.toString(),
      colorHex: map['color']?.toString() ?? '#209D77',
      createdBy: map['created_by'] is int
          ? map['created_by']
          : int.tryParse(map['created_by']?.toString() ?? ''),
      createdAt: map['created_at']?.toString(),
      updatedAt: map['updated_at']?.toString(),
      membersCount: map['members_count'] is int
          ? map['members_count']
          : int.tryParse(map['members_count']?.toString() ?? '0') ?? 0,
      tasksCount: map['tasks_count'] is int
          ? map['tasks_count']
          : int.tryParse(map['tasks_count']?.toString() ?? '0') ?? 0,
      messagesCount: map['messages_count'] is int
          ? map['messages_count']
          : int.tryParse(map['messages_count']?.toString() ?? '0') ?? 0,
      issuesCount: map['issues_count'] is int
          ? map['issues_count']
          : int.tryParse(map['issues_count']?.toString() ?? '0') ?? 0,
      pivot: map['pivot'] is Map<String, dynamic>
          ? ProjectPivot.fromJson(map['pivot'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'status': status,
        'progress': progress,
        'deadline': deadline,
        'color': colorHex,
        'created_by': createdBy,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'members_count': membersCount,
        'tasks_count': tasksCount,
        'messages_count': messagesCount,
        'issues_count': issuesCount,
        'pivot': pivot?.toJson(),
      };

  /// Creates a copy of this ProjectModel with optional updated fields
  ProjectModel copyWith({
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
    int? membersCount,
    int? tasksCount,
    int? messagesCount,
    int? issuesCount,
    ProjectPivot? pivot,
  }) {
    return ProjectModel(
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
      membersCount: membersCount ?? this.membersCount,
      tasksCount: tasksCount ?? this.tasksCount,
      messagesCount: messagesCount ?? this.messagesCount,
      issuesCount: issuesCount ?? this.issuesCount,
      pivot: pivot ?? this.pivot,
    );
  }

  /// Parses the hex color into a Flutter Color with fallback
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

  /// Extracts two-letter initials from the project name
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty
        ? name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase()
        : 'PR';
  }

  /// Returns user's role in this project (e.g., owner, member)
  String get role => pivot?.role ?? 'member';

  /// User-friendly formatted deadline string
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

  /// Days remaining until the deadline
  int? get daysRemaining {
    if (deadline == null || deadline!.trim().isEmpty) return null;
    try {
      final dt = DateTime.parse(deadline!);
      final diff = dt.difference(DateTime.now()).inDays;
      return diff;
    } catch (_) {
      return null;
    }
  }
}

/// Project API List Response Wrapper
class ProjectListResponse {
  final bool success;
  final String message;
  final List<ProjectModel> data;

  const ProjectListResponse({
    this.success = false,
    this.message = '',
    this.data = const [],
  });

  factory ProjectListResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    List<ProjectModel> projects = [];
    if (rawList is List) {
      projects = rawList
          .whereType<Map<String, dynamic>>()
          .map((item) => ProjectModel.fromJson(item))
          .toList();
    }

    return ProjectListResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: projects,
    );
  }
}
