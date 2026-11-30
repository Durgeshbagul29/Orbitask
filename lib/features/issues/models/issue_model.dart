import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// User representation in Issue reporter or assignee
class IssueUser {
  final int id;
  final String name;
  final String username;
  final String email;
  final String? role;
  final String? title;
  final String? phone;
  final String? avatarColor;
  final String? avatarPath;
  final String? status;
  final String? avatarUrl;
  final String initials;

  const IssueUser({
    required this.id,
    required this.name,
    this.username = '',
    this.email = '',
    this.role,
    this.title,
    this.phone,
    this.avatarColor,
    this.avatarPath,
    this.status,
    this.avatarUrl,
    this.initials = '',
  });

  factory IssueUser.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const IssueUser(id: 0, name: 'Unassigned', initials: 'UN');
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

    return IssueUser(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: rawName,
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString(),
      title: json['title']?.toString(),
      phone: json['phone']?.toString(),
      avatarColor: json['avatar_color']?.toString(),
      avatarPath: json['avatar_path']?.toString(),
      status: json['status']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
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

/// Project summary attached to an Issue
class IssueProject {
  final int id;
  final String name;
  final String? description;
  final String? status;
  final int progress;
  final DateTime? deadline;
  final String? colorHex;

  const IssueProject({
    required this.id,
    required this.name,
    this.description,
    this.status,
    this.progress = 0,
    this.deadline,
    this.colorHex,
  });

  factory IssueProject.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const IssueProject(id: 0, name: 'Project');
    }

    DateTime? dl;
    if (json['deadline'] != null) {
      dl = DateTime.tryParse(json['deadline'].toString());
    }

    return IssueProject(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Project',
      description: json['description']?.toString(),
      status: json['status']?.toString(),
      progress: json['progress'] is int
          ? json['progress']
          : int.tryParse(json['progress']?.toString() ?? '0') ?? 0,
      deadline: dl,
      colorHex: json['color']?.toString(),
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

/// Issue Pipeline model containing status counts
class IssuePipeline {
  final int open;
  final int triaging;
  final int inProgress;
  final int resolved;
  final int closed;

  const IssuePipeline({
    this.open = 0,
    this.triaging = 0,
    this.inProgress = 0,
    this.resolved = 0,
    this.closed = 0,
  });

  factory IssuePipeline.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const IssuePipeline();
    }
    return IssuePipeline(
      open: json['open'] is int
          ? json['open']
          : int.tryParse(json['open']?.toString() ?? '0') ?? 0,
      triaging: json['triaging'] is int
          ? json['triaging']
          : int.tryParse(json['triaging']?.toString() ?? '0') ?? 0,
      inProgress: json['in_progress'] is int
          ? json['in_progress']
          : int.tryParse(json['in_progress']?.toString() ?? '0') ?? 0,
      resolved: json['resolved'] is int
          ? json['resolved']
          : int.tryParse(json['resolved']?.toString() ?? '0') ?? 0,
      closed: json['closed'] is int
          ? json['closed']
          : int.tryParse(json['closed']?.toString() ?? '0') ?? 0,
    );
  }

  int get total => open + triaging + inProgress + resolved + closed;
}

/// Issue KPIs model containing key analytics
class IssueKpis {
  final int total;
  final int critical;
  final int assignedToMe;
  final int unassigned;
  final num resolutionRate;

  const IssueKpis({
    this.total = 0,
    this.critical = 0,
    this.assignedToMe = 0,
    this.unassigned = 0,
    this.resolutionRate = 0,
  });

  factory IssueKpis.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const IssueKpis();
    }
    return IssueKpis(
      total: json['total'] is int
          ? json['total']
          : int.tryParse(json['total']?.toString() ?? '0') ?? 0,
      critical: json['critical'] is int
          ? json['critical']
          : int.tryParse(json['critical']?.toString() ?? '0') ?? 0,
      assignedToMe: json['assigned_to_me'] is int
          ? json['assigned_to_me']
          : int.tryParse(json['assigned_to_me']?.toString() ?? '0') ?? 0,
      unassigned: json['unassigned'] is int
          ? json['unassigned']
          : int.tryParse(json['unassigned']?.toString() ?? '0') ?? 0,
      resolutionRate: json['resolution_rate'] is num
          ? json['resolution_rate']
          : num.tryParse(json['resolution_rate']?.toString() ?? '0') ?? 0,
    );
  }
}

/// Complete Issue item model
class IssueModel {
  final int id;
  final int projectId;
  final String title;
  final String description;
  final String priority;
  final String status;
  final int? assignedTo;
  final int? reportedBy;
  final int? linkedTaskId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final IssueUser? assignee;
  final IssueUser? reporter;
  final IssueProject? project;
  final String? stepsToReproduce;
  final String? environment;
  final dynamic linkedTask;
  final List<dynamic> labels;

  const IssueModel({
    required this.id,
    required this.projectId,
    required this.title,
    this.description = '',
    this.priority = 'medium',
    this.status = 'open',
    this.assignedTo,
    this.reportedBy,
    this.linkedTaskId,
    this.createdAt,
    this.updatedAt,
    this.assignee,
    this.reporter,
    this.project,
    this.stepsToReproduce,
    this.environment,
    this.linkedTask,
    this.labels = const [],
  });

  factory IssueModel.fromJson(Map<String, dynamic> json) {
    DateTime? created;
    if (json['created_at'] != null) {
      created = DateTime.tryParse(json['created_at'].toString());
    }

    DateTime? updated;
    if (json['updated_at'] != null) {
      updated = DateTime.tryParse(json['updated_at'].toString());
    }

    return IssueModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      projectId: json['project_id'] is int
          ? json['project_id']
          : int.tryParse(json['project_id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? 'Untitled Issue',
      description: json['description']?.toString() ?? '',
      priority: json['priority']?.toString().toLowerCase().trim() ?? 'medium',
      status: json['status']?.toString().toLowerCase().trim() ?? 'open',
      assignedTo: json['assigned_to'] != null
          ? (json['assigned_to'] is int
              ? json['assigned_to']
              : int.tryParse(json['assigned_to'].toString()))
          : null,
      reportedBy: json['reported_by'] != null
          ? (json['reported_by'] is int
              ? json['reported_by']
              : int.tryParse(json['reported_by'].toString()))
          : null,
      linkedTaskId: json['linked_task_id'] != null
          ? (json['linked_task_id'] is int
              ? json['linked_task_id']
              : int.tryParse(json['linked_task_id'].toString()))
          : null,
      createdAt: created,
      updatedAt: updated,
      assignee: json['assignee'] != null
          ? IssueUser.fromJson(json['assignee'])
          : null,
      reporter: json['reporter'] != null
          ? IssueUser.fromJson(json['reporter'])
          : null,
      project: json['project'] != null
          ? IssueProject.fromJson(json['project'])
          : null,
      stepsToReproduce: json['steps_to_reproduce']?.toString(),
      environment: json['environment']?.toString(),
      linkedTask: json['linked_task'],
      labels: json['labels'] is List ? json['labels'] : const [],
    );
  }

  bool get isAssigned => assignee != null && assignee!.id > 0;

  Color get priorityColor {
    switch (priority.toLowerCase()) {
      case 'critical':
        return const Color(0xFFEF4444); // red
      case 'high':
        return const Color(0xFFF97316); // orange
      case 'medium':
        return const Color(0xFFF59E0B); // amber
      case 'low':
      default:
        return const Color(0xFF3B82F6); // blue
    }
  }

  String get priorityLabel {
    switch (priority.toLowerCase()) {
      case 'critical':
        return 'Critical';
      case 'high':
        return 'High';
      case 'medium':
        return 'Medium';
      case 'low':
        return 'Low';
      default:
        return priority.isNotEmpty
            ? '${priority[0].toUpperCase()}${priority.substring(1)}'
            : 'Medium';
    }
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'open':
        return const Color(0xFF3B82F6); // blue
      case 'triaging':
      case 'triage':
        return const Color(0xFF8B5CF6); // purple
      case 'in_progress':
      case 'inprogress':
        return const Color(0xFFF59E0B); // amber
      case 'resolved':
        return const Color(0xFF10B981); // emerald
      case 'closed':
        return const Color(0xFF6B7280); // gray
      default:
        return const Color(0xFF6B7280);
    }
  }

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'open':
        return 'Open';
      case 'triaging':
      case 'triage':
        return 'Triaging';
      case 'in_progress':
      case 'inprogress':
        return 'In Progress';
      case 'resolved':
        return 'Resolved';
      case 'closed':
        return 'Closed';
      default:
        return status.isNotEmpty
            ? '${status[0].toUpperCase()}${status.substring(1)}'
            : 'Open';
    }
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

  IssueModel copyWith({
    int? id,
    int? projectId,
    String? title,
    String? description,
    String? priority,
    String? status,
    int? assignedTo,
    int? reportedBy,
    int? linkedTaskId,
    DateTime? createdAt,
    DateTime? updatedAt,
    IssueUser? assignee,
    IssueUser? reporter,
    IssueProject? project,
    String? stepsToReproduce,
    String? environment,
    dynamic linkedTask,
    List<dynamic>? labels,
  }) {
    return IssueModel(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assignedTo: assignedTo ?? this.assignedTo,
      reportedBy: reportedBy ?? this.reportedBy,
      linkedTaskId: linkedTaskId ?? this.linkedTaskId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      assignee: assignee ?? this.assignee,
      reporter: reporter ?? this.reporter,
      project: project ?? this.project,
      stepsToReproduce: stepsToReproduce ?? this.stepsToReproduce,
      environment: environment ?? this.environment,
      linkedTask: linkedTask ?? this.linkedTask,
      labels: labels ?? this.labels,
    );
  }
}

/// Response payload from GET /issues
class IssuesResponseData {
  final List<IssueModel> issues;
  final IssuePipeline pipeline;
  final IssueKpis kpis;

  const IssuesResponseData({
    required this.issues,
    required this.pipeline,
    required this.kpis,
  });

  factory IssuesResponseData.fromJson(Map<String, dynamic>? data) {
    if (data == null) {
      return const IssuesResponseData(
        issues: [],
        pipeline: IssuePipeline(),
        kpis: IssueKpis(),
      );
    }

    final rawIssues = data['issues'];
    final List<IssueModel> parsedIssues = [];
    if (rawIssues is List) {
      for (final item in rawIssues) {
        if (item is Map<String, dynamic>) {
          parsedIssues.add(IssueModel.fromJson(item));
        }
      }
    }

    final parsedPipeline = IssuePipeline.fromJson(
      data['pipeline'] is Map<String, dynamic> ? data['pipeline'] : null,
    );

    final parsedKpis = IssueKpis.fromJson(
      data['kpis'] is Map<String, dynamic> ? data['kpis'] : null,
    );

    return IssuesResponseData(
      issues: parsedIssues,
      pipeline: parsedPipeline,
      kpis: parsedKpis,
    );
  }
}
