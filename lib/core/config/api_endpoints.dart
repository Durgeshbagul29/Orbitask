/// OrbiTask REST API Endpoints & Centralized Configuration
/// Generated and synchronized with OrbiTask_API.postman_collection.json (17 Modules, 135 Endpoints)
library;

/// Centralized API & Environment Configuration
/// Single Source of Truth for base URLs, domain, and Pusher credentials.
/// Supports build-time overrides via --dart-define with safe production defaults.
class ApiConfig {
  ApiConfig._();

  /// Base domain for the backend services
  static const String domain = String.fromEnvironment(
    'DOMAIN',
    defaultValue: 'https://orbitask.abraca-dabra.com',
  );

  /// Active Base URL for the REST API v1
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://orbitask.abraca-dabra.com/api/v1',
  );

  /// Pusher App Key for real-time messaging
  static const String pusherAppKey = String.fromEnvironment(
    'PUSHER_KEY',
    defaultValue: '22e9a6a1304b812f5a5d',
  );

  /// Pusher Cluster region
  static const String pusherCluster = String.fromEnvironment(
    'PUSHER_CLUSTER',
    defaultValue: 'ap2',
  );

  /// Backward-compatibility alias
  static String get pusherKey => pusherAppKey;
  static String get defaultBaseUrl => baseUrl;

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

/// Backward-compatibility alias so any reference to [Env] points to [ApiConfig]
typedef Env = ApiConfig;

/// Comprehensive API Endpoints matching all 17 Postman Collection Modules
class ApiEndpoints {
  ApiEndpoints._();

  static String get _base => ApiConfig.baseUrl;

  /// Base Domain
  static String get domain => ApiConfig.domain;

  /// Active Base URL
  static String get baseUrl => ApiConfig.baseUrl;

  // Pusher Credentials
  static const String pusherAppKey = ApiConfig.pusherAppKey;
  static const String pusherCluster = ApiConfig.pusherCluster;

  // Broadcasting auth endpoint for Pusher private/presence channel authentication
  // POST https://domain.com/api/broadcasting/auth
  static String get broadcastingAuth =>
      '${ApiConfig.domain}/api/broadcasting/auth';

  // LiveKit server webhook
  static String get livekitWebhook =>
      '${ApiConfig.domain}/api/livekit/webhook';

  // ==========================================
  // 1. Authentication & Onboarding (8 Endpoints)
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
  // 2. Dashboard & Global Search (2 Endpoints)
  // ==========================================
  static String get dashboard => '$_base/dashboard';
  static String search({required String query}) =>
      '$_base/search?q=${Uri.encodeQueryComponent(query)}';

  // ==========================================
  // 3. Knowledge Base & Wiki (10 Endpoints)
  // ==========================================
  static String get globalWikiHub => '$_base/wiki';
  static String projectWiki(dynamic projectId) =>
      '$_base/projects/$projectId/wiki';
  static String createWikiPage(dynamic projectId) =>
      '$_base/projects/$projectId/wiki';
  static String wikiPageDetails(dynamic projectId, dynamic wikiPageId) =>
      '$_base/projects/$projectId/wiki/$wikiPageId';
  static String updateWikiPage(dynamic projectId, dynamic wikiPageId) =>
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
  static String deleteWikiPage(dynamic projectId, dynamic wikiPageId) =>
      '$_base/projects/$projectId/wiki/$wikiPageId';

  // ==========================================
  // 4. Projects & Members (11 Endpoints)
  // ==========================================
  static String projects({String? status}) {
    if (status != null && status.isNotEmpty) {
      return '$_base/projects?status=${Uri.encodeQueryComponent(status)}';
    }
    return '$_base/projects';
  }

  static String get createProject => '$_base/projects';
  static String projectDetails(dynamic projectId) =>
      '$_base/projects/$projectId';
  static String updateProject(dynamic projectId) =>
      '$_base/projects/$projectId';
  static String deleteProject(dynamic projectId) =>
      '$_base/projects/$projectId';
  static String updateProjectProgress(dynamic projectId) =>
      '$_base/projects/$projectId/progress';
  static String projectMembers(dynamic projectId) =>
      '$_base/projects/$projectId/members';
  static String addProjectMember(dynamic projectId) =>
      '$_base/projects/$projectId/members';
  static String removeProjectMember(dynamic projectId, dynamic userId) =>
      '$_base/projects/$projectId/members/$userId';
  static String availableMembersToAdd(dynamic projectId) =>
      '$_base/projects/$projectId/available-members';
  static String markProjectRead(dynamic projectId) =>
      '$_base/projects/$projectId/read';

  // ==========================================
  // 5. Project Chat & Messages (11 Endpoints)
  // ==========================================
  static String projectMessages(dynamic projectId, {int? perPage, int? page}) {
    final params = <String>[];
    if (perPage != null) params.add('per_page=$perPage');
    if (page != null) params.add('page=$page');
    final query = params.isNotEmpty ? '?${params.join('&')}' : '';
    return '$_base/projects/$projectId/messages$query';
  }

  static String sendProjectMessage(dynamic projectId) =>
      '$_base/projects/$projectId/messages';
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
  static String markProjectMessagesRead(dynamic projectId) =>
      '$_base/projects/$projectId/messages/read';

  // ==========================================
  // 6. Direct Messages (DMs) (9 Endpoints)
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
  // 7. Tasks & Subtasks (16 Endpoints)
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

    if (status != null && status.isNotEmpty && status.toLowerCase() != 'all') {
      params.add('status=${Uri.encodeQueryComponent(status)}');
    } else if (includeEmptyFilterParams) {
      params.add('status=');
    }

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
  static String updateTask(dynamic taskId) => '$_base/tasks/$taskId';
  static String updateTaskStatus(dynamic taskId) =>
      '$_base/tasks/$taskId/status';
  static String logTaskTime(dynamic taskId) => '$_base/tasks/$taskId/time';
  static String get bulkUpdateTasks => '$_base/tasks/bulk-update';
  static String get bulkDeleteTasks => '$_base/tasks/bulk-delete';
  static String deleteTask(dynamic taskId) => '$_base/tasks/$taskId';

  // Subtasks
  static String taskSubtasks(dynamic taskId) => '$_base/tasks/$taskId/subtasks';
  static String createSubtask(dynamic taskId) =>
      '$_base/tasks/$taskId/subtasks';
  static String subtaskDetails(dynamic subtaskId) =>
      '$_base/subtasks/$subtaskId';
  static String updateSubtask(dynamic subtaskId) =>
      '$_base/subtasks/$subtaskId';
  static String deleteSubtask(dynamic subtaskId) =>
      '$_base/subtasks/$subtaskId';

  // Task Comments & Labels
  static String taskComments(dynamic taskId) => '$_base/tasks/$taskId/comments';
  static String postTaskComment(dynamic taskId) =>
      '$_base/tasks/$taskId/comments';
  static String taskLabels(dynamic taskId) => '$_base/tasks/$taskId/labels';

  // ==========================================
  // 8. Issues & Bug Tracking (9 Endpoints)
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
  static String updateIssue(dynamic issueId) => '$_base/issues/$issueId';
  static String deleteIssue(dynamic issueId) => '$_base/issues/$issueId';
  static String issueHistory(dynamic issueId) =>
      '$_base/issues/$issueId/history';
  static String get bulkUpdateIssues => '$_base/issues/bulk-update';
  static String get bulkDeleteIssues => '$_base/issues/bulk-delete';
  static String issueComments(dynamic issueId) =>
      '$_base/issues/$issueId/comments';
  static String postIssueComment(dynamic issueId) =>
      '$_base/issues/$issueId/comments';
  static String issueLabels(dynamic issueId) => '$_base/issues/$issueId/labels';

  // ==========================================
  // 9. Files & Documents (5 Endpoints)
  // ==========================================
  static String files({dynamic projectId}) {
    if (projectId != null) {
      return '$_base/files?project_id=$projectId';
    }
    return '$_base/files';
  }

  static String get uploadFile => '$_base/files';
  static String fileDetails(dynamic fileId) => '$_base/files/$fileId';
  static String downloadFile(dynamic fileId) => '$_base/files/$fileId/download';
  static String deleteFile(dynamic fileId) => '$_base/files/$fileId';

  // ==========================================
  // 10. Calendar & Milestones (5 Endpoints)
  // ==========================================
  static String calendar({dynamic projectId}) {
    if (projectId != null) {
      return '$_base/calendar?project_id=$projectId';
    }
    return '$_base/calendar';
  }

  static String calendarByMonth(int year, int month) =>
      '$_base/calendar/$year/${month.toString().padLeft(2, '0')}';
  static String get createCalendarEvent => '$_base/calendar';
  static String calendarEventDetails(dynamic eventId) =>
      '$_base/calendar/$eventId';
  static String updateCalendarEvent(dynamic eventId) =>
      '$_base/calendar/$eventId';
  static String deleteCalendarEvent(dynamic eventId) =>
      '$_base/calendar/$eventId';

  // ==========================================
  // 11. Labels (2 Endpoints)
  // ==========================================
  static String labels({dynamic projectId}) {
    if (projectId != null) {
      return '$_base/labels?project_id=$projectId';
    }
    return '$_base/labels';
  }

  static String get createLabel => '$_base/labels';

  // ==========================================
  // 12. Notifications (4 Endpoints)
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
  // 13. Users & Profiles (3 Endpoints)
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
  // 14. Account & Settings (5 Endpoints)
  // ==========================================
  static String get updateProfile => '$_base/settings/profile';
  static String get avatar => '$_base/settings/avatar';
  static String get uploadAvatar => '$_base/settings/avatar';
  static String get removeAvatar => '$_base/settings/avatar';
  static String get updatePassword => '$_base/settings/password';
  static String get updatePreferences => '$_base/settings/preferences';

  // ==========================================
  // 15. Comments (1 Endpoint)
  // ==========================================
  static String commentDetails(dynamic commentId) =>
      '$_base/comments/$commentId';
  static String deleteComment(dynamic commentId) =>
      '$_base/comments/$commentId';

  // ==========================================
  // 16. Admin & Dynamic RBAC Governance (18 Endpoints)
  // ==========================================
  static String get adminAnalytics => '$_base/admin/analytics';
  static String adminUsers({bool paginate = true, int? page}) {
    final params = <String>[];
    if (paginate) params.add('paginate=1');
    if (page != null) params.add('page=$page');
    final query = params.isNotEmpty ? '?${params.join('&')}' : '';
    return '$_base/admin/users$query';
  }

  static String get adminCreateUser => '$_base/admin/users';
  static String adminUserDetails(dynamic userId) =>
      '$_base/admin/users/$userId';
  static String adminUpdateUser(dynamic userId) =>
      '$_base/admin/users/$userId';
  static String adminDeleteUser(dynamic userId) =>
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

  static String get adminSendInvitation => '$_base/admin/invitations';
  static String adminResendInvitation(dynamic inviteId) =>
      '$_base/admin/invitations/$inviteId/resend';
  static String adminRevokeInvitation(dynamic inviteId) =>
      '$_base/admin/invitations/$inviteId';
  static String get adminPermissions => '$_base/admin/permissions';
  static String get adminRoles => '$_base/admin/roles';
  static String get adminCreateRole => '$_base/admin/roles';
  static String adminRoleDetails(dynamic roleId) =>
      '$_base/admin/roles/$roleId';
  static String adminUpdateRole(dynamic roleId) =>
      '$_base/admin/roles/$roleId';
  static String adminDeleteRole(dynamic roleId) =>
      '$_base/admin/roles/$roleId';
  static String adminToggleRolePermission(dynamic roleId) =>
      '$_base/admin/roles/$roleId/toggle-permission';
  static String adminSyncRolePermissions(dynamic roleId) =>
      '$_base/admin/roles/$roleId/sync-permissions';

  // ==========================================
  // 17. Video Calls (LiveKit) & Real-Time (14 Endpoints)
  // ==========================================
  static String projectVideoCalls(dynamic projectId) =>
      '$_base/projects/$projectId/calls';
  static String startVideoCall(dynamic projectId) =>
      '$_base/projects/$projectId/calls';
  static String scheduleVideoCall(dynamic projectId) =>
      '$_base/projects/$projectId/calls/schedule';
  static String videoCallDetails(dynamic projectId, dynamic callId) =>
      '$_base/projects/$projectId/calls/$callId';
  static String joinVideoCall(dynamic projectId, dynamic callId) =>
      '$_base/projects/$projectId/calls/$callId/join';
  static String leaveVideoCall(dynamic projectId, dynamic callId) =>
      '$_base/projects/$projectId/calls/$callId/leave';
  static String endVideoCall(dynamic projectId, dynamic callId) =>
      '$_base/projects/$projectId/calls/$callId/end';
  static String callParticipants(dynamic projectId, dynamic callId) =>
      '$_base/projects/$projectId/calls/$callId/participants';
  static String callMessages(dynamic projectId, dynamic callId) =>
      '$_base/projects/$projectId/calls/$callId/messages';
  static String sendCallMessage(dynamic projectId, dynamic callId) =>
      '$_base/projects/$projectId/calls/$callId/messages';
  static String sendCallReaction(dynamic projectId, dynamic callId) =>
      '$_base/projects/$projectId/calls/$callId/react';
  static String kickCallParticipant(
          dynamic projectId, dynamic callId, dynamic userId) =>
      '$_base/projects/$projectId/calls/$callId/kick/$userId';
}
