
import 'package:projectchat/core/storage/auth_storage.dart';

/// Reusable Permission Service to evaluate fine-grained feature permissions
class PermissionService {
  PermissionService._();

  static List<String> get currentPermissions => AuthStorage.getPermissions();

  /// Returns true if user has the specific permission
  static bool hasPermission(String permission) {
    if (permission.trim().isEmpty) return false;
    final perms = currentPermissions;

    // Admin role override if view_admin or admin permission exists
    if (AuthStorage.getRole().toLowerCase() == 'admin') return true;

    return perms.contains(permission.trim());
  }

  /// Returns true if user has at least one permission in the list
  static bool hasAnyPermission(List<String> permissions) {
    if (permissions.isEmpty) return true;
    if (AuthStorage.getRole().toLowerCase() == 'admin') return true;

    final perms = currentPermissions;
    for (final p in permissions) {
      if (perms.contains(p.trim())) return true;
    }
    return false;
  }

  /// Returns true if user has all permissions in the list
  static bool hasAllPermissions(List<String> permissions) {
    if (permissions.isEmpty) return true;
    if (AuthStorage.getRole().toLowerCase() == 'admin') return true;

    final perms = currentPermissions;
    for (final p in permissions) {
      if (!perms.contains(p.trim())) return false;
    }
    return true;
  }

  // Common permission helpers matching OrbiTask backend
  static bool get canCreateProject => hasPermission('create_project');
  static bool get canDeleteProject => hasPermission('delete_project');
  static bool get canManageUsers => hasPermission('manage_users');
  static bool get canManageRoles => hasPermission('manage_roles');
  static bool get canViewAdmin => hasPermission('view_admin');
  static bool get canManageTasks => hasPermission('manage_tasks');
  static bool get canSendMessages => hasPermission('send_messages');
  static bool get canUploadFiles => hasPermission('upload_files');
  static bool get canReportIssues => hasPermission('report_issues');
  static bool get canManageCalendar => hasPermission('manage_calendar');
  static bool get canAddMembers => hasPermission('add_members');
}
