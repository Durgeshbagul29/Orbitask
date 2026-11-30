import 'package:projectchat/data/models/user.dart';

/// Comprehensive Admin User model matching GET /admin/users API payload
class AdminUser {
  final String id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final UserRole role;
  final String? customRole;
  final String title;
  final bool isActive;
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
    this.customRole,
    required this.title,
    this.isActive = true,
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
    final isStandard = roleStr == 'admin' || roleStr == 'manager' || roleStr == 'employee';
    final customRoleName = !isStandard ? roleStr : null;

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
      customRole: customRoleName,
      title: json['title']?.toString() ?? 'Team Member',
      isActive: json['status']?.toString().toLowerCase() != 'inactive',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      lastActive:
          lastSeen != null && lastSeen.isNotEmpty ? 'Active' : 'Offline',
      projectsCount: pCount,
      avatarColor: json['avatar_color']?.toString(),
      rawInitials: json['initials']?.toString(),
    );
  }

  String get roleDisplayName {
    if (customRole != null && customRole!.trim().isNotEmpty) {
      return customRole!.replaceAll('_', ' ').toUpperCase();
    }
    return role.label;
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
    String? customRole,
    String? title,
    bool? isActive,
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
      customRole: customRole ?? this.customRole,
      title: title ?? this.title,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      projectsCount: projectsCount ?? this.projectsCount,
      avatarColor: avatarColor ?? this.avatarColor,
      rawInitials: rawInitials ?? this.rawInitials,
    );
  }
}
