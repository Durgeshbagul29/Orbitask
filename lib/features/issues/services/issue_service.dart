import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:projectchat/core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/error/app_exception.dart';
import '../models/issue_model.dart';
import '../models/issue_details_model.dart';

/// Service executing Issue and Bug Tracking API operations
class IssueService {
  const IssueService();

  /// Normalizes quick filter for the API query
  static String mapQuickFilterToApi(String? filter) {
    if (filter == null ||
        filter.trim().isEmpty ||
        filter.toLowerCase() == 'all') {
      return '';
    }
    final clean = filter.toLowerCase().trim();
    switch (clean) {
      case 'critical':
        return 'critical';
      case 'mine':
      case 'assigned_to_me':
      case 'my issues':
        return 'mine';
      case 'triage':
      case 'triaging':
        return 'triage';
      case 'resolved':
      case 'closed':
        return 'resolved';
      default:
        return clean;
    }
  }

  /// Normalizes status for API query
  static String mapStatusToApi(String? status) {
    if (status == null ||
        status.trim().isEmpty ||
        status.toLowerCase() == 'all') {
      return '';
    }
    switch (status.toLowerCase().trim()) {
      case 'open':
        return 'open';
      case 'triaging':
      case 'triage':
        return 'triaging';
      case 'in progress':
      case 'in_progress':
        return 'in_progress';
      case 'resolved':
        return 'resolved';
      case 'closed':
        return 'closed';
      default:
        return status.toLowerCase().trim().replaceAll(' ', '_');
    }
  }

  /// Normalizes priority for API query
  static String mapPriorityToApi(String? priority) {
    if (priority == null ||
        priority.trim().isEmpty ||
        priority.toLowerCase() == 'all') {
      return '';
    }
    return priority.toLowerCase().trim();
  }

  /// Fetches issues from the OrbiTask backend:
  /// GET {{baseUrl}}/issues?project_id={{projectId}}&quick_filter=critical
  Future<IssuesResponseData> getIssues({
    dynamic projectId,
    String? quickFilter,
    String? status,
    String? priority,
    int? page,
  }) async {
    final apiQuickFilter = mapQuickFilterToApi(quickFilter);
    final apiStatus = mapStatusToApi(status);
    final apiPriority = mapPriorityToApi(priority);

    final endpoint = ApiEndpoints.issues(
      projectId: projectId,
      quickFilter: apiQuickFilter,
      status: apiStatus,
      priority: apiPriority,
      page: page,
    );

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('🐛 [IssueService] GET Issues API REQUEST');
    debugPrint('🌐 Endpoint: $endpoint');
    debugPrint('   - ProjectId: $projectId');
    debugPrint('   - QuickFilter: "$apiQuickFilter"');
    debugPrint('   - Status: "$apiStatus"');
    debugPrint('   - Priority: "$apiPriority"');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);

      // Pretty print the entire response for debugging
      debugPrint('📥 [IssueService] Issues API Response:');
      try {
        const encoder = JsonEncoder.withIndent('  ');
        debugPrint(encoder.convert(responseMap));
      } catch (_) {
        debugPrint('$responseMap');
      }

      final success = responseMap['success'] == true;
      if (!success) {
        final message =
            responseMap['message']?.toString() ?? 'Failed to retrieve issues';
        throw AppException(message: message);
      }

      final dataMap = responseMap['data'] as Map<String, dynamic>?;
      final parsedData = IssuesResponseData.fromJson(dataMap);

      debugPrint(
          '✅ [IssueService] Successfully fetched ${parsedData.issues.length} issues');
      debugPrint(
          '   - Pipeline: Open: ${parsedData.pipeline.open}, Triaging: ${parsedData.pipeline.triaging}, InProgress: ${parsedData.pipeline.inProgress}, Resolved: ${parsedData.pipeline.resolved}, Closed: ${parsedData.pipeline.closed}');
      debugPrint(
          '   - KPIs: Total: ${parsedData.kpis.total}, Critical: ${parsedData.kpis.critical}, Mine: ${parsedData.kpis.assignedToMe}, Resolution Rate: ${parsedData.kpis.resolutionRate}%');

      return parsedData;
    } catch (e) {
      debugPrint('❌ [IssueService] Failed to retrieve issues: $e');
      rethrow;
    }
  }

  /// Fetches details for a specific issue:
  /// GET {{baseUrl}}/issues/{{issueId}}
  Future<IssueDetailsData> getIssueDetails(dynamic issueId) async {
    final endpoint = ApiEndpoints.issueDetails(issueId);

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('🐛 [IssueService] GET Issue Details API REQUEST');
    debugPrint('🌐 Endpoint: $endpoint (Issue ID: #$issueId)');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);

      // Pretty print the entire response for debugging
      debugPrint('📥 [IssueService] Issue #$issueId Details API Response:');
      try {
        const encoder = JsonEncoder.withIndent('  ');
        debugPrint(encoder.convert(responseMap));
      } catch (_) {
        debugPrint('$responseMap');
      }

      final success = responseMap['success'] == true;
      if (!success) {
        final message = responseMap['message']?.toString() ??
            'Failed to retrieve issue details';
        throw AppException(message: message);
      }

      final dataMap = responseMap['data'] as Map<String, dynamic>?;
      if (dataMap == null) {
        throw const AppException(message: 'No data returned for issue details');
      }

      final parsedData = IssueDetailsData.fromJson(dataMap);
      debugPrint(
          '✅ [IssueService] Successfully parsed Issue #${parsedData.issue.id} with ${parsedData.comments.length} comments and ${parsedData.activityLogs.length} activity logs');
      return parsedData;
    } catch (e) {
      debugPrint(
          '❌ [IssueService] Failed to retrieve issue details for #$issueId: $e');
      rethrow;
    }
  }

  /// Reports a new issue to POST /issues
  Future<Map<String, dynamic>> reportIssue({
    required dynamic projectId,
    required String title,
    String description = '',
    String status = 'open',
    String priority = 'medium',
    dynamic assignedTo,
    String? stepsToReproduce,
    String? environment,
    List<dynamic>? labels,
  }) async {
    final endpoint = ApiEndpoints.reportIssue;
    final payload = <String, dynamic>{
      'project_id': projectId,
      'title': title.trim(),
      'description': description.trim(),
      'status': status.trim().toLowerCase(),
      'priority': mapPriorityToApi(priority),
      if (assignedTo != null) 'assigned_to': assignedTo,
      if (stepsToReproduce != null && stepsToReproduce.trim().isNotEmpty)
        'steps_to_reproduce': stepsToReproduce.trim(),
      if (environment != null && environment.trim().isNotEmpty)
        'environment': environment.trim(),
      if (labels != null && labels.isNotEmpty) 'labels': labels,
    };

    debugPrint('🐛 [IssueService] POST Report Issue: $endpoint');
    debugPrint('📦 Payload: $payload');

    final responseMap = await ApiClient.post(
      endpoint,
      body: payload,
      requiresAuth: true,
    );

    debugPrint('📥 [IssueService] Report Issue Response:');
    try {
      const encoder = JsonEncoder.withIndent('  ');
      debugPrint(encoder.convert(responseMap));
    } catch (_) {
      debugPrint('$responseMap');
    }

    final success = responseMap['success'] == true;
    if (!success) {
      final message =
          responseMap['message']?.toString() ?? 'Failed to report issue';
      throw AppException(message: message);
    }

    final data = responseMap['data'] as Map<String, dynamic>? ?? responseMap;
    final issueJson =
        data['issue'] is Map<String, dynamic> ? data['issue'] : data;
    final issue = IssueModel.fromJson(issueJson as Map<String, dynamic>);
    final message =
        responseMap['message']?.toString() ?? 'Issue reported successfully';

    return {
      'issue': issue,
      'message': message,
      'data': data,
    };
  }

  /// Posts a comment on an issue: POST /issues/{issueId}/comments
  Future<IssueComment> postComment({
    required dynamic issueId,
    required String body,
  }) async {
    final endpoint = ApiEndpoints.issueComments(issueId);
    final payload = {'body': body.trim()};

    debugPrint('💬 [IssueService] POST Comment on Issue #$issueId');
    debugPrint('🌐 Endpoint: $endpoint');
    debugPrint('📦 Payload: $payload');

    final responseMap = await ApiClient.post(
      endpoint,
      body: payload,
      requiresAuth: true,
    );

    debugPrint('📥 [IssueService] Post Comment Response:');
    try {
      const encoder = JsonEncoder.withIndent('  ');
      debugPrint(encoder.convert(responseMap));
    } catch (_) {
      debugPrint('$responseMap');
    }

    final success = responseMap['success'] == true;
    if (!success) {
      final message =
          responseMap['message']?.toString() ?? 'Failed to post comment';
      throw AppException(message: message);
    }

    final data = responseMap['data'] as Map<String, dynamic>? ?? responseMap;
    final commentJson =
        data['comment'] is Map<String, dynamic> ? data['comment'] : data;
    return IssueComment.fromJson(commentJson as Map<String, dynamic>);
  }

  /// Updates an issue's status, priority, etc.: PUT /issues/{issueId}
  Future<IssueModel> updateIssue({
    required dynamic issueId,
    String? status,
    String? priority,
  }) async {
    final endpoint = ApiEndpoints.issueDetails(issueId);
    final payload = <String, dynamic>{
      if (status != null && status.isNotEmpty) 'status': mapStatusToApi(status),
      if (priority != null && priority.isNotEmpty)
        'priority': mapPriorityToApi(priority),
    };

    debugPrint('🔄 [IssueService] PUT Update Issue #$issueId: $endpoint');
    debugPrint('📦 Payload: $payload');

    final responseMap = await ApiClient.put(
      endpoint,
      body: payload,
      requiresAuth: true,
    );

    debugPrint('📥 [IssueService] Update Issue Response:');
    try {
      const encoder = JsonEncoder.withIndent('  ');
      debugPrint(encoder.convert(responseMap));
    } catch (_) {
      debugPrint('$responseMap');
    }

    final success = responseMap['success'] == true;
    if (!success) {
      final message =
          responseMap['message']?.toString() ?? 'Failed to update issue';
      throw AppException(message: message);
    }

    final data = responseMap['data'] as Map<String, dynamic>? ?? responseMap;
    final issueJson =
        data['issue'] is Map<String, dynamic> ? data['issue'] : data;
    return IssueModel.fromJson(issueJson as Map<String, dynamic>);
  }

  /// Retrieves audit history for an issue: GET /issues/{issueId}/history
  Future<List<IssueActivityLog>> getIssueHistory(dynamic issueId) async {
    final endpoint = ApiEndpoints.issueHistory(issueId);

    debugPrint('📜 [IssueService] GET Issue History: $endpoint');

    final responseMap = await ApiClient.get(endpoint, requiresAuth: true);

    debugPrint('📥 [IssueService] Issue History Response:');
    try {
      const encoder = JsonEncoder.withIndent('  ');
      debugPrint(encoder.convert(responseMap));
    } catch (_) {
      debugPrint('$responseMap');
    }

    final success = responseMap['success'] == true;
    if (!success) {
      final message = responseMap['message']?.toString() ??
          'Failed to retrieve issue history';
      throw AppException(message: message);
    }

    final rawData = responseMap['data'];
    final List<IssueActivityLog> logs = [];
    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map<String, dynamic>) {
          logs.add(IssueActivityLog.fromJson(item));
        }
      }
    }
    return logs;
  }

  /// Retrieves comments for an issue: GET /issues/{issueId}/comments
  Future<List<IssueComment>> getIssueComments(dynamic issueId) async {
    final endpoint = ApiEndpoints.issueComments(issueId);

    debugPrint('💬 [IssueService] GET Issue Comments: $endpoint');

    final responseMap = await ApiClient.get(endpoint, requiresAuth: true);

    debugPrint('📥 [IssueService] Issue Comments Response:');
    try {
      const encoder = JsonEncoder.withIndent('  ');
      debugPrint(encoder.convert(responseMap));
    } catch (_) {
      debugPrint('$responseMap');
    }

    final success = responseMap['success'] == true;
    if (!success) {
      final message = responseMap['message']?.toString() ??
          'Failed to retrieve issue comments';
      throw AppException(message: message);
    }

    final rawData = responseMap['data'];
    final List<IssueComment> comments = [];
    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map<String, dynamic>) {
          comments.add(IssueComment.fromJson(item));
        }
      }
    }
    return comments;
  }

  /// Deletes an issue: DELETE /issues/{issueId}
  Future<bool> deleteIssue(dynamic issueId) async {
    final endpoint = ApiEndpoints.issueDetails(issueId);

    debugPrint('🗑️ [IssueService] DELETE Issue #$issueId: $endpoint');

    final responseMap = await ApiClient.delete(endpoint, requiresAuth: true);

    debugPrint('📥 [IssueService] Delete Issue Response:');
    try {
      const encoder = JsonEncoder.withIndent('  ');
      debugPrint(encoder.convert(responseMap));
    } catch (_) {
      debugPrint('$responseMap');
    }

    final success = responseMap['success'] == true;
    if (!success) {
      final message =
          responseMap['message']?.toString() ?? 'Failed to delete issue';
      throw AppException(message: message);
    }
    return true;
  }

  /// Bulk updates issues via POST {{baseUrl}}/issues/bulk-update
  /// Payload: { "ids": [1, 2], "status": "resolved" }
  Future<Map<String, dynamic>> bulkUpdateIssues({
    required List<dynamic> ids,
    String? status,
    String? priority,
  }) async {
    final endpoint = ApiEndpoints.bulkUpdateIssues;
    final apiStatus = mapStatusToApi(status);
    final apiPriority = mapPriorityToApi(priority);

    final parsedIds =
        ids.map((id) => int.tryParse(id.toString()) ?? id).toList();

    final body = <String, dynamic>{
      'ids': parsedIds,
      if (apiStatus.isNotEmpty) 'status': apiStatus,
      if (apiPriority.isNotEmpty) 'priority': apiPriority,
    };

    debugPrint('🚀 [IssueService] BULK UPDATE ISSUES API REQUEST');
    debugPrint('🌐 Method & URL: POST $endpoint');
    debugPrint('📦 Payload: $body');

    try {
      final responseMap = await ApiClient.post(
        endpoint,
        body: body,
        requiresAuth: true,
      );
      debugPrint(
          '✅ [IssueService] BULK UPDATE ISSUES SUCCESS RESPONSE: $responseMap');
      return responseMap;
    } on AppException catch (e) {
      if (e is NotFoundException ||
          e.statusCode == 404 ||
          e.statusCode == 405) {
        try {
          debugPrint(
              '🔄 [IssueService] POST returned ${e.statusCode}, attempting PUT fallback on $endpoint');
          final putResp = await ApiClient.put(
            endpoint,
            body: body,
            requiresAuth: true,
          );
          debugPrint(
              '✅ [IssueService] PUT fallback for bulk update succeeded: $putResp');
          return putResp;
        } catch (putError) {
          debugPrint('⚠️ [IssueService] PUT fallback also failed: $putError');
        }
      }
      debugPrint('❌ [IssueService] BULK UPDATE ISSUES FAILED: $e');
      rethrow;
    } catch (e) {
      debugPrint('❌ [IssueService] BULK UPDATE ISSUES FAILED: $e');
      rethrow;
    }
  }

  /// Bulk deletes issues via POST {{baseUrl}}/issues/bulk-delete
  /// Payload: { "ids": [999, 1000] }
  Future<Map<String, dynamic>> bulkDeleteIssues({
    required List<dynamic> ids,
  }) async {
    final endpoint = ApiEndpoints.bulkDeleteIssues;
    final parsedIds =
        ids.map((id) => int.tryParse(id.toString()) ?? id).toList();

    final body = <String, dynamic>{
      'ids': parsedIds,
    };

    debugPrint('🗑️ [IssueService] BULK DELETE ISSUES API REQUEST');
    debugPrint('🌐 Method & URL: POST $endpoint');
    debugPrint('📦 Payload: $body');

    try {
      final responseMap = await ApiClient.post(
        endpoint,
        body: body,
        requiresAuth: true,
      );
      debugPrint(
          '✅ [IssueService] BULK DELETE ISSUES SUCCESS RESPONSE: $responseMap');
      return responseMap;
    } on AppException catch (e) {
      if (e is NotFoundException ||
          e.statusCode == 404 ||
          e.statusCode == 405) {
        try {
          debugPrint(
              '🔄 [IssueService] POST returned ${e.statusCode}, attempting DELETE fallback on $endpoint');
          final deleteResp = await ApiClient.delete(
            endpoint,
            body: body,
            requiresAuth: true,
          );
          debugPrint(
              '✅ [IssueService] DELETE fallback for bulk delete succeeded: $deleteResp');
          return deleteResp;
        } catch (delError) {
          debugPrint(
              '⚠️ [IssueService] DELETE fallback also failed: $delError');
        }
      }
      debugPrint('❌ [IssueService] BULK DELETE ISSUES FAILED: $e');
      rethrow;
    } catch (e) {
      debugPrint('❌ [IssueService] BULK DELETE ISSUES FAILED: $e');
      rethrow;
    }
  }
}
