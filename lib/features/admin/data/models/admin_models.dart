import 'package:sarachat/shared/models/user.dart';

/// Comprehensive Admin User model matching GET /admin/users API payload
class AdminUser {
  final String id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final UserRole role;
  final String title;
  final bool isActive;
  final Set<String> permissions;
  final DateTime createdAt;
  final String lastActive;
  final int projectsCount;
  final String? avatarColor;
  final String? rawInitials;

  const AdminUser({
    required this.id,
    required this.name,
    this.username = '',
    required this.email,
    required this.phone,
    required this.role,
    required this.title,
    this.isActive = true,
    this.permissions = const {},
    required this.createdAt,
    this.lastActive = 'Just now',
    this.projectsCount = 0,
    this.avatarColor,
    this.rawInitials,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    final roleStr = json['role']?.toString().toLowerCase() ?? 'employee';
    UserRole userRole = UserRole.employee;
    if (roleStr == 'admin') userRole = UserRole.admin;
    if (roleStr == 'manager') userRole = UserRole.manager;

    final pCount = json['projects_count'] is int
        ? json['projects_count'] as int
        : int.tryParse(json['projects_count']?.toString() ?? '0') ?? 0;

    final lastSeen = json['last_seen_at']?.toString();

    return AdminUser(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown User',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: userRole,
      title: json['title']?.toString() ?? 'Team Member',
      isActive: json['status']?.toString().toLowerCase() != 'inactive',
      permissions: const {},
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      lastActive:
          lastSeen != null && lastSeen.isNotEmpty ? 'Active' : 'Offline',
      projectsCount: pCount,
      avatarColor: json['avatar_color']?.toString(),
      rawInitials: json['initials']?.toString(),
    );
  }

  String get initials {
    if (rawInitials != null && rawInitials!.trim().isNotEmpty) {
      return rawInitials!.trim().toUpperCase();
    }
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  AppUser toAppUser() {
    return AppUser(
      id: id,
      name: name,
      role: role,
      title: title,
      email: email,
      phone: phone,
    );
  }

  AdminUser copyWith({
    String? id,
    String? name,
    String? username,
    String? email,
    String? phone,
    UserRole? role,
    String? title,
    bool? isActive,
    Set<String>? permissions,
    DateTime? createdAt,
    String? lastActive,
    int? projectsCount,
    String? avatarColor,
    String? rawInitials,
  }) {
    return AdminUser(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      title: title ?? this.title,
      isActive: isActive ?? this.isActive,
      permissions: permissions ?? this.permissions,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      projectsCount: projectsCount ?? this.projectsCount,
      avatarColor: avatarColor ?? this.avatarColor,
      rawInitials: rawInitials ?? this.rawInitials,
    );
  }
}

/// Admin Permission model
class AdminPermission {
  final String id;
  final String name;
  final String code;
  final String module;
  final String action;
  final String description;
  final bool isSystem;
  final List<UserRole> defaultRoles;

  const AdminPermission({
    required this.id,
    required this.name,
    required this.code,
    required this.module,
    required this.action,
    required this.description,
    this.isSystem = false,
    this.defaultRoles = const [UserRole.admin],
  });

  AdminPermission copyWith({
    String? id,
    String? name,
    String? code,
    String? module,
    String? action,
    String? description,
    bool? isSystem,
    List<UserRole>? defaultRoles,
  }) {
    return AdminPermission(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      module: module ?? this.module,
      action: action ?? this.action,
      description: description ?? this.description,
      isSystem: isSystem ?? this.isSystem,
      defaultRoles: defaultRoles ?? this.defaultRoles,
    );
  }
}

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

/// Comprehensive Admin System Analytics & KPIs
class AdminAnalytics {
  final int totalUsers;
  final int totalProjects;
  final int totalTasks;
  final int completedTasks;
  final int totalMessages;
  final int totalFiles;
  final double totalHours;
  final int openIssues;

  const AdminAnalytics({
    this.totalUsers = 0,
    this.totalProjects = 0,
    this.totalTasks = 0,
    this.completedTasks = 0,
    this.totalMessages = 0,
    this.totalFiles = 0,
    this.totalHours = 0.0,
    this.openIssues = 0,
  });

  factory AdminAnalytics.fromJson(Map<String, dynamic> json) {
    return AdminAnalytics(
      totalUsers: json['total_users'] is int
          ? json['total_users'] as int
          : int.tryParse(json['total_users']?.toString() ?? '0') ?? 0,
      totalProjects: json['total_projects'] is int
          ? json['total_projects'] as int
          : int.tryParse(json['total_projects']?.toString() ?? '0') ?? 0,
      totalTasks: json['total_tasks'] is int
          ? json['total_tasks'] as int
          : int.tryParse(json['total_tasks']?.toString() ?? '0') ?? 0,
      completedTasks: json['completed_tasks'] is int
          ? json['completed_tasks'] as int
          : int.tryParse(json['completed_tasks']?.toString() ?? '0') ?? 0,
      totalMessages: json['total_messages'] is int
          ? json['total_messages'] as int
          : int.tryParse(json['total_messages']?.toString() ?? '0') ?? 0,
      totalFiles: json['total_files'] is int
          ? json['total_files'] as int
          : int.tryParse(json['total_files']?.toString() ?? '0') ?? 0,
      totalHours: json['total_hours'] is num
          ? (json['total_hours'] as num).toDouble()
          : double.tryParse(json['total_hours']?.toString() ?? '0.0') ?? 0.0,
      openIssues: json['open_issues'] is int
          ? json['open_issues'] as int
          : int.tryParse(json['open_issues']?.toString() ?? '0') ?? 0,
    );
  }
}
