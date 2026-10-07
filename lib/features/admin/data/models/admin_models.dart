import 'package:sarachat/shared/models/user.dart';

/// Comprehensive Admin User model
class AdminUser {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String title;
  final String department;
  final String branch;
  final bool isActive;
  final Set<String> permissions;
  final DateTime createdAt;
  final String lastActive;

  const AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.title,
    this.department = 'Engineering',
    this.branch = 'Headquarters - Pune',
    this.isActive = true,
    this.permissions = const {},
    required this.createdAt,
    this.lastActive = 'Just now',
  });

  String get initials {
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
    String? email,
    String? phone,
    UserRole? role,
    String? title,
    String? department,
    String? branch,
    bool? isActive,
    Set<String>? permissions,
    DateTime? createdAt,
    String? lastActive,
  }) {
    return AdminUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      title: title ?? this.title,
      department: department ?? this.department,
      branch: branch ?? this.branch,
      isActive: isActive ?? this.isActive,
      permissions: permissions ?? this.permissions,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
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
  final UserRole userRole;
  final String action;
  final String module;
  final DateTime timestamp;
  final String timeFormatted;
  final ActivityStatus status;
  final String details;
  final String ipAddress;

  const AdminActivityLog({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.action,
    required this.module,
    required this.timestamp,
    required this.timeFormatted,
    this.status = ActivityStatus.success,
    this.details = '',
    this.ipAddress = '192.168.1.104',
  });
}
