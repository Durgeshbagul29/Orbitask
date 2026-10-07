import 'wiki_page_model.dart';

/// Revision History Model for Wiki Document edits (GET /projects/:projectId/wiki/:wikiPageId/revisions)
class WikiRevision {
  final int id;
  final int wikiPageId;
  final int userId;
  final String title;
  final String body;
  final String? summary;
  final DateTime? createdAt;
  final WikiPageAuthor? user;

  WikiRevision({
    required this.id,
    required this.wikiPageId,
    required this.userId,
    required this.title,
    required this.body,
    this.summary,
    this.createdAt,
    this.user,
  });

  factory WikiRevision.fromJson(Map<String, dynamic> json) {
    WikiPageAuthor? author;
    if (json['user'] is Map<String, dynamic>) {
      author = WikiPageAuthor.fromJson(json['user']);
    }

    return WikiRevision(
      id: (json['id'] as num?)?.toInt() ?? 0,
      wikiPageId: (json['wiki_page_id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? 'Revision',
      body: json['body']?.toString() ?? '',
      summary: json['summary']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      user: author,
    );
  }
}
