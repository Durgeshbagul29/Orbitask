import 'package:flutter/material.dart';
import 'permission_model.dart';

/// Role Model representing dynamic RBAC roles & capability matrix in OrbiTask
class RoleModel {
  final dynamic id;
  final String name;
  final String displayName;
  final String description;
  final String scope; // 'system' or 'project'
  final String color; // hex code, e.g. '#EC4899'
  final bool isSystem;
  final int usersCount;
  final List<String> permissions;
  final List<PermissionModel>? permissionObjects;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RoleModel({
    required this.id,
    required this.name,
    required this.displayName,
    this.description = '',
    this.scope = 'system',
    this.color = '#6366F1',
    this.isSystem = false,
    this.usersCount = 0,
    this.permissions = const [],
    this.permissionObjects,
    this.createdAt,
    this.updatedAt,
  });

  /// Factory constructor to parse role from API response (GET /admin/roles, GET /admin/roles/:id, POST, PUT)
  factory RoleModel.fromJson(Map<String, dynamic> json) {
    final rawName = json['name']?.toString() ?? '';
    final rawDisplayName = json['display_name']?.toString() ??
        json['displayName']?.toString() ??
        (rawName.isNotEmpty ? rawName.replaceAll('_', ' ').toUpperCase() : 'Role');

    // Parse permissions (can be list of strings or list of objects)
    final rawPermissions = json['permissions'];
    final List<String> parsedPermNames = [];
    final List<PermissionModel> parsedPermObjects = [];

    if (rawPermissions is List) {
      for (final item in rawPermissions) {
        if (item is String) {
          parsedPermNames.add(item);
        } else if (item is Map<String, dynamic>) {
          final perm = PermissionModel.fromJson(item);
          parsedPermObjects.add(perm);
          if (perm.name.isNotEmpty) {
            parsedPermNames.add(perm.name);
          }
        } else if (item is Map) {
          final perm = PermissionModel.fromJson(Map<String, dynamic>.from(item));
          parsedPermObjects.add(perm);
          if (perm.name.isNotEmpty) {
            parsedPermNames.add(perm.name);
          }
        }
      }
    }

    final isCoreSystem = json['is_system'] == true ||
        const ['admin', 'manager', 'employee', 'administrator']
            .contains(rawName.toLowerCase());

    final rawCount = json['users_count'] ?? json['members_count'] ?? json['user_count'] ?? 0;
    final int userCount = rawCount is int
        ? rawCount
        : int.tryParse(rawCount.toString()) ?? 0;

    return RoleModel(
      id: json['id'] ?? 0,
      name: rawName,
      displayName: rawDisplayName,
      description: json['description']?.toString() ?? '',
      scope: json['scope']?.toString().toLowerCase() ?? 'system',
      color: json['color']?.toString() ?? '#6366F1',
      isSystem: isCoreSystem,
      usersCount: userCount,
      permissions: parsedPermNames,
      permissionObjects: parsedPermObjects.isNotEmpty ? parsedPermObjects : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  /// Converts RoleModel to JSON for requests
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'display_name': displayName,
      'description': description,
      'scope': scope,
      'color': color,
      'is_system': isSystem,
      'permissions': permissions,
      'users_count': usersCount,
      if (createdAt != null) 'created_at': createdAt?.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Checks if this role has a specific permission granted
  bool hasPermission(String permissionName) {
    if (name.toLowerCase() == 'admin' || name.toLowerCase() == 'administrator') {
      return true; // Super admin possesses all permissions by default
    }
    return permissions.any(
      (p) => p.toLowerCase() == permissionName.toLowerCase(),
    );
  }

  /// Parses color string to Flutter Color
  Color get badgeColor {
    try {
      String hex = color.replaceAll('#', '').trim();
      if (hex.length == 6) {
        hex = 'FF$hex';
      }
      if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
    } catch (_) {}
    return const Color(0xFF6366F1);
  }

  RoleModel copyWith({
    dynamic id,
    String? name,
    String? displayName,
    String? description,
    String? scope,
    String? color,
    bool? isSystem,
    int? usersCount,
    List<String>? permissions,
    List<PermissionModel>? permissionObjects,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RoleModel(
      id: id ?? this.id,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      description: description ?? this.description,
      scope: scope ?? this.scope,
      color: color ?? this.color,
      isSystem: isSystem ?? this.isSystem,
      usersCount: usersCount ?? this.usersCount,
      permissions: permissions ?? this.permissions,
      permissionObjects: permissionObjects ?? this.permissionObjects,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
