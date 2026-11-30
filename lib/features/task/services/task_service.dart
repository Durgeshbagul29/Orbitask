import 'package:flutter/foundation.dart';
import 'package:projectchat/core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/error/app_exception.dart';
import '../models/task_details_model.dart';
import '../models/task_model.dart';


/// Service executing Task-related API operations
class TaskService {
  const TaskService();

  /// Converts human-readable status labels to API query values
  static String mapStatusToApi(String? status) {
    if (status == null ||
        status.trim().isEmpty ||
        status.toLowerCase() == 'all') {
      return '';
    }
    switch (status.toLowerCase()) {
      case 'to do':
      case 'todo':
        return 'todo';
      case 'in progress':
      case 'in_progress':
        return 'in_progress';
      case 'review':
        return 'review';
      case 'testing':
        return 'testing';
      case 'completed':
        return 'completed';
      case 'blocked':
        return 'blocked';
      default:
        return status.toLowerCase().replaceAll(' ', '_');
    }
  }

  /// Converts human-readable priority labels to API query values
  static String mapPriorityToApi(String? priority) {
    if (priority == null ||
        priority.trim().isEmpty ||
        priority.toLowerCase() == 'all') {
      return '';
    }
    return priority.toLowerCase();
  }

  /// Fetches tasks for a project or all projects with status and priority filters:
  /// GET {{baseUrl}}/tasks?project_id={{projectId}}&status=&priority=
  Future<List<TaskModel>> getTasks({
    dynamic projectId,
    String? status,
    String? priority,
    int? page,
  }) async {
    final apiStatus = mapStatusToApi(status);
    final apiPriority = mapPriorityToApi(priority);

    final endpoint = ApiEndpoints.tasks(
      projectId: projectId,
      status: apiStatus,
      priority: apiPriority,
      page: page,
      includeEmptyFilterParams: true,
    );

    debugPrint(
        '📋 [TaskService] GET Tasks -> projectId: $projectId, status: "$status" ($apiStatus), priority: "$priority" ($apiPriority)');
    debugPrint('📋 [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final response = TaskListResponse.fromJson(responseMap);
      debugPrint(
          '📋 [TaskService] Successfully parsed ${response.data.length} tasks from API');
      return response.data;
    } catch (e) {
      debugPrint('❌ [TaskService] Failed to fetch tasks from $endpoint: $e');
      rethrow;
    }
  }

  /// Fetches tasks assigned to current logged-in user:
  /// GET {{baseUrl}}/tasks/mine
  Future<List<TaskModel>> getMyAssignedTasks({
    String? status,
    String? priority,
    int? page,
  }) async {
    final apiStatus = mapStatusToApi(status);
    final apiPriority = mapPriorityToApi(priority);

    final endpoint = ApiEndpoints.myAssignedTasks(
      status: apiStatus.isNotEmpty ? apiStatus : null,
      priority: apiPriority.isNotEmpty ? apiPriority : null,
      page: page,
    );

    debugPrint(
        '📋 [TaskService] GET My Assigned Tasks -> status: "$status" ($apiStatus), priority: "$priority" ($apiPriority)');
    debugPrint('📋 [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final response = TaskListResponse.fromJson(responseMap);
      debugPrint(
          '📋 [TaskService] Successfully parsed ${response.data.length} assigned tasks from API');
      return response.data;
    } catch (e) {
      debugPrint(
          '❌ [TaskService] Failed to fetch my assigned tasks from $endpoint: $e');
      rethrow;
    }
  }

  /// Creates a new task via POST {{baseUrl}}/tasks
  /// Request body:
  /// {
  ///   "project_id": 1,
  ///   "title": "Implement OAuth Google Login",
  ///   "description": "Support Sign in with Google on web and mobile client.",
  ///   "status": "todo",
  ///   "priority": "high",
  ///   "assigned_to": 2,
  ///   "deadline": "2026-09-28",
  ///   "estimated_hours": 8,
  ///   "subtasks": [
  ///     "Create Google Console project",
  ///     "Configure client ID and secret",
  ///     "Add callback route and token exchange"
  ///   ]
  /// }
  Future<Map<String, dynamic>> createTask({
    required dynamic projectId,
    required String title,
    String? description,
    String status = 'todo',
    String priority = 'medium',
    dynamic assignedTo,
    String? deadline,
    num? estimatedHours,
    List<String>? subtasks,
  }) async {
    final endpoint = ApiEndpoints.createTask;
    final apiStatus = mapStatusToApi(status);
    final apiPriority = mapPriorityToApi(priority);

    final body = <String, dynamic>{
      'project_id': projectId is int
          ? projectId
          : int.tryParse(projectId.toString()) ?? projectId,
      'title': title.trim(),
      if (description != null && description.trim().isNotEmpty)
        'description': description.trim(),
      'status': apiStatus.isNotEmpty ? apiStatus : 'todo',
      'priority': apiPriority.isNotEmpty ? apiPriority : 'medium',
      if (assignedTo != null && assignedTo.toString().isNotEmpty)
        'assigned_to': assignedTo is int
            ? assignedTo
            : int.tryParse(assignedTo.toString()) ?? assignedTo,
      if (deadline != null && deadline.trim().isNotEmpty)
        'deadline': deadline.trim(),
      if (estimatedHours != null) 'estimated_hours': estimatedHours,
      if (subtasks != null && subtasks.isNotEmpty)
        'subtasks': subtasks
            .where((s) => s.trim().isNotEmpty)
            .map((s) => s.trim())
            .toList(),
    };

    debugPrint('📝 [TaskService] POST Create Task -> $body');
    debugPrint('📝 [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.post(
        endpoint,
        body: body,
        requiresAuth: true,
      );
      debugPrint(
          '✅ [TaskService] Task created successfully: ${responseMap['message']}');
      return responseMap;
    } catch (e) {
      debugPrint('❌ [TaskService] Failed to create task: $e');
      rethrow;
    }
  }

  /// Updates task details via PUT {{baseUrl}}/tasks/{{taskId}}
  /// Payload: { "title": "...", "priority": "...", "estimated_hours": ... }
  Future<Map<String, dynamic>> updateTask({
    required dynamic taskId,
    required String title,
    required String priority,
    double? estimatedHours,
  }) async {
    final endpoint = ApiEndpoints.taskDetails(taskId);
    final apiPriority = mapPriorityToApi(priority);
    final body = <String, dynamic>{
      'title': title.trim(),
      'priority':
          apiPriority.isNotEmpty ? apiPriority : priority.toLowerCase().trim(),
      if (estimatedHours != null) 'estimated_hours': estimatedHours,
    };

    debugPrint('📝 [TaskService] PUT updateTask #$taskId -> $body');
    debugPrint('📝 [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.put(
        endpoint,
        body: body,
        requiresAuth: true,
      );
      debugPrint('✅ [TaskService] Task #$taskId updated successfully');
      return responseMap;
    } catch (e) {
      debugPrint('❌ [TaskService] Failed to update task #$taskId: $e');
      rethrow;
    }
  }

  /// Updates task status via PUT {{baseUrl}}/tasks/{{taskId}}/status
  /// Payload: { "status": "completed", "position": 1 }
  Future<Map<String, dynamic>> updateTaskStatus({
    required dynamic taskId,
    required String status,
    int position = 0,
  }) async {
    final apiStatus = mapStatusToApi(status);
    final endpoint = ApiEndpoints.updateTaskStatus(taskId);
    final body = <String, dynamic>{
      'status': apiStatus.isNotEmpty ? apiStatus : status.toLowerCase().trim(),
      'position': position,
    };

    debugPrint('📋 [TaskService] PUT updateTaskStatus #$taskId -> $body');
    debugPrint('📋 [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.put(
        endpoint,
        body: body,
        requiresAuth: true,
      );
      debugPrint(
          '✅ [TaskService] Task #$taskId status updated successfully to "$apiStatus"');
      return responseMap;
    } catch (e) {
      debugPrint('❌ [TaskService] Failed to update task #$taskId status: $e');
      rethrow;
    }
  }

  /// Logs time spent on a task via POST {{baseUrl}}/tasks/{{taskId}}/time
  /// Payload: { "hours": 2.5 }
  Future<Map<String, dynamic>> logTaskTime({
    required dynamic taskId,
    required double hours,
  }) async {
    final endpoint = ApiEndpoints.logTaskTime(taskId);
    final body = <String, dynamic>{'hours': hours};

    debugPrint('⏱️ [TaskService] POST logTaskTime #$taskId -> $body');
    debugPrint('⏱️ [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.post(
        endpoint,
        body: body,
        requiresAuth: true,
      );
      debugPrint('✅ [TaskService] Logged $hours hours to Task #$taskId');
      return responseMap;
    } catch (e) {
      debugPrint('❌ [TaskService] Failed to log time to task #$taskId: $e');
      rethrow;
    }
  }

  /// Deletes task via DELETE {{baseUrl}}/tasks/{{taskId}}
  Future<Map<String, dynamic>> deleteTask(dynamic taskId) async {
    final endpoint = ApiEndpoints.taskDetails(taskId);

    debugPrint('🗑️ [TaskService] DELETE Task #$taskId');
    debugPrint('🗑️ [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.delete(
        endpoint,
        requiresAuth: true,
      );
      debugPrint('✅ [TaskService] Task #$taskId deleted successfully');
      return responseMap;
    } catch (e) {
      debugPrint('❌ [TaskService] Failed to delete task #$taskId: $e');
      rethrow;
    }
  }

  /// Bulk updates tasks via PUT {{baseUrl}}/tasks/bulk-update
  /// Payload: { "ids": [3, 2], "status": "completed", "priority": "high" }
  Future<Map<String, dynamic>> bulkUpdateTasks({
    required List<dynamic> ids,
    String? status,
    String? priority,
  }) async {
    final endpoint = ApiEndpoints.bulkUpdateTasks;
    final apiStatus = mapStatusToApi(status);
    final apiPriority = mapPriorityToApi(priority);

    final parsedIds =
        ids.map((id) => int.tryParse(id.toString()) ?? id).toList();

    final body = <String, dynamic>{
      'ids': parsedIds,
      if (apiStatus.isNotEmpty) 'status': apiStatus,
      if (apiPriority.isNotEmpty) 'priority': apiPriority,
    };

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('🚀 [TaskService] BULK UPDATE TASKS API REQUEST');
    debugPrint('🌐 Method & URL: POST $endpoint');
    debugPrint('📦 Payload: $body');
    debugPrint('🔢 Target Task IDs (${parsedIds.length}): $parsedIds');
    if (apiStatus.isNotEmpty) debugPrint('🏷️ Target Status: $apiStatus');
    if (apiPriority.isNotEmpty) debugPrint('⚡ Target Priority: $apiPriority');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final responseMap = await ApiClient.post(
        endpoint,
        body: body,
        requiresAuth: true,
      );
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('✅ [TaskService] BULK UPDATE TASKS SUCCESS RESPONSE');
      debugPrint('📩 API Message: "${responseMap['message']}"');
      debugPrint('📊 API Data: ${responseMap['data']}');
      debugPrint('📄 Full Response Map: $responseMap');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      return responseMap;
    } on AppException catch (e) {
      if (e is NotFoundException ||
          e.statusCode == 404 ||
          e.statusCode == 405) {
        try {
          debugPrint(
              '🔄 [TaskService] POST returned ${e.statusCode}, attempting PUT fallback on $endpoint');
          final putResp = await ApiClient.put(
            endpoint,
            body: body,
            requiresAuth: true,
          );
          debugPrint(
              '✅ [TaskService] PUT fallback for bulk update succeeded: $putResp');
          return putResp;
        } catch (putError) {
          debugPrint('⚠️ [TaskService] PUT fallback also failed: $putError');
        }
      }
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [TaskService] BULK UPDATE TASKS FAILED');
      debugPrint('💥 Error details: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    } catch (e) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [TaskService] BULK UPDATE TASKS FAILED');
      debugPrint('💥 Error details: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    }
  }

  /// Bulk deletes tasks via POST {{baseUrl}}/tasks/bulk-delete
  /// Payload: { "ids": [3, 4] }
  Future<Map<String, dynamic>> bulkDeleteTasks({
    required List<dynamic> ids,
  }) async {
    final endpoint = ApiEndpoints.bulkDeleteTasks;
    final parsedIds =
        ids.map((id) => int.tryParse(id.toString()) ?? id).toList();

    final body = <String, dynamic>{
      'ids': parsedIds,
    };

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('🗑️ [TaskService] BULK DELETE TASKS API REQUEST');
    debugPrint('🌐 Method & URL: POST $endpoint');
    debugPrint('📦 Payload: $body');
    debugPrint('🔢 Target Task IDs (${parsedIds.length}): $parsedIds');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final responseMap = await ApiClient.post(
        endpoint,
        body: body,
        requiresAuth: true,
      );
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('✅ [TaskService] BULK DELETE TASKS SUCCESS RESPONSE');
      debugPrint('📩 API Message: "${responseMap['message']}"');
      debugPrint('📊 API Data: ${responseMap['data']}');
      debugPrint('📄 Full Response Map: $responseMap');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      return responseMap;
    } on AppException catch (e) {
      if (e is NotFoundException ||
          e.statusCode == 404 ||
          e.statusCode == 405) {
        try {
          debugPrint(
              '🔄 [TaskService] POST returned ${e.statusCode}, attempting DELETE fallback on $endpoint');
          final delResp = await ApiClient.delete(
            endpoint,
            body: body,
            requiresAuth: true,
          );
          debugPrint(
              '✅ [TaskService] DELETE fallback for bulk delete succeeded: $delResp');
          return delResp;
        } catch (postError) {
          debugPrint(
              '⚠️ [TaskService] DELETE fallback also failed: $postError');
        }
      }
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [TaskService] BULK DELETE TASKS FAILED');
      debugPrint('💥 Error details: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    } catch (e) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [TaskService] BULK DELETE TASKS FAILED');
      debugPrint('💥 Error details: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    }
  }

  /// Fetches complete task details: GET {{baseUrl}}/tasks/{{taskId}}
  Future<TaskDetailsData> getTaskDetails(dynamic taskId) async {
    final endpoint = ApiEndpoints.taskDetails(taskId);

    debugPrint('📋 [TaskService] GET Task Details for #$taskId');
    debugPrint('📋 [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final detailsData = TaskDetailsData.fromJson(responseMap);
      debugPrint(
          '✅ [TaskService] Parsed details for task "${detailsData.task.title}" with ${detailsData.task.subtasks.length} subtasks and ${detailsData.task.comments.length} comments');
      return detailsData;
    } catch (e) {
      debugPrint(
          '❌ [TaskService] Failed to fetch task details for #$taskId from $endpoint: $e');
      rethrow;
    }
  }

  /// Adds a new comment to a task: POST {{baseUrl}}/tasks/{{taskId}}/comments
  Future<TaskCommentItem> addComment(dynamic taskId, String body) async {
    final endpoint = ApiEndpoints.taskComments(taskId);

    debugPrint('💬 [TaskService] POST Comment to Task #$taskId: "$body"');
    debugPrint('💬 [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.post(
        endpoint,
        body: {'body': body},
        requiresAuth: true,
      );

      final dynamic commentData =
          responseMap.containsKey('data') ? responseMap['data'] : responseMap;

      debugPrint('✅ [TaskService] Comment added successfully to Task #$taskId');
      return TaskCommentItem.fromJson(
        commentData is Map<String, dynamic> ? commentData : responseMap,
      );
    } catch (e) {
      debugPrint('❌ [TaskService] Failed to post comment to #$taskId: $e');
      rethrow;
    }
  }

  /// Adds a new subtask to a task: POST {{baseUrl}}/tasks/{{taskId}}/subtasks
  /// Payload: { "title": "Write feature tests for Google OAuth" }
  Future<TaskSubtaskItem> addSubtask(dynamic taskId, String title) async {
    final endpoint = ApiEndpoints.taskSubtasks(taskId);
    final body = {'title': title.trim()};

    debugPrint('📋 [TaskService] POST addSubtask to Task #$taskId: $body');
    debugPrint('📋 [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.post(
        endpoint,
        body: body,
        requiresAuth: true,
      );
      final dynamic subtaskData =
          responseMap.containsKey('data') ? responseMap['data'] : responseMap;

      debugPrint('✅ [TaskService] Subtask added successfully to Task #$taskId');
      return TaskSubtaskItem.fromJson(
        subtaskData is Map<String, dynamic> ? subtaskData : responseMap,
      );
    } catch (e) {
      debugPrint('❌ [TaskService] Failed to add subtask to #$taskId: $e');
      rethrow;
    }
  }

  /// Updates a subtask: PUT {{baseUrl}}/subtasks/{{subtaskId}}
  /// Payload: { "title": "...", "is_completed": true }
  Future<TaskSubtaskItem> updateSubtask(
    dynamic subtaskId, {
    String? title,
    bool? isCompleted,
  }) async {
    final endpoint = ApiEndpoints.subtaskDetails(subtaskId);
    final body = <String, dynamic>{
      if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
      if (isCompleted != null) 'is_completed': isCompleted,
    };

    debugPrint('📋 [TaskService] PUT updateSubtask #$subtaskId: $body');
    debugPrint('📋 [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.put(
        endpoint,
        body: body,
        requiresAuth: true,
      );
      final dynamic subtaskData =
          responseMap.containsKey('data') ? responseMap['data'] : responseMap;

      debugPrint('✅ [TaskService] Subtask #$subtaskId updated successfully');
      return TaskSubtaskItem.fromJson(
        subtaskData is Map<String, dynamic> ? subtaskData : responseMap,
      );
    } catch (e) {
      debugPrint('❌ [TaskService] Failed to update subtask #$subtaskId: $e');
      rethrow;
    }
  }

  /// Deletes a subtask: DELETE {{baseUrl}}/subtasks/{{subtaskId}}
  Future<Map<String, dynamic>> deleteSubtask(dynamic subtaskId) async {
    final endpoint = ApiEndpoints.subtaskDetails(subtaskId);

    debugPrint('🗑️ [TaskService] DELETE Subtask #$subtaskId');
    debugPrint('🗑️ [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.delete(
        endpoint,
        requiresAuth: true,
      );
      debugPrint('✅ [TaskService] Subtask #$subtaskId deleted successfully');
      return responseMap;
    } catch (e) {
      debugPrint('❌ [TaskService] Failed to delete subtask #$subtaskId: $e');
      rethrow;
    }
  }

  /// Toggles subtask completion status: PUT {{baseUrl}}/subtasks/{{subtaskId}}
  Future<void> toggleSubtask(dynamic subtaskId, bool isCompleted) async {
    await updateSubtask(subtaskId, isCompleted: isCompleted);
  }

  /// Fetches comments for a task: GET {{baseUrl}}/tasks/{{taskId}}/comments
  Future<List<TaskCommentItem>> getTaskComments(dynamic taskId) async {
    final endpoint = ApiEndpoints.taskComments(taskId);

    debugPrint('💬 [TaskService] GET task comments #$taskId');
    debugPrint('💬 [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final rawData = responseMap['data'];
      final List<TaskCommentItem> comments = [];

      if (rawData is List) {
        for (final item in rawData) {
          if (item is Map<String, dynamic>) {
            comments.add(TaskCommentItem.fromJson(item));
          }
        }
      }
      debugPrint(
          '✅ [TaskService] Loaded ${comments.length} comments for Task #$taskId');
      return comments;
    } catch (e) {
      debugPrint(
          '❌ [TaskService] Failed to fetch comments for Task #$taskId: $e');
      rethrow;
    }
  }

  /// Posts a comment to a task: POST {{baseUrl}}/tasks/{{taskId}}/comments
  /// Payload: { "body": "PR is up! @user please check the UI layout." }
  Future<Map<String, dynamic>> postTaskComment({
    required dynamic taskId,
    required String body,
  }) async {
    final endpoint = ApiEndpoints.taskComments(taskId);
    final payload = <String, dynamic>{'body': body.trim()};

    debugPrint('💬 [TaskService] POST task comment #$taskId -> $payload');
    debugPrint('💬 [TaskService] Endpoint: $endpoint');

    try {
      final responseMap = await ApiClient.post(
        endpoint,
        body: payload,
        requiresAuth: true,
      );
      debugPrint(
          '✅ [TaskService] Comment posted successfully: ${responseMap['message']}');
      return responseMap;
    } catch (e) {
      debugPrint('❌ [TaskService] Failed to post comment on Task #$taskId: $e');
      rethrow;
    }
  }
}
