import 'wiki_page_model.dart';

/// Models representing the Global Wiki Hub (GET /wiki)
class WikiHubData {
  final List<WikiProjectHubItem> projects;
  final List<WikiPageSummary> recentPages;
  final List<WikiPageSummary> pinnedPages;
  final int totalDocuments;

  WikiHubData({
    required this.projects,
    required this.recentPages,
    required this.pinnedPages,
    required this.totalDocuments,
  });

  factory WikiHubData.fromJson(Map<String, dynamic> json) {
    final rawProjects = json['projects'] as List? ?? [];
    final rawRecent = json['recent_pages'] as List? ?? [];
    final rawPinned = json['pinned_pages'] as List? ?? [];

    return WikiHubData(
      projects: rawProjects
          .whereType<Map<String, dynamic>>()
          .map((e) => WikiProjectHubItem.fromJson(e))
          .toList(),
      recentPages: rawRecent
          .whereType<Map<String, dynamic>>()
          .map((e) => WikiPageSummary.fromJson(e))
          .toList(),
      pinnedPages: rawPinned
          .whereType<Map<String, dynamic>>()
          .map((e) => WikiPageSummary.fromJson(e))
          .toList(),
      totalDocuments: (json['total_documents'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Project summary item inside Global Wiki Hub
class WikiProjectHubItem {
  final int id;
  final String name;
  final String description;
  final String status;
  final int progress;
  final String? deadline;
  final String color;
  final int wikiPagesCount;

  WikiProjectHubItem({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.progress,
    this.deadline,
    required this.color,
    required this.wikiPagesCount,
  });

  factory WikiProjectHubItem.fromJson(Map<String, dynamic> json) {
    return WikiProjectHubItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? 'in_progress',
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      deadline: json['deadline']?.toString(),
      color: json['color']?.toString() ?? '#6D5BD0',
      wikiPagesCount: (json['wiki_pages_count'] as num?)?.toInt() ?? 0,
    );
  }
}
