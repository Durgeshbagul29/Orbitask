import 'package:flutter/foundation.dart';
import 'package:sarachat/core/config/api_endpoints.dart';
import 'package:sarachat/core/network/api_client.dart';
import 'package:sarachat/features/admin/data/models/admin_models.dart';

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
    final endpoint = '${ApiConfig.baseUrl}/admin/users';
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
    final endpoint = '${ApiConfig.baseUrl}/admin/users/$userId';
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
      final endpoint = '${ApiConfig.baseUrl}/admin/users/$userId';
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
  Future<List<dynamic>> getInvitations({String? status = 'pending'}) async {
    final endpoint = ApiEndpoints.adminInvitations(status: status);
    final res = await ApiClient.get(endpoint, requiresAuth: true);
    final rawList = res['data'];
    if (rawList is List) {
      return rawList;
    }
    return [];
  }

  /// 8. POST {{baseUrl}}/admin/invitations
  /// Sends an invitation email to a prospective team member
  Future<bool> sendInvitation({
    required String email,
    required String role,
    List<int>? projectIds,
  }) async {
    try {
      final endpoint = '${ApiConfig.baseUrl}/admin/invitations';
      final body = <String, dynamic>{
        'email': email,
        'role': role.toLowerCase(),
        if (projectIds != null && projectIds.isNotEmpty) 'projects': projectIds,
      };
      final res =
          await ApiClient.post(endpoint, body: body, requiresAuth: true);
      return res['success'] == true;
    } catch (e) {
      debugPrint('AdminService.sendInvitation error: $e');
      return false;
    }
  }

  /// 9. POST {{baseUrl}}/admin/invitations/{{inviteId}}/resend
  /// Resends an invitation link email
  Future<bool> resendInvitation(dynamic inviteId) async {
    try {
      final endpoint = ApiEndpoints.adminResendInvitation(inviteId);
      final res = await ApiClient.post(endpoint, requiresAuth: true);
      return res['success'] == true;
    } catch (e) {
      debugPrint('AdminService.resendInvitation error: $e');
      return false;
    }
  }

  /// 10. DELETE {{baseUrl}}/admin/invitations/{{inviteId}}
  /// Revokes an invitation link
  Future<bool> revokeInvitation(dynamic inviteId) async {
    try {
      final endpoint = ApiEndpoints.adminRevokeInvitation(inviteId);
      final res = await ApiClient.delete(endpoint, requiresAuth: true);
      return res['success'] == true;
    } catch (e) {
      debugPrint('AdminService.revokeInvitation error: $e');
      return false;
    }
  }
}
