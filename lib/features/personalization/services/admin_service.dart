import 'package:flutter/foundation.dart';
import 'package:projectchat/core/config/api_endpoints.dart';
import 'package:projectchat/core/network/api_client.dart';
import 'package:projectchat/features/personalization/models/admin_activity_log.dart';
import 'package:projectchat/features/personalization/models/admin_analytics.dart';
import 'package:projectchat/features/personalization/models/admin_invitation_model.dart';
import 'package:projectchat/features/personalization/models/admin_user.dart';
import 'package:projectchat/features/personalization/models/permission_catalog_response.dart';
import 'package:projectchat/features/personalization/models/role_model.dart';

/// Comprehensive Admin API Service implementing all endpoints from OrbiTask / ProjectChat Postman collection
class AdminService {
  const AdminService();

  /// 1. GET {{baseUrl}}/admin/analytics
  /// Retrieves system analytics, KPIs, project counts, and workload metrics
  Future<AdminAnalytics> getAnalytics() async {
    final endpoint = ApiEndpoints.adminAnalytics;
    final res = await ApiClient.get(endpoint, requiresAuth: true);
    final data = res['data'];
    if (data is Map<String, dynamic>) {
      return AdminAnalytics.fromJson(data);
    }
    return const AdminAnalytics();
  }

  /// 2. GET {{baseUrl}}/admin/users?paginate=1
  /// Retrieves paginated or full list of workspace users
  Future<List<AdminUser>> getUsers({bool paginate = true, int? page}) async {
    final endpoint = ApiEndpoints.adminUsers(paginate: paginate, page: page);
    final res = await ApiClient.get(endpoint, requiresAuth: true);
    final rawList = res['data'];
    if (rawList is List) {
      return rawList
          .whereType<Map<String, dynamic>>()
          .map((m) => AdminUser.fromJson(m))
          .toList();
    }
    return [];
  }

  /// 3. POST {{baseUrl}}/admin/users
  /// Creates a new user directly in the workspace
  Future<AdminUser?> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
    String? title,
    List<int>? projectIds,
  }) async {
    final endpoint = ApiEndpoints.adminCreateUser;
    final body = <String, dynamic>{
      'name': name,
      'email': email,
      'password': password,
      'role': role.toLowerCase(),
      if (title != null && title.isNotEmpty) 'title': title,
      if (projectIds != null && projectIds.isNotEmpty) 'projects': projectIds,
    };

    final res = await ApiClient.post(endpoint, body: body, requiresAuth: true);
    final data = res['data'];
    if (data is Map<String, dynamic>) {
      return AdminUser.fromJson(data);
    }
    return null;
  }

  /// 4. PUT {{baseUrl}}/admin/users/{{userId}}
  /// Updates user role, designation, or project assignments
  Future<AdminUser?> updateUser({
    required dynamic userId,
    String? name,
    String? role,
    String? title,
    List<int>? projectIds,
  }) async {
    final endpoint = ApiEndpoints.adminUserDetails(userId);
    final body = <String, dynamic>{
      if (name != null) 'name': name,
      if (role != null) 'role': role.toLowerCase(),
      if (title != null) 'title': title,
      if (projectIds != null) 'projects': projectIds,
    };

    final res = await ApiClient.put(endpoint, body: body, requiresAuth: true);
    final data = res['data'];
    if (data is Map<String, dynamic>) {
      return AdminUser.fromJson(data);
    }
    return null;
  }

  /// 5. DELETE {{baseUrl}}/admin/users/{{userId}}
  /// Permanently removes a user from workspace
  Future<bool> deleteUser(dynamic userId) async {
    try {
      final endpoint = ApiEndpoints.adminUserDetails(userId);
      final res = await ApiClient.delete(endpoint, requiresAuth: true);
      return res['success'] == true;
    } catch (e) {
      debugPrint('AdminService.deleteUser error: $e');
      return false;
    }
  }

  /// 6. GET {{baseUrl}}/admin/activity-logs?per_page=25
  /// Retrieves system audit trails and user activity logs
  Future<List<AdminActivityLog>> getActivityLogs(
      {int perPage = 25, int? page}) async {
    final endpoint =
        ApiEndpoints.adminActivityLogs(perPage: perPage, page: page);
    final res = await ApiClient.get(endpoint, requiresAuth: true);
    final rawList = res['data'];
    if (rawList is List) {
      return rawList
          .whereType<Map<String, dynamic>>()
          .map((m) => AdminActivityLog.fromJson(m))
          .toList();
    }
    return [];
  }

  /// 7. GET {{baseUrl}}/admin/invitations?status=pending
  /// Retrieves pending, accepted, or revoked team invitations
  Future<List<AdminInvitationModel>> getInvitations({String? status = 'pending'}) async {
    final endpoint = ApiEndpoints.adminInvitations(status: status);
    final res = await ApiClient.get(endpoint, requiresAuth: true);
    final rawData = res['data'];
    final List<dynamic> rawList = rawData is List
        ? rawData
        : (rawData is Map && rawData['invitations'] is List
            ? rawData['invitations'] as List
            : (rawData is Map && rawData['data'] is List
                ? rawData['data'] as List
                : []));

    return rawList
        .whereType<Map<String, dynamic>>()
        .map((m) => AdminInvitationModel.fromJson(m))
        .toList();
  }

  /// 8. POST {{baseUrl}}/admin/invitations
  /// Creates a secure, time-limited token and dispatches onboarding invitation email
  Future<AdminInvitationModel?> sendInvitation({
    required String email,
    required String role,
    List<int>? projectIds,
  }) async {
    final endpoint = ApiEndpoints.adminSendInvitation;
    final body = <String, dynamic>{
      'email': email.trim().toLowerCase(),
      'role': role.trim().toLowerCase(),
      if (projectIds != null && projectIds.isNotEmpty) 'projects': projectIds,
    };
    final res = await ApiClient.post(endpoint, body: body, requiresAuth: true);
    final data = res['data'];
    if (data is Map<String, dynamic>) {
      return AdminInvitationModel.fromJson(data);
    }
    return null;
  }

  /// 9. POST {{baseUrl}}/admin/invitations/{{inviteId}}/resend
  /// Refreshes expiration timestamp and resends onboarding email
  Future<bool> resendInvitation(dynamic inviteId) async {
    final endpoint = ApiEndpoints.adminResendInvitation(inviteId);
    final res = await ApiClient.post(endpoint, requiresAuth: true);
    return res['success'] == true || res['status'] == 'success';
  }

  /// 10. DELETE {{baseUrl}}/admin/invitations/{{inviteId}}
  /// Revokes an invitation link
  Future<bool> revokeInvitation(dynamic inviteId) async {
    final endpoint = ApiEndpoints.adminRevokeInvitation(inviteId);
    final res = await ApiClient.delete(endpoint, requiresAuth: true);
    return res['success'] == true || res['status'] == 'success';
  }

  /// 11. GET {{baseUrl}}/admin/permissions?scope=system|project|both
  /// Retrieves workspace permission catalog definitions dynamically
  Future<PermissionCatalogResponse> getPermissions({String? scope}) async {
    final endpoint = ApiEndpoints.adminPermissions(scope: scope);
    final res = await ApiClient.get(endpoint, requiresAuth: true);
    return PermissionCatalogResponse.fromJson(res);
  }

  /// 12. GET {{baseUrl}}/admin/roles?scope=system|project
  /// Lists all system & project roles with permissions and assigned user counts
  Future<List<RoleModel>> getRoles({String? scope}) async {
    final endpoint = ApiEndpoints.adminRoles(scope: scope);
    final res = await ApiClient.get(endpoint, requiresAuth: true);
    final rawData = res['data'];
    final List<dynamic> list = rawData is List
        ? rawData
        : (rawData is Map && rawData['roles'] is List
            ? rawData['roles'] as List
            : []);

    return list
        .whereType<Map<String, dynamic>>()
        .map((m) => RoleModel.fromJson(m))
        .toList();
  }

  /// 13. POST {{baseUrl}}/admin/roles
  /// Creates a custom system or project role
  Future<RoleModel?> createRole({
    required String displayName,
    required String name,
    String? description,
    String scope = 'system',
    String? color,
    List<String>? permissions,
    dynamic cloneRoleId,
  }) async {
    final endpoint = ApiEndpoints.adminCreateRole;
    final body = <String, dynamic>{
      'display_name': displayName,
      'name': name.toLowerCase().replaceAll(' ', '_'),
      if (description != null && description.isNotEmpty)
        'description': description,
      'scope': scope.toLowerCase(),
      if (color != null && color.isNotEmpty) 'color': color,
      if (permissions != null) 'permissions': permissions,
      if (cloneRoleId != null) 'clone_role_id': cloneRoleId,
    };

    final res = await ApiClient.post(endpoint, body: body, requiresAuth: true);
    final data = res['data'];
    if (data is Map<String, dynamic>) {
      return RoleModel.fromJson(data);
    }
    return null;
  }

  /// 14. GET {{baseUrl}}/admin/roles/{{roleId}}
  /// Fetches a single role with its attached permissions and member count
  Future<RoleModel?> getRoleDetails(dynamic roleId) async {
    final endpoint = ApiEndpoints.adminRoleDetails(roleId);
    final res = await ApiClient.get(endpoint, requiresAuth: true);
    final data = res['data'];
    if (data is Map<String, dynamic>) {
      return RoleModel.fromJson(data);
    }
    return null;
  }

  /// 15. PUT {{baseUrl}}/admin/roles/{{roleId}}
  /// Updates display_name, description, and badge color for an existing role
  Future<RoleModel?> updateRole({
    required dynamic roleId,
    String? displayName,
    String? description,
    String? color,
  }) async {
    final endpoint = ApiEndpoints.adminUpdateRole(roleId);
    final body = <String, dynamic>{
      if (displayName != null && displayName.isNotEmpty)
        'display_name': displayName,
      if (description != null) 'description': description,
      if (color != null && color.isNotEmpty) 'color': color,
    };

    final res = await ApiClient.put(endpoint, body: body, requiresAuth: true);
    final data = res['data'];
    if (data is Map<String, dynamic>) {
      return RoleModel.fromJson(data);
    }
    return null;
  }

  /// 16. POST {{baseUrl}}/admin/roles/{{roleId}}/toggle-permission
  /// Grants or revokes a single capability on a role and flushes permission caches
  Future<bool> toggleRolePermission({
    required dynamic roleId,
    String? permissionName,
    int? permissionId,
    required bool granted,
  }) async {
    try {
      final endpoint = ApiEndpoints.adminToggleRolePermission(roleId);
      final body = <String, dynamic>{
        if (permissionName != null) 'permission_name': permissionName,
        if (permissionId != null) 'permission_id': permissionId,
        'granted': granted,
      };
      final res =
          await ApiClient.post(endpoint, body: body, requiresAuth: true);
      return res['success'] == true;
    } catch (e) {
      debugPrint('AdminService.toggleRolePermission error: $e');
      rethrow;
    }
  }

  /// 17. POST {{baseUrl}}/admin/roles/{{roleId}}/sync-permissions
  /// Replaces the full capability set for a role and flushes caches
  Future<bool> syncRolePermissions({
    required dynamic roleId,
    required List<String> permissions,
  }) async {
    try {
      final endpoint = ApiEndpoints.adminSyncRolePermissions(roleId);
      final body = <String, dynamic>{
        'permissions': permissions,
      };
      final res =
          await ApiClient.post(endpoint, body: body, requiresAuth: true);
      return res['success'] == true;
    } catch (e) {
      debugPrint('AdminService.syncRolePermissions error: $e');
      rethrow;
    }
  }

  /// 18. DELETE {{baseUrl}}/admin/roles/{{roleId}}
  /// Deletes a custom role and reassigns any assigned users back to employee
  Future<bool> deleteRole(dynamic roleId) async {
    try {
      final endpoint = ApiEndpoints.adminDeleteRole(roleId);
      final res = await ApiClient.delete(endpoint, requiresAuth: true);
      return res['success'] == true;
    } catch (e) {
      debugPrint('AdminService.deleteRole error: $e');
      rethrow;
    }
  }
}
