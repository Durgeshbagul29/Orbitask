/// Dashboard data models matching GET {{baseUrl}}/dashboard API response
class DashboardStats {
  final int totalProjects;
  final int activeProjects;
  final int totalTasks;
  final int completedTasks;
  final int openTasks;
  final int tasksDueWeek;
  final num onTimeRate;

  const DashboardStats({
    this.totalProjects = 0,
    this.activeProjects = 0,
    this.totalTasks = 0,
    this.completedTasks = 0,
    this.openTasks = 0,
    this.tasksDueWeek = 0,
    this.onTimeRate = 0,
  });

  factory DashboardStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DashboardStats();

    num parseNum(dynamic v) {
      if (v is num) return v;
      if (v is String) return num.tryParse(v) ?? 0;
      return 0;
    }

    int parseInt(dynamic v) => parseNum(v).toInt();

    return DashboardStats(
      totalProjects: parseInt(json['total_projects']),
      activeProjects: parseInt(json['active_projects']),
      totalTasks: parseInt(json['total_tasks']),
      completedTasks: parseInt(json['completed_tasks']),
      openTasks: parseInt(json['open_tasks']),
      tasksDueWeek: parseInt(json['tasks_due_week']),
      onTimeRate: parseNum(json['on_time_rate']),
    );
  }
}

class DashboardProject {
  final dynamic id;
  final String name;
  final String? description;
  final String status;
  final int progress;
  final String? deadline;
  final String color;
  final int createdBy;
  final String? createdAt;
  final String? updatedAt;
  final int tasksCount;
  final int messagesCount;
  final int membersCount;
  final String? role;

  const DashboardProject({
    required this.id,
    required this.name,
    this.description,
    this.status = 'active',
    this.progress = 0,
    this.deadline,
    this.color = '#6D5BD0',
    this.createdBy = 1,
    this.createdAt,
    this.updatedAt,
    this.tasksCount = 0,
    this.messagesCount = 0,
    this.membersCount = 0,
    this.role,
  });

  factory DashboardProject.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) {
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    String? pivotRole;
    if (json['pivot'] is Map<String, dynamic>) {
      pivotRole = json['pivot']['role']?.toString();
    }

    return DashboardProject(
      id: json['id'],
      name: json['name']?.toString() ?? 'Project',
      description: json['description']?.toString(),
      status: json['status']?.toString() ?? 'active',
      progress: parseInt(json['progress']),
      deadline: json['deadline']?.toString(),
      color: json['color']?.toString() ?? '#6D5BD0',
      createdBy: parseInt(json['created_by']),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      tasksCount: parseInt(json['tasks_count']),
      messagesCount: parseInt(json['messages_count']),
      membersCount: parseInt(json['members_count']),
      role: pivotRole ?? json['role']?.toString(),
    );
  }
}

class DashboardTask {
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
  final num loggedHours;
  final int position;
  final String projectName;
  final String projectColor;

  const DashboardTask({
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
    this.loggedHours = 0,
    this.position = 0,
    this.projectName = '',
    this.projectColor = '#6D5BD0',
  });

  factory DashboardTask.fromJson(Map<String, dynamic> json) {
    String projName = '';
    String projColor = '#6D5BD0';

    if (json['project'] is Map<String, dynamic>) {
      final p = json['project'] as Map<String, dynamic>;
      projName = p['name']?.toString() ?? '';
      projColor = p['color']?.toString() ?? '#6D5BD0';
    }

    num parseNum(dynamic v) {
      if (v is num) return v;
      if (v is String) return num.tryParse(v) ?? 0;
      return 0;
    }

    return DashboardTask(
      id: json['id'],
      projectId: json['project_id'],
      title: json['title']?.toString() ?? 'Task',
      description: json['description']?.toString(),
      status: json['status']?.toString() ?? 'todo',
      priority: json['priority']?.toString() ?? 'medium',
      assignedTo: json['assigned_to'],
      createdBy: json['created_by'],
      deadline: json['deadline']?.toString(),
      completedAt: json['completed_at']?.toString(),
      loggedHours: parseNum(json['logged_hours']),
      position: parseNum(json['position']).toInt(),
      projectName: projName,
      projectColor: projColor,
    );
  }
}

class DashboardRecentDmUser {
  final dynamic id;
  final String name;
  final String? avatarColor;
  final String? avatarPath;
  final String status;
  final String initials;
  final String? avatarUrl;
  final String username;

  const DashboardRecentDmUser({
    required this.id,
    required this.name,
    this.avatarColor,
    this.avatarPath,
    this.status = 'available',
    required this.initials,
    this.avatarUrl,
    required this.username,
  });

  factory DashboardRecentDmUser.fromJson(Map<String, dynamic> json) {
    final rawName = json['name']?.toString() ?? 'User';
    String computeInitials() {
      final parts = rawName.trim().split(RegExp(r'\s+'));
      if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        return (parts[0][0] + parts[1][0]).toUpperCase();
      }
      return rawName.isNotEmpty ? rawName.substring(0, 1).toUpperCase() : 'U';
    }

    return DashboardRecentDmUser(
      id: json['id'],
      name: rawName,
      avatarColor: json['avatar_color']?.toString(),
      avatarPath: json['avatar_path']?.toString(),
      status: json['status']?.toString() ?? 'available',
      initials: json['initials']?.toString() ?? computeInitials(),
      avatarUrl: json['avatar_url']?.toString(),
      username: json['username']?.toString() ?? '',
    );
  }
}

class DashboardRecentDm {
  final DashboardRecentDmUser otherUser;
  final String lastMessage;
  final String type;
  final String time;
  final String? createdAt;
  final bool unread;

  const DashboardRecentDm({
    required this.otherUser,
    required this.lastMessage,
    this.type = 'text',
    required this.time,
    this.createdAt,
    this.unread = false,
  });

  factory DashboardRecentDm.fromJson(Map<String, dynamic> json) {
    final userMap = json['other_user'] is Map<String, dynamic>
        ? json['other_user'] as Map<String, dynamic>
        : <String, dynamic>{};

    return DashboardRecentDm(
      otherUser: DashboardRecentDmUser.fromJson(userMap),
      lastMessage: json['last_message']?.toString() ?? '',
      type: json['type']?.toString() ?? 'text',
      time: json['time']?.toString() ?? '',
      createdAt: json['created_at']?.toString(),
      unread: json['unread'] == true,
    );
  }
}

class DashboardDeadline {
  final dynamic id;
  final dynamic projectId;
  final String title;
  final String type;
  final String? eventDate;
  final String? eventTime;
  final String priority;
  final dynamic assignedTo;
  final String? notes;
  final dynamic createdBy;
  final String? createdAt;
  final String? updatedAt;
  final String projectName;
  final String projectColor;

  const DashboardDeadline({
    required this.id,
    required this.projectId,
    required this.title,
    this.type = 'meeting',
    this.eventDate,
    this.eventTime,
    this.priority = 'normal',
    this.assignedTo,
    this.notes,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.projectName = '',
    this.projectColor = '#6D5BD0',
  });

  factory DashboardDeadline.fromJson(Map<String, dynamic> json) {
    String projName = '';
    String projColor = '#6D5BD0';

    if (json['project'] is Map<String, dynamic>) {
      final p = json['project'] as Map<String, dynamic>;
      projName = p['name']?.toString() ?? '';
      projColor = p['color']?.toString() ?? '#6D5BD0';
    }

    return DashboardDeadline(
      id: json['id'],
      projectId: json['project_id'],
      title: json['title']?.toString() ?? 'Event',
      type: json['type']?.toString() ?? 'meeting',
      eventDate: json['event_date']?.toString(),
      eventTime: json['event_time']?.toString(),
      priority: json['priority']?.toString() ?? 'normal',
      assignedTo: json['assigned_to'],
      notes: json['notes']?.toString(),
      createdBy: json['created_by'],
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      projectName: projName,
      projectColor: projColor,
    );
  }
}

class DashboardActivityUser {
  final dynamic id;
  final String name;
  final String? avatarColor;
  final String? avatarPath;
  final String initials;
  final String? avatarUrl;
  final String username;

  const DashboardActivityUser({
    required this.id,
    required this.name,
    this.avatarColor,
    this.avatarPath,
    required this.initials,
    this.avatarUrl,
    required this.username,
  });

  factory DashboardActivityUser.fromJson(Map<String, dynamic> json) {
    final rawName = json['name']?.toString() ?? 'User';
    String computeInitials() {
      final parts = rawName.trim().split(RegExp(r'\s+'));
      if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        return (parts[0][0] + parts[1][0]).toUpperCase();
      }
      return rawName.isNotEmpty ? rawName.substring(0, 1).toUpperCase() : 'U';
    }

    return DashboardActivityUser(
      id: json['id'],
      name: rawName,
      avatarColor: json['avatar_color']?.toString(),
      avatarPath: json['avatar_path']?.toString(),
      initials: json['initials']?.toString() ?? computeInitials(),
      avatarUrl: json['avatar_url']?.toString(),
      username: json['username']?.toString() ?? '',
    );
  }
}

class DashboardActivityLog {
  final dynamic id;
  final dynamic userId;
  final dynamic projectId;
  final String action;
  final String? subjectType;
  final dynamic subjectId;
  final String description;
  final String? createdAt;
  final String? updatedAt;
  final DashboardActivityUser? user;
  final String? projectName;

  const DashboardActivityLog({
    required this.id,
    this.userId,
    this.projectId,
    required this.action,
    this.subjectType,
    this.subjectId,
    required this.description,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.projectName,
  });

  factory DashboardActivityLog.fromJson(Map<String, dynamic> json) {
    DashboardActivityUser? actUser;
    if (json['user'] is Map<String, dynamic>) {
      actUser =
          DashboardActivityUser.fromJson(json['user'] as Map<String, dynamic>);
    }

    String? projName;
    if (json['project'] is Map<String, dynamic>) {
      projName = json['project']['name']?.toString();
    }

    return DashboardActivityLog(
      id: json['id'],
      userId: json['user_id'],
      projectId: json['project_id'],
      action: json['action']?.toString() ?? '',
      subjectType: json['subject_type']?.toString(),
      subjectId: json['subject_id'],
      description: json['description']?.toString() ?? '',
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      user: actUser,
      projectName: projName,
    );
  }
}

class WeeklyActivityItem {
  final String day;
  final String date;
  final int count;

  const WeeklyActivityItem({
    required this.day,
    required this.date,
    this.count = 0,
  });

  factory WeeklyActivityItem.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) {
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    return WeeklyActivityItem(
      day: json['day']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      count: parseInt(json['count']),
    );
  }
}

/// Root data wrapper for /dashboard
class DashboardData {
  final DashboardStats stats;
  final List<DashboardProject> projects;
  final List<DashboardTask> myTasks;
  final List<DashboardRecentDm> recentDms;
  final List<DashboardDeadline> deadlines;
  final List<DashboardActivityLog> activityLogs;
  final List<WeeklyActivityItem> weeklyActivity;

  const DashboardData({
    this.stats = const DashboardStats(),
    this.projects = const [],
    this.myTasks = const [],
    this.recentDms = const [],
    this.deadlines = const [],
    this.activityLogs = const [],
    this.weeklyActivity = const [],
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final statsMap = json['stats'] is Map<String, dynamic>
        ? json['stats'] as Map<String, dynamic>
        : null;

    final projectsList = <DashboardProject>[];
    if (json['projects'] is List) {
      for (final p in json['projects'] as List) {
        if (p is Map<String, dynamic>) {
          projectsList.add(DashboardProject.fromJson(p));
        }
      }
    }

    final tasksList = <DashboardTask>[];
    if (json['my_tasks'] is List) {
      for (final t in json['my_tasks'] as List) {
        if (t is Map<String, dynamic>) {
          tasksList.add(DashboardTask.fromJson(t));
        }
      }
    }

    final dmsList = <DashboardRecentDm>[];
    if (json['recent_dms'] is List) {
      for (final d in json['recent_dms'] as List) {
        if (d is Map<String, dynamic>) {
          dmsList.add(DashboardRecentDm.fromJson(d));
        }
      }
    }

    final deadlinesList = <DashboardDeadline>[];
    if (json['deadlines'] is List) {
      for (final dl in json['deadlines'] as List) {
        if (dl is Map<String, dynamic>) {
          deadlinesList.add(DashboardDeadline.fromJson(dl));
        }
      }
    }

    final logsList = <DashboardActivityLog>[];
    if (json['activity_logs'] is List) {
      for (final l in json['activity_logs'] as List) {
        if (l is Map<String, dynamic>) {
          logsList.add(DashboardActivityLog.fromJson(l));
        }
      }
    }

    final weeklyList = <WeeklyActivityItem>[];
    if (json['weekly_activity'] is List) {
      for (final w in json['weekly_activity'] as List) {
        if (w is Map<String, dynamic>) {
          weeklyList.add(WeeklyActivityItem.fromJson(w));
        }
      }
    }

    return DashboardData(
      stats: DashboardStats.fromJson(statsMap),
      projects: projectsList,
      myTasks: tasksList,
      recentDms: dmsList,
      deadlines: deadlinesList,
      activityLogs: logsList,
      weeklyActivity: weeklyList,
    );
  }
}
