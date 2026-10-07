import 'package:flutter/material.dart';

enum UserRole { admin, manager, employee }

extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.manager:
        return 'Manager';
      case UserRole.employee:
        return 'Employee';
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.admin:
        return Icons.admin_panel_settings_outlined;
      case UserRole.manager:
        return Icons.manage_accounts_outlined;
      case UserRole.employee:
        return Icons.person_outline_rounded;
    }
  }
}

class AppUser {
  final String id;
  final String name;
  final UserRole role;
  final String title;
  final String email;
  final String phone;

  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    required this.title,
    required this.email,
    required this.phone,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}
