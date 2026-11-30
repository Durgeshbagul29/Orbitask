/// Complete User Details Model matching OrbiTask GET /users/{id}
class UserDetailsModel {
  final UserProfileData user;
  final UserTaskStats taskStats;
  final List<UserProjectItem> projects;
  final List<UserActivityItem> activities;

  const UserDetailsModel({
    required this.user,
    required this.taskStats,
    required this.projects,
    required this.activities,
  });

  factory UserDetailsModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return UserDetailsModel(
      user:
          UserProfileData.fromJson(data['user'] as Map<String, dynamic>? ?? {}),
      taskStats: UserTaskStats.fromJson(
          data['task_stats'] as Map<String, dynamic>? ?? {}),
      projects: (data['projects'] as List<dynamic>?)
              ?.map((e) => UserProjectItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      activities: (data['activities'] as List<dynamic>?)
              ?.map((e) => UserActivityItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class UserProfileData {
  final dynamic id;
  final String name;
  final String username;
  final String email;
  final String role;
  final String title;
  final String? phone;
  final String status;
  final String? avatarUrl;
  final String avatarColor;
  final String initials;
  final String? lastSeenAt;
  final bool isSelf;

  const UserProfileData({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.role,
    required this.title,
    this.phone,
    this.status = 'available',
    this.avatarUrl,
    required this.avatarColor,
    required this.initials,
    this.lastSeenAt,
    this.isSelf = false,
  });

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    final rawName = json['name']?.toString() ?? 'User';
    String computeInitials() {
      final parts = rawName.trim().split(RegExp(r'\s+'));
      if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        return (parts[0][0] + parts[1][0]).toUpperCase();
      }
      return rawName.isNotEmpty
          ? rawName.substring(0, rawName.length >= 2 ? 2 : 1).toUpperCase()
          : 'U';
    }

    return UserProfileData(
      id: json['id'],
      name: rawName,
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'employee',
      title: json['title']?.toString() ?? 'Team Member',
      phone: json['phone']?.toString(),
      status: json['status']?.toString() ?? 'available',
      avatarUrl: json['avatar_url']?.toString(),
      avatarColor: json['avatar_color']?.toString() ?? '#6D5BD0',
      initials: json['initials']?.toString() ?? computeInitials(),
      lastSeenAt: json['last_seen_at']?.toString(),
      isSelf: json['is_self'] == true,
    );
  }
}

class UserTaskStats {
  final int total;
  final int completed;
  final int inProgress;
  final int todo;
  final num completionRate;
  final num loggedHours;
  final num estimatedHours;

  const UserTaskStats({
    this.total = 0,
    this.completed = 0,
    this.inProgress = 0,
    this.todo = 0,
    this.completionRate = 0,
    this.loggedHours = 0,
    this.estimatedHours = 0,
  });

  factory UserTaskStats.fromJson(Map<String, dynamic> json) {
    num parseNum(dynamic val) {
      if (val is num) return val;
      if (val is String) return num.tryParse(val) ?? 0;
      return 0;
    }

    return UserTaskStats(
      total: parseNum(json['total']).toInt(),
      completed: parseNum(json['completed']).toInt(),
      inProgress: parseNum(json['in_progress']).toInt(),
      todo: parseNum(json['todo']).toInt(),
      completionRate: parseNum(json['completion_rate']),
      loggedHours: parseNum(json['logged_hours']),
      estimatedHours: parseNum(json['estimated_hours']),
    );
  }
}

class UserProjectItem {
  final dynamic id;
  final String name;
  final String color;
  final String role;
  final int tasksCount;

  const UserProjectItem({
    required this.id,
    required this.name,
    required this.color,
    required this.role,
    this.tasksCount = 0,
  });

  factory UserProjectItem.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val) {
      if (val is num) return val.toInt();
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    return UserProjectItem(
      id: json['id'],
      name: json['name']?.toString() ?? 'Project',
      color: json['color']?.toString() ?? '#6D5BD0',
      role: json['role']?.toString() ?? 'member',
      tasksCount: parseInt(json['tasks_count']),
    );
  }
}

class UserActivityItem {
  final String type; // 'message', 'task', 'comment', 'file', etc.
  final String title;
  final String? project;
  final String? preview;
  final String? timestamp;
  final String timeAgo;

  const UserActivityItem({
    required this.type,
    required this.title,
    this.project,
    this.preview,
    this.timestamp,
    required this.timeAgo,
  });

  factory UserActivityItem.fromJson(Map<String, dynamic> json) {
    return UserActivityItem(
      type: (json['type']?.toString() ?? 'activity').toLowerCase(),
      title: json['title']?.toString() ?? '',
      project: json['project']?.toString(),
      preview: json['preview']?.toString(),
      timestamp: json['timestamp']?.toString(),
      timeAgo: json['time_ago']?.toString() ?? 'recently',
    );
  }
}
