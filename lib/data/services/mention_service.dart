import 'package:flutter/foundation.dart';
import 'package:projectchat/features/project/services/project_service.dart';
import '../../core/config/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../features/project/services/dm_service.dart';
import '../models/mention_user.dart';

/// Service to fetch and cache mentionable members for projects, DMs, tasks, and issues
class MentionService {
  static final MentionService _instance = MentionService._internal();
  factory MentionService() => _instance;
  MentionService._internal();

  final Map<String, List<MentionUser>> _cache = {};
  final ProjectService _projectService = const ProjectService();
  final DmService _dmService = const DmService();

  /// Retrieves mentionable users for a specific project.
  /// First checks in-memory cache, then attempts project members endpoint,
  /// then mentionable users endpoint, and falls back to all users.
  Future<List<MentionUser>> getProjectMentionableUsers(
    dynamic projectId, {
    bool forceRefresh = false,
  }) async {
    final key = 'project_$projectId';
    if (!forceRefresh && _cache.containsKey(key) && _cache[key]!.isNotEmpty) {
      return _cache[key]!;
    }

    final List<MentionUser> users = [];

    // 1. Try project members endpoint: GET /projects/{projectId}/members
    try {
      final members = await _projectService.getProjectMembers(projectId);
      if (members.isNotEmpty) {
        users.addAll(members.map((m) => MentionUser.fromProjectMember(m)));
        _cache[key] = users;
        return users;
      }
    } catch (e) {
      debugPrint('⚠️ [MentionService] getProjectMembers failed: $e');
    }

    // 2. Try mentionable users endpoint: GET /users/mentionable?project_id={projectId}
    try {
      final endpoint = ApiEndpoints.mentionableUsers(projectId: projectId);
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final rawList = responseMap['data'];
      if (rawList is List && rawList.isNotEmpty) {
        for (final item in rawList) {
          if (item is Map<String, dynamic>) {
            users.add(MentionUser.fromJson(item));
          }
        }
        if (users.isNotEmpty) {
          _cache[key] = users;
          return users;
        }
      }
    } catch (e) {
      debugPrint('⚠️ [MentionService] mentionableUsers endpoint failed: $e');
    }

    // 3. Fallback: GET /projects/{projectId}/available-members or all users
    try {
      final all = await _projectService.getAllUsers(projectId: projectId);
      if (all.isNotEmpty) {
        users.addAll(all.map((m) => MentionUser.fromProjectMember(m)));
        _cache[key] = users;
        return users;
      }
    } catch (e) {
      debugPrint('⚠️ [MentionService] fallback getAllUsers failed: $e');
    }

    return users;
  }

  /// Retrieves mentionable users for DM conversations
  Future<List<MentionUser>> getDmMentionableUsers({
    bool forceRefresh = false,
  }) async {
    const key = 'dm_users';
    if (!forceRefresh && _cache.containsKey(key) && _cache[key]!.isNotEmpty) {
      return _cache[key]!;
    }

    final List<MentionUser> users = [];

    // 1. Fetch from active DM conversations
    try {
      final conversations = await _dmService.getConversations();
      for (final conv in conversations) {
        users.add(MentionUser.fromDmUser(conv.user));
      }
    } catch (e) {
      debugPrint('⚠️ [MentionService] getConversations for DM failed: $e');
    }

    // 2. Supplement with mentionable users endpoint: GET /users/mentionable
    try {
      final endpoint = ApiEndpoints.mentionableUsers();
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final rawList = responseMap['data'];
      if (rawList is List) {
        for (final item in rawList) {
          if (item is Map<String, dynamic>) {
            final u = MentionUser.fromJson(item);
            if (!users.any((existing) => existing.id == u.id)) {
              users.add(u);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('⚠️ [MentionService] mentionableUsers for DM failed: $e');
    }

    if (users.isNotEmpty) {
      _cache[key] = users;
    }
    return users;
  }

  /// Invalidate cache
  void clearCache([String? key]) {
    if (key != null) {
      _cache.remove(key);
    } else {
      _cache.clear();
    }
  }
}
