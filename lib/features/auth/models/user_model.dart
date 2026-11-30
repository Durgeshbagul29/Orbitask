
import 'package:projectchat/data/models/user.dart';

/// Comprehensive User Profile Model matching OrbiTask API v1
class UserModel {
  final dynamic id;
  final String name;
  final String username;
  final String email;
  final String role;
  final String title;
  final String phone;
  final String? avatarColor;
  final String? avatarUrl;
  final String initials;
  final String status;
  final String? lastSeenAt;
  final int projectsCount;
  final int tasksCount;
  final int issuesCount;
  final int unreadNotifications;
  final List<String> permissions;

  const UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.role,
    required this.title,
    required this.phone,
    this.avatarColor,
    this.avatarUrl,
    required this.initials,
    this.status = 'available',
    this.lastSeenAt,
    this.projectsCount = 0,
    this.tasksCount = 0,
    this.issuesCount = 0,
    this.unreadNotifications = 0,
    this.permissions = const [],
  });

  factory UserModel.fromJson(
    Map<String, dynamic> json, {
    List<String>? explicitPermissions,
  }) {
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

    final parsedPermissions = <String>[];
    if (explicitPermissions != null) {
      parsedPermissions.addAll(explicitPermissions);
    } else if (json['permissions'] is List) {
      for (final p in json['permissions'] as List) {
        parsedPermissions.add(p.toString());
      }
    }

    int parseCount(dynamic value) {
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return UserModel(
      id: json['id'],
      name: rawName,
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: (json['role']?.toString() ?? 'employee').toLowerCase(),
      title: json['title']?.toString() ?? 'Team Member',
      phone: json['phone']?.toString() ?? '',
      avatarColor: json['avatar_color']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      initials: json['initials']?.toString() ?? computeInitials(),
      status: json['status']?.toString() ?? 'available',
      lastSeenAt: json['last_seen_at']?.toString(),
      projectsCount: parseCount(json['projects_count']),
      tasksCount: parseCount(json['tasks_count']),
      issuesCount: parseCount(json['issues_count']),
      unreadNotifications: parseCount(json['unread_notifications']),
      permissions: parsedPermissions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'role': role,
      'title': title,
      'phone': phone,
      'avatar_color': avatarColor,
      'avatar_url': avatarUrl,
      'initials': initials,
      'status': status,
      'last_seen_at': lastSeenAt,
      'projects_count': projectsCount,
      'tasks_count': tasksCount,
      'issues_count': issuesCount,
      'unread_notifications': unreadNotifications,
      'permissions': permissions,
    };
  }

  UserModel copyWith({
    dynamic id,
    String? name,
    String? username,
    String? email,
    String? role,
    String? title,
    String? phone,
    String? avatarColor,
    String? avatarUrl,
    String? initials,
    String? status,
    String? lastSeenAt,
    int? projectsCount,
    int? tasksCount,
    int? issuesCount,
    int? unreadNotifications,
    List<String>? permissions,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      role: role ?? this.role,
      title: title ?? this.title,
      phone: phone ?? this.phone,
      avatarColor: avatarColor ?? this.avatarColor,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      initials: initials ?? this.initials,
      status: status ?? this.status,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      projectsCount: projectsCount ?? this.projectsCount,
      tasksCount: tasksCount ?? this.tasksCount,
      issuesCount: issuesCount ?? this.issuesCount,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
      permissions: permissions ?? this.permissions,
    );
  }

  /// Converts to legacy AppUser format for compatibility with UI widgets
  AppUser toAppUser() {
    UserRole userRole = UserRole.employee;
    if (role == 'admin') {
      userRole = UserRole.admin;
    } else if (role == 'manager') {
      userRole = UserRole.manager;
    }

    return AppUser(
      id: id?.toString() ?? '1',
      name: name,
      role: userRole,
      title: title,
      email: email,
      phone: phone,
    );
  }
}
