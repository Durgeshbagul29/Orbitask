/// OrbiTask / SaraChat API Endpoints and Configuration Constants
/// Generated and structured directly from OrbiTask_API.postman_collection.json (v1)
library;

import 'package:sarachat/core/config/env.dart';

class ApiConfig {
  ApiConfig._();

  /// Base domain and API Base URL pointing to the OrbiTask / ProjectChat backend
  static const String domain = Env.domain;
  static const String defaultBaseUrl = Env.baseUrl;
  static const String localBaseUrl = 'http://127.0.0.1:8000/api/v1';
  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:8000/api/v1';

  /// Active Base URL (can be swapped at runtime if needed)
  static String baseUrl = defaultBaseUrl;

  /// API Version
  static const String apiVersion = 'v1';

  /// Request Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// Standard Headers
  static const String headerAccept = 'Accept';
  static const String headerContentType = 'Content-Type';
  static const String headerAuthorization = 'Authorization';
  static const String contentTypeJson = 'application/json';
  static const String contentTypeMultipart = 'multipart/form-data';

  /// Helper to generate common request headers
  static Map<String, String> getHeaders({String? token, bool isJson = true}) {
    final headers = <String, String>{
      headerAccept: contentTypeJson,
      if (isJson) headerContentType: contentTypeJson,
    };
    if (token != null && token.isNotEmpty) {
      headers[headerAuthorization] = 'Bearer $token';
    }
    return headers;
  }
}

/// Comprehensive API Endpoints matching all 16 Postman Collection Modules
class ApiEndpoints {
  ApiEndpoints._();

  static String get _base => ApiConfig.baseUrl;

  // Broadcasting auth endpoint for Pusher private/presence channel authentication
  // POST https://domain.com/api/broadcasting/auth
  static String get broadcastingAuth =>
      '${ApiConfig.domain}/api/broadcasting/auth';

  // ==========================================
  // Pusher Credentials (from mobile guide)
  // ==========================================
  static const String pusherAppKey = Env.pusherKey;
  static const String pusherCluster = Env.pusherCluster;

  // ==========================================
  // 1. Authentication & Onboarding
  // ==========================================
  static String get login => '$_base/auth/login';
  static String get me => '$_base/auth/me';
  static String inspectInvitation(String inviteToken) =>
      '$_base/auth/invitations/$inviteToken';
  static String acceptInvitation(String inviteToken) =>
      '$_base/auth/invitations/$inviteToken';
  static String get forgotPassword => '$_base/auth/forgot-password';
  static String get resetPassword => '$_base/auth/reset-password';
  static String get logout => '$_base/auth/logout';
  static String get logoutAll => '$_base/auth/logout-all';

  // ==========================================
  // 2. Dashboard & Global Search
  // ==========================================
  static String get dashboard => '$_base/dashboard';
  static String search({required String query}) =>
      '$_base/search?q=${Uri.encodeQueryComponent(query)}';

  // ==========================================
  // 3. Knowledge Base & Wiki
  // ==========================================
  static String get globalWikiHub => '$_base/wiki';
  static String projectWiki(dynamic projectId) =>
      '$_base/projects/$projectId/wiki';
  static String wikiPageDetails(dynamic projectId, dynamic wikiPageId) =>
      '$_base/projects/$projectId/wiki/$wikiPageId';
  static String togglePinWikiPage(dynamic projectId, dynamic wikiPageId) =>
      '$_base/projects/$projectId/wiki/$wikiPageId/pin';
  static String toggleLockWikiPage(dynamic projectId, dynamic wikiPageId) =>
      '$_base/projects/$projectId/wiki/$wikiPageId/lock';
  static String wikiPageRevisions(dynamic projectId, dynamic wikiPageId) =>
      '$_base/projects/$projectId/wiki/$wikiPageId/revisions';
  static String restoreWikiRevision(
          dynamic projectId, dynamic wikiPageId, dynamic revisionId) =>
      '$_base/projects/$projectId/wiki/$wikiPageId/revisions/$revisionId/restore';

  // ==========================================
  // 4. Projects & Members
  // ==========================================
  static String projects({String? status}) {
    if (status != null && status.isNotEmpty) {
      return '$_base/projects?status=${Uri.encodeQueryComponent(status)}';
    }
    return '$_base/projects';
  }

  static String projectDetails(dynamic projectId) =>
      '$_base/projects/$projectId';
  static String deleteProject(dynamic projectId) =>
      '$_base/projects/$projectId';
  static String updateProjectProgress(dynamic projectId) =>
      '$_base/projects/$projectId/progress';
  static String projectMembers(dynamic projectId) =>
      '$_base/projects/$projectId/members';
  static String removeProjectMember(dynamic projectId, dynamic userId) =>
      '$_base/projects/$projectId/members/$userId';
  static String availableMembersToAdd(dynamic projectId) =>
      '$_base/projects/$projectId/available-members';

  // ==========================================
  // 5. Project Chat & Messages
  // ==========================================
  static String projectMessages(dynamic projectId, {int? perPage, int? page}) {
    final params = <String>[];
    if (perPage != null) params.add('per_page=$perPage');
    if (page != null) params.add('page=$page');
    final query = params.isNotEmpty ? '?${params.join('&')}' : '';
    return '$_base/projects/$projectId/messages$query';
  }

  static String voteChatPoll(dynamic messageId) =>
      '$_base/messages/$messageId/poll-vote';
  static String reactMessage(dynamic messageId) =>
      '$_base/messages/$messageId/react';
  static String togglePinMessage(dynamic messageId) =>
      '$_base/messages/$messageId/pin';
  static String convertMessageToTask(dynamic messageId) =>
      '$_base/messages/$messageId/convert-task';
  static String messageDetails(dynamic messageId) =>
      '$_base/messages/$messageId';
  static String updateMessage(dynamic messageId) =>
      '$_base/messages/$messageId';
  static String deleteMessage(dynamic messageId) =>
      '$_base/messages/$messageId';

  // ==========================================
  // 6. Direct Messages (DMs)
  // ==========================================
  static String get dmConversations => '$_base/dm/conversations';
  static String dmHistory(dynamic userId, {int? limit, dynamic beforeId}) {
    final params = <String>[];
    if (limit != null) params.add('limit=$limit');
    if (beforeId != null) params.add('before_id=$beforeId');
    final query = params.isNotEmpty ? '?${params.join('&')}' : '';
    return '$_base/dm/$userId$query';
  }

  static String sendDirectMessage(dynamic userId) => '$_base/dm/$userId';
  static String voteDmPoll(dynamic messageId) =>
      '$_base/dm/messages/$messageId/poll-vote';
  static String markDmMessagesRead(dynamic userId) => '$_base/dm/$userId/read';
  static String searchDmHistory(dynamic userId, {required String query}) =>
      '$_base/dm/$userId/search?q=${Uri.encodeQueryComponent(query)}';
  static String updateDirectMessage(dynamic messageId) =>
      '$_base/dm/message/$messageId';
  static String deleteDirectMessage(dynamic messageId) =>
      '$_base/dm/message/$messageId';

  // ==========================================
  // 7. Tasks & Subtasks
  // ==========================================
  static String tasks({
    dynamic projectId,
    String? status,
    String? priority,
    int? page,
    bool includeEmptyFilterParams = true,
  }) {
    final params = <String>[];
    if (projectId != null &&
        projectId.toString().isNotEmpty &&
        projectId.toString().toLowerCase() != 'all') {
      params.add('project_id=$projectId');
    } else {
      params.add('project_id=');
    }

    // When filter is All or empty, send blank parameter e.g. status=
    if (status != null && status.isNotEmpty && status.toLowerCase() != 'all') {
      params.add('status=${Uri.encodeQueryComponent(status)}');
    } else if (includeEmptyFilterParams) {
      params.add('status=');
    }

    // When filter is All or empty, send blank parameter e.g. priority=
    if (priority != null &&
        priority.isNotEmpty &&
        priority.toLowerCase() != 'all') {
      params.add('priority=${Uri.encodeQueryComponent(priority)}');
    } else if (includeEmptyFilterParams) {
      params.add('priority=');
    }

    if (page != null) params.add('page=$page');
    final query = params.isNotEmpty ? '?${params.join('&')}' : '';
    return '$_base/tasks$query';
  }

  static String myAssignedTasks({
    String? status,
    String? priority,
    int? page,
  }) {
    final params = <String>[];
    if (status != null && status.isNotEmpty) {
      params.add('status=${Uri.encodeQueryComponent(status)}');
    }
    if (priority != null && priority.isNotEmpty) {
      params.add('priority=${Uri.encodeQueryComponent(priority)}');
    }
    if (page != null) params.add('page=$page');
    final query = params.isNotEmpty ? '?${params.join('&')}' : '';
    return '$_base/tasks/mine$query';
  }

  static String get myAssignedTasksEndpoint => '$_base/tasks/mine';
  static String get createTask => '$_base/tasks';
  static String taskDetails(dynamic taskId) => '$_base/tasks/$taskId';
  static String updateTaskStatus(dynamic taskId) =>
      '$_base/tasks/$taskId/status';
  static String logTaskTime(dynamic taskId) => '$_base/tasks/$taskId/time';
  static String get bulkUpdateTasks => '$_base/tasks/bulk-update';
  static String get bulkDeleteTasks => '$_base/tasks/bulk-delete';

  // Subtasks
  static String taskSubtasks(dynamic taskId) => '$_base/tasks/$taskId/subtasks';
  static String subtaskDetails(dynamic subtaskId) =>
      '$_base/subtasks/$subtaskId';

  // Task Comments & Labels
  static String taskComments(dynamic taskId) => '$_base/tasks/$taskId/comments';
  static String taskLabels(dynamic taskId) => '$_base/tasks/$taskId/labels';

  // ==========================================
  // 8. Issues & Bug Tracking
  // ==========================================
  static String issues({
    dynamic projectId,
    String? quickFilter,
    String? status,
    String? priority,
    int? page,
  }) {
    final params = <String>[];
    if (projectId != null &&
        projectId.toString().isNotEmpty &&
        projectId.toString().toLowerCase() != 'all') {
      params.add('project_id=$projectId');
    }
    if (quickFilter != null &&
        quickFilter.isNotEmpty &&
        quickFilter.toLowerCase() != 'all') {
      params.add('quick_filter=${Uri.encodeQueryComponent(quickFilter)}');
    }
    if (status != null && status.isNotEmpty && status.toLowerCase() != 'all') {
      params.add('status=${Uri.encodeQueryComponent(status)}');
    }
    if (priority != null &&
        priority.isNotEmpty &&
        priority.toLowerCase() != 'all') {
      params.add('priority=${Uri.encodeQueryComponent(priority)}');
    }
    if (page != null) params.add('page=$page');
    final query = params.isNotEmpty ? '?${params.join('&')}' : '';
    return '$_base/issues$query';
  }

  static String get reportIssue => '$_base/issues';
  static String issueDetails(dynamic issueId) => '$_base/issues/$issueId';
  static String issueHistory(dynamic issueId) =>
      '$_base/issues/$issueId/history';
  static String get bulkUpdateIssues => '$_base/issues/bulk-update';
  static String get bulkDeleteIssues => '$_base/issues/bulk-delete';
  static String issueComments(dynamic issueId) =>
      '$_base/issues/$issueId/comments';
  static String issueLabels(dynamic issueId) => '$_base/issues/$issueId/labels';

  // ==========================================
  // 9. Files & Documents
  // ==========================================
  static String files({dynamic projectId}) {
    if (projectId != null) {
      return '$_base/files?project_id=$projectId';
    }
    return '$_base/files';
  }

  static String fileDetails(dynamic fileId) => '$_base/files/$fileId';
  static String downloadFile(dynamic fileId) => '$_base/files/$fileId/download';

  // ==========================================
  // 10. Calendar & Milestones
  // ==========================================
  static String calendar({dynamic projectId}) {
    if (projectId != null) {
      return '$_base/calendar?project_id=$projectId';
    }
    return '$_base/calendar';
  }

  static String calendarByMonth(int year, int month) =>
      '$_base/calendar/$year/${month.toString().padLeft(2, '0')}';
  static String calendarEventDetails(dynamic eventId) =>
      '$_base/calendar/$eventId';

  // ==========================================
  // 11. Labels
  // ==========================================
  static String labels({dynamic projectId}) {
    if (projectId != null) {
      return '$_base/labels?project_id=$projectId';
    }
    return '$_base/labels';
  }

  // ==========================================
  // 12. Notifications
  // ==========================================
  static String notifications({bool unreadOnly = false, int? page}) {
    final params = <String>['unread_only=${unreadOnly ? 1 : 0}'];
    if (page != null) params.add('page=$page');
    return '$_base/notifications?${params.join('&')}';
  }

  static String get notificationCount => '$_base/notifications/count';
  static String markNotificationRead(dynamic notificationId) =>
      '$_base/notifications/$notificationId/read';
  static String get markAllNotificationsRead => '$_base/notifications/read-all';

  // ==========================================
  // 13. Users & Profiles
  // ==========================================
  static String mentionableUsers({dynamic projectId}) {
    if (projectId != null) {
      return '$_base/users/mentionable?project_id=$projectId';
    }
    return '$_base/users/mentionable';
  }

  static String userByUsername(String username) =>
      '$_base/users/username/${Uri.encodeComponent(username)}';
  static String userProfile(dynamic userId) => '$_base/users/$userId';

  // ==========================================
  // 14. Account & Settings
  // ==========================================
  static String get updateProfile => '$_base/settings/profile';
  static String get avatar => '$_base/settings/avatar';
  static String get updatePassword => '$_base/settings/password';
  static String get updatePreferences => '$_base/settings/preferences';

  // ==========================================
  // 15. Comments
  // ==========================================
  static String commentDetails(dynamic commentId) =>
      '$_base/comments/$commentId';

  // ==========================================
  // 16. Admin Management (Role: Admin)
  // ==========================================
  static String get adminAnalytics => '$_base/admin/analytics';
  static String adminUsers({bool paginate = true, int? page}) {
    final params = <String>[];
    if (paginate) params.add('paginate=1');
    if (page != null) params.add('page=$page');
    final query = params.isNotEmpty ? '?${params.join('&')}' : '';
    return '$_base/admin/users$query';
  }

  static String adminUserDetails(dynamic userId) =>
      '$_base/admin/users/$userId';
  static String adminActivityLogs({int perPage = 25, int? page}) {
    final params = <String>['per_page=$perPage'];
    if (page != null) params.add('page=$page');
    return '$_base/admin/activity-logs?${params.join('&')}';
  }

  static String adminInvitations({String? status}) {
    if (status != null && status.isNotEmpty) {
      return '$_base/admin/invitations?status=${Uri.encodeQueryComponent(status)}';
    }
    return '$_base/admin/invitations';
  }

  static String adminResendInvitation(dynamic inviteId) =>
      '$_base/admin/invitations/$inviteId/resend';
  static String adminRevokeInvitation(dynamic inviteId) =>
      '$_base/admin/invitations/$inviteId';
}
