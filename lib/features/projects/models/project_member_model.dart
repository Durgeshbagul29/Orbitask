import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/shared/models/user.dart';

/// Pivot relationship between Project and User
class ProjectMemberPivot {
  final int projectId;
  final int userId;
  final String role;
  final String? createdAt;
  final String? updatedAt;

  const ProjectMemberPivot({
    this.projectId = 0,
    this.userId = 0,
    this.role = 'member',
    this.createdAt,
    this.updatedAt,
  });

  factory ProjectMemberPivot.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProjectMemberPivot();
    return ProjectMemberPivot(
      projectId: json['project_id'] is int
          ? json['project_id']
          : int.tryParse(json['project_id']?.toString() ?? '0') ?? 0,
      userId: json['user_id'] is int
          ? json['user_id']
          : int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
      role: json['role']?.toString().toLowerCase() ?? 'member',
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'project_id': projectId,
        'user_id': userId,
        'role': role,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}

/// Project Member model mapping live API payload:
/// GET /projects/{projectId}/members
class ProjectMemberModel {
  final int id;
  final String name;
  final String username;
  final String email;
  final String? emailVerifiedAt;
  final String role; // 'employee', 'manager', 'admin', etc.
  final String title; // 'QA Engineer', 'Engineering Lead', etc.
  final String? phone;
  final String? avatarColor; // '#FF6B6B', etc.
  final String? avatarPath;
  final String? avatarUrl;
  final String status; // 'available', 'busy', 'offline', etc.
  final String? lastSeenAt;
  final Map<String, dynamic>? preferences;
  final String? createdAt;
  final String? updatedAt;
  final String? rawInitials;
  final ProjectMemberPivot? pivot;
  final int projectsCount;

  const ProjectMemberModel({
    required this.id,
    required this.name,
    this.username = '',
    this.email = '',
    this.emailVerifiedAt,
    this.role = 'employee',
    this.title = '',
    this.phone,
    this.avatarColor,
    this.avatarPath,
    this.avatarUrl,
    this.status = 'available',
    this.lastSeenAt,
    this.preferences,
    this.createdAt,
    this.updatedAt,
    this.rawInitials,
    this.pivot,
    this.projectsCount = 0,
  });

  factory ProjectMemberModel.fromJson(Map<String, dynamic> json) {
    return ProjectMemberModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Unknown User',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      emailVerifiedAt: json['email_verified_at']?.toString(),
      role: json['role']?.toString().toLowerCase() ?? 'employee',
      title: json['title']?.toString() ?? 'Team Member',
      phone: json['phone']?.toString(),
      avatarColor: json['avatar_color']?.toString(),
      avatarPath: json['avatar_path']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      status: json['status']?.toString().toLowerCase() ?? 'available',
      lastSeenAt: json['last_seen_at']?.toString(),
      preferences: json['preferences'] is Map<String, dynamic>
          ? json['preferences'] as Map<String, dynamic>
          : null,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      rawInitials: json['initials']?.toString(),
      pivot: json['pivot'] is Map<String, dynamic>
          ? ProjectMemberPivot.fromJson(json['pivot'] as Map<String, dynamic>)
          : null,
      projectsCount: json['projects_count'] is int
          ? json['projects_count'] as int
          : int.tryParse(json['projects_count']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'email': email,
        'email_verified_at': emailVerifiedAt,
        'role': role,
        'title': title,
        'phone': phone,
        'avatar_color': avatarColor,
        'avatar_path': avatarPath,
        'avatar_url': avatarUrl,
        'status': status,
        'last_seen_at': lastSeenAt,
        'preferences': preferences,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'initials': rawInitials,
        'pivot': pivot?.toJson(),
      };

  /// Computes or returns 2-character initials
  String get initials {
    if (rawInitials != null && rawInitials!.trim().isNotEmpty) {
      return rawInitials!.trim().toUpperCase();
    }
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (name.isNotEmpty) {
      return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'U';
  }

  /// Parses hex color or fallback to deterministic avatar color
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

  /// Checks member pivot / system role
  bool get isOwner => pivot?.role == 'owner';
  bool get isManager => pivot?.role == 'manager' || role == 'manager';
  bool get isAdmin => role == 'admin';

  /// Online status check
  bool get isOnline =>
      status.toLowerCase() == 'online' || status.toLowerCase() == 'available';

  /// Human-readable project role label
  String get displayRole {
    if (isOwner) return 'Owner';
    if (isAdmin) return 'Admin';
    if (isManager) return 'Manager';
    return 'Member';
  }

  /// Alias for displayRole
  String get roleDisplay => displayRole;

  /// Project role priority for sorting: Owner (0) > Admin (1) > Manager (2) > Member (3)
  int get rolePriority {
    if (isOwner) return 0;
    if (isAdmin) return 1;
    if (isManager) return 2;
    return 3;
  }

  /// Converts this project member model to a domain AppUser
  AppUser toAppUser() {
    UserRole userRole = UserRole.employee;
    if (role.toLowerCase() == 'admin') userRole = UserRole.admin;
    if (role.toLowerCase() == 'manager') userRole = UserRole.manager;
    return AppUser(
      id: id.toString(),
      name: name,
      role: userRole,
      title: title.isNotEmpty ? title : 'Team Member',
      email: email,
      phone: phone ?? '',
    );
  }
}

/// Project Members API Response Model
class ProjectMembersResponse {
  final bool success;
  final String message;
  final List<ProjectMemberModel> data;

  const ProjectMembersResponse({
    this.success = false,
    this.message = '',
    this.data = const [],
  });

  factory ProjectMembersResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    List<ProjectMemberModel> members = [];
    if (rawList is List) {
      members = rawList
          .whereType<Map<String, dynamic>>()
          .map((item) => ProjectMemberModel.fromJson(item))
          .toList();
    }

    return ProjectMembersResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: members,
    );
  }
}
