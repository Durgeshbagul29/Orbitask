import 'package:projectchat/core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/wiki_hub_model.dart';
import '../models/wiki_page_model.dart';
import '../models/wiki_revision_model.dart';

/// Production-ready Wiki & Knowledge Base API Service
class WikiService {
  const WikiService();

  /// 1. Global Wiki Hub (GET /wiki)
  Future<WikiHubData> getGlobalWikiHub() async {
    final response = await ApiClient.get(ApiEndpoints.globalWikiHub);
    final data = response['data'] as Map<String, dynamic>? ?? {};
    return WikiHubData.fromJson(data);
  }

  /// 2. Project Wiki Tree & Pinned documents (GET /projects/:projectId/wiki)
  Future<ProjectWikiResponse> getProjectWiki(dynamic projectId) async {
    final response = await ApiClient.get(ApiEndpoints.projectWiki(projectId));
    final data = response['data'] as Map<String, dynamic>? ?? {};
    return ProjectWikiResponse.fromJson(data);
  }

  /// 3. Create Wiki Page (POST /projects/:projectId/wiki)
  Future<WikiPageDetail> createWikiPage({
    required dynamic projectId,
    required String title,
    required String body,
    int? parentId,
    String? icon,
    String? coverColor,
    bool isPinned = false,
  }) async {
    final payload = <String, dynamic>{
      'title': title.trim(),
      'body': body.trim(),
      if (parentId != null) 'parent_id': parentId,
      if (icon != null && icon.isNotEmpty) 'icon': icon,
      if (coverColor != null && coverColor.isNotEmpty)
        'cover_color': coverColor,
      'is_pinned': isPinned,
    };

    final response = await ApiClient.post(
      ApiEndpoints.projectWiki(projectId),
      body: payload,
    );

    final data = response['data'] as Map<String, dynamic>? ?? {};
    return WikiPageDetail.fromJson(data);
  }

  /// 4. Get Wiki Page Details (GET /projects/:projectId/wiki/:wikiPageId)
  Future<WikiPageDetail> getWikiPageDetails(
    dynamic projectId,
    dynamic wikiPageId,
  ) async {
    final response = await ApiClient.get(
      ApiEndpoints.wikiPageDetails(projectId, wikiPageId),
    );
    final data = response['data'] as Map<String, dynamic>? ?? {};
    return WikiPageDetail.fromJson(data);
  }

  /// 5. Update Wiki Page (PUT /projects/:projectId/wiki/:wikiPageId)
  Future<WikiPageDetail> updateWikiPage({
    required dynamic projectId,
    required dynamic wikiPageId,
    required String title,
    required String body,
    String? summary,
    String? icon,
    String? coverColor,
  }) async {
    final payload = <String, dynamic>{
      'title': title.trim(),
      'body': body.trim(),
      if (summary != null && summary.trim().isNotEmpty)
        'summary': summary.trim(),
      if (icon != null && icon.isNotEmpty) 'icon': icon,
      if (coverColor != null && coverColor.isNotEmpty)
        'cover_color': coverColor,
    };

    final response = await ApiClient.put(
      ApiEndpoints.wikiPageDetails(projectId, wikiPageId),
      body: payload,
    );

    final data = response['data'] as Map<String, dynamic>? ?? {};
    return WikiPageDetail.fromJson(data);
  }

  /// 6. Toggle Pin (POST /projects/:projectId/wiki/:wikiPageId/pin)
  Future<bool> togglePin(dynamic projectId, dynamic wikiPageId) async {
    final response = await ApiClient.post(
      ApiEndpoints.togglePinWikiPage(projectId, wikiPageId),
    );
    return response['is_pinned'] == true || response['is_pinned'] == 1;
  }

  /// 7. Toggle Lock (POST /projects/:projectId/wiki/:wikiPageId/lock)
  Future<bool> toggleLock(dynamic projectId, dynamic wikiPageId) async {
    final response = await ApiClient.post(
      ApiEndpoints.toggleLockWikiPage(projectId, wikiPageId),
    );
    return response['is_locked'] == true || response['is_locked'] == 1;
  }

  /// 8. Revision History (GET /projects/:projectId/wiki/:wikiPageId/revisions)
  Future<List<WikiRevision>> getRevisions(
    dynamic projectId,
    dynamic wikiPageId,
  ) async {
    final response = await ApiClient.get(
      ApiEndpoints.wikiPageRevisions(projectId, wikiPageId),
    );
    final data = response['data'] as List? ?? [];
    return data
        .whereType<Map<String, dynamic>>()
        .map((e) => WikiRevision.fromJson(e))
        .toList();
  }

  /// 9. Restore Revision (POST /projects/:projectId/wiki/:wikiPageId/revisions/:revisionId/restore)
  Future<void> restoreRevision(
    dynamic projectId,
    dynamic wikiPageId,
    dynamic revisionId,
  ) async {
    await ApiClient.post(
      ApiEndpoints.restoreWikiRevision(projectId, wikiPageId, revisionId),
    );
  }

  /// 10. Delete Wiki Page (DELETE /projects/:projectId/wiki/:wikiPageId)
  Future<void> deleteWikiPage(dynamic projectId, dynamic wikiPageId) async {
    await ApiClient.delete(
      ApiEndpoints.wikiPageDetails(projectId, wikiPageId),
    );
  }
}
