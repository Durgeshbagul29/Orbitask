import 'package:projectchat/core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/project_model.dart';
import '../models/project_member_model.dart';
import '../models/project_details_model.dart';

/// Service executing Project-related API operations
class ProjectService {
  const ProjectService();

  /// Fetches projects optionally filtered by status (if null or blank, retrieves all projects)
  Future<List<ProjectModel>> getProjects({String? status}) async {
    final endpoint = ApiEndpoints.projects(status: status);
    final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
    final response = ProjectListResponse.fromJson(responseMap);
    return response.data;
  }

  /// Fetches the live list of project members: GET /projects/{projectId}/members
  Future<List<ProjectMemberModel>> getProjectMembers(dynamic projectId) async {
    final endpoint = ApiEndpoints.projectMembers(projectId);
    final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
    final response = ProjectMembersResponse.fromJson(responseMap);
    return response.data;
  }

  /// Fetches available members for this project: GET /projects/{projectId}/available-members
  Future<List<ProjectMemberModel>> getAvailableMembers(
      dynamic projectId) async {
    final endpoint = ApiEndpoints.availableMembersToAdd(projectId);
    final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
    final response = ProjectMembersResponse.fromJson(responseMap);
    return response.data;
  }

  /// Fetches available/all team users from the backend for member selection
  Future<List<ProjectMemberModel>> getAllUsers({dynamic projectId}) async {
    // 1. Try admin users endpoint with paginate=1 first as specified
    try {
      final endpoint = ApiEndpoints.adminUsers(paginate: true);
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final response = ProjectMembersResponse.fromJson(responseMap);
      if (response.data.isNotEmpty) return response.data;
    } catch (_) {}

    // 2. Try mentionable users endpoint
    try {
      final endpoint = ApiEndpoints.mentionableUsers(projectId: projectId);
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final response = ProjectMembersResponse.fromJson(responseMap);
      if (response.data.isNotEmpty) return response.data;
    } catch (_) {}

    // 3. Try available members for this project if provided
    if (projectId != null) {
      try {
        final members = await getAvailableMembers(projectId);
        if (members.isNotEmpty) return members;
      } catch (_) {}
    }

    return [];
  }

  /// Adds a user to the project: POST /projects/{projectId}/members
  Future<String> addMemberToProject(
    dynamic projectId,
    dynamic userId, {
    String role = 'member',
  }) async {
    final endpoint = ApiEndpoints.projectMembers(projectId);
    final responseMap = await ApiClient.post(
      endpoint,
      body: {
        'user_id': userId,
        'role': role,
      },
      requiresAuth: true,
    );
    return responseMap['message']?.toString() ?? 'Member added to project';
  }

  /// Removes a user from the project: DELETE /projects/{projectId}/members/{userId}
  Future<String> removeMemberFromProject(
      dynamic projectId, dynamic userId) async {
    final endpoint = ApiEndpoints.removeProjectMember(projectId, userId);
    final responseMap = await ApiClient.delete(endpoint, requiresAuth: true);
    return responseMap['message']?.toString() ?? 'User removed from project';
  }

  /// Fetches complete project details: GET /projects/{projectId}
  Future<ProjectDetailsResponse> getProjectDetails(dynamic projectId) async {
    final endpoint = ApiEndpoints.projectDetails(projectId);
    final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
    return ProjectDetailsResponse.fromJson(responseMap);
  }

  /// Updates project progress: PUT /projects/{projectId}/progress
  /// Request body:
  /// {
  ///   "progress": 65
  /// }
  /// Response:
  /// {
  ///   "success": true,
  ///   "message": "Project progress updated",
  ///   "data": {
  ///     "progress": 65
  ///   }
  /// }
  Future<Map<String, dynamic>> updateProjectProgress(
    dynamic projectId,
    int progress,
  ) async {
    final endpoint = ApiEndpoints.updateProjectProgress(projectId);
    final responseMap = await ApiClient.put(
      endpoint,
      body: {'progress': progress},
      requiresAuth: true,
    );
    return responseMap;
  }

  /// Deletes a project: DELETE /projects/{projectId}
  /// Available only for Admin users.
  /// Response:
  /// {
  ///   "success": true,
  ///   "message": "Project deleted successfully"
  /// }
  Future<String> deleteProject(dynamic projectId) async {
    final endpoint = ApiEndpoints.deleteProject(projectId);
    final responseMap = await ApiClient.delete(endpoint, requiresAuth: true);
    return responseMap['message']?.toString() ?? 'Project deleted successfully';
  }
}
