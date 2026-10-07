/// Wiki Models for Project Trees, Page Details, Authors, TOC, and Summaries
library;

class ProjectWikiResponse {
  final List<WikiTreeNode> tree;
  final List<WikiPageSummary> pinned;
  final int totalPages;

  ProjectWikiResponse({
    required this.tree,
    required this.pinned,
    required this.totalPages,
  });

  factory ProjectWikiResponse.fromJson(Map<String, dynamic> json) {
    final rawTree = json['tree'] as List? ?? [];
    final rawPinned = json['pinned'] as List? ?? [];

    return ProjectWikiResponse(
      tree: rawTree
          .whereType<Map<String, dynamic>>()
          .map((e) => WikiTreeNode.fromJson(e))
          .toList(),
      pinned: rawPinned
          .whereType<Map<String, dynamic>>()
          .map((e) => WikiPageSummary.fromJson(e))
          .toList(),
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Recursive Tree Node for Project Wiki hierarchy
class WikiTreeNode {
  final int id;
  final int projectId;
  final int? parentId;
  final String title;
  final String slug;
  final String icon;
  final String coverColor;
  final String body;
  final int position;
  final bool isPinned;
  final bool isLocked;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<WikiTreeNode> children;
  final WikiPageAuthor? updater;

  WikiTreeNode({
    required this.id,
    required this.projectId,
    this.parentId,
    required this.title,
    required this.slug,
    required this.icon,
    required this.coverColor,
    required this.body,
    required this.position,
    required this.isPinned,
    required this.isLocked,
    this.createdAt,
    this.updatedAt,
    required this.children,
    this.updater,
  });

  factory WikiTreeNode.fromJson(Map<String, dynamic> json) {
    final rawChildren = json['children_recursive'] as List? ??
        json['children'] as List? ??
        [];

    WikiPageAuthor? parsedUpdater;
    if (json['updater'] is Map<String, dynamic>) {
      parsedUpdater = WikiPageAuthor.fromJson(json['updater']);
    }

    return WikiTreeNode(
      id: (json['id'] as num?)?.toInt() ?? 0,
      projectId: (json['project_id'] as num?)?.toInt() ?? 0,
      parentId: (json['parent_id'] as num?)?.toInt(),
      title: json['title']?.toString() ?? 'Untitled Document',
      slug: json['slug']?.toString() ?? '',
      icon: json['icon']?.toString() ?? '📄',
      coverColor: json['cover_color']?.toString() ?? '#6D5BD0',
      body: json['body']?.toString() ?? '',
      position: (json['position'] as num?)?.toInt() ?? 0,
      isPinned: json['is_pinned'] == true || json['is_pinned'] == 1,
      isLocked: json['is_locked'] == true || json['is_locked'] == 1,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      children: rawChildren
          .whereType<Map<String, dynamic>>()
          .map((e) => WikiTreeNode.fromJson(e))
          .toList(),
      updater: parsedUpdater,
    );
  }
}

/// Compact Wiki Page Summary used in Pinned lists, Hub and search results
class WikiPageSummary {
  final int id;
  final int projectId;
  final int? parentId;
  final String title;
  final String slug;
  final String icon;
  final String coverColor;
  final DateTime? updatedAt;
  final String? projectName;
  final String? projectColor;
  final WikiPageAuthor? updater;

  WikiPageSummary({
    required this.id,
    required this.projectId,
    this.parentId,
    required this.title,
    required this.slug,
    required this.icon,
    required this.coverColor,
    this.updatedAt,
    this.projectName,
    this.projectColor,
    this.updater,
  });

  factory WikiPageSummary.fromJson(Map<String, dynamic> json) {
    WikiPageAuthor? parsedUpdater;
    if (json['updater'] is Map<String, dynamic>) {
      parsedUpdater = WikiPageAuthor.fromJson(json['updater']);
    }

    String? projName;
    String? projColor;
    if (json['project'] is Map<String, dynamic>) {
      projName = json['project']['name']?.toString();
      projColor = json['project']['color']?.toString();
    }

    return WikiPageSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      projectId: (json['project_id'] as num?)?.toInt() ?? 0,
      parentId: (json['parent_id'] as num?)?.toInt(),
      title: json['title']?.toString() ?? 'Untitled Document',
      slug: json['slug']?.toString() ?? '',
      icon: json['icon']?.toString() ?? '📄',
      coverColor: json['cover_color']?.toString() ?? '#6D5BD0',
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      projectName: projName,
      projectColor: projColor,
      updater: parsedUpdater,
    );
  }
}

/// Full details of a single Wiki Document (GET /projects/:projectId/wiki/:wikiPageId)
class WikiPageDetail {
  final int id;
  final int projectId;
  final int? parentId;
  final String title;
  final String slug;
  final String icon;
  final String coverColor;
  final String body;
  final String? renderedHtml;
  final List<WikiTocItem> tableOfContents;
  final int readingTime;
  final List<WikiBreadcrumbItem> breadcrumbs;
  final bool isPinned;
  final bool isLocked;
  final WikiPageAuthor? createdBy;
  final WikiPageAuthor? updatedBy;
  final List<WikiTreeNode> children;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  WikiPageDetail({
    required this.id,
    required this.projectId,
    this.parentId,
    required this.title,
    required this.slug,
    required this.icon,
    required this.coverColor,
    required this.body,
    this.renderedHtml,
    required this.tableOfContents,
    required this.readingTime,
    required this.breadcrumbs,
    required this.isPinned,
    required this.isLocked,
    this.createdBy,
    this.updatedBy,
    required this.children,
    this.createdAt,
    this.updatedAt,
  });

  factory WikiPageDetail.fromJson(Map<String, dynamic> json) {
    final rawToc = json['table_of_contents'] as List? ?? [];
    final rawCrumbs = json['breadcrumbs'] as List? ?? [];
    final rawChildren = json['children'] as List? ?? [];

    WikiPageAuthor? creator;
    if (json['created_by'] is Map<String, dynamic>) {
      creator = WikiPageAuthor.fromJson(json['created_by']);
    } else if (json['creator'] is Map<String, dynamic>) {
      creator = WikiPageAuthor.fromJson(json['creator']);
    }

    WikiPageAuthor? updater;
    if (json['updated_by'] is Map<String, dynamic>) {
      updater = WikiPageAuthor.fromJson(json['updated_by']);
    } else if (json['updater'] is Map<String, dynamic>) {
      updater = WikiPageAuthor.fromJson(json['updater']);
    }

    return WikiPageDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      projectId: (json['project_id'] as num?)?.toInt() ?? 0,
      parentId: (json['parent_id'] as num?)?.toInt(),
      title: json['title']?.toString() ?? 'Untitled Document',
      slug: json['slug']?.toString() ?? '',
      icon: json['icon']?.toString() ?? '📄',
      coverColor: json['cover_color']?.toString() ?? '#6D5BD0',
      body: json['body']?.toString() ?? '',
      renderedHtml: json['rendered_html']?.toString(),
      tableOfContents: rawToc
          .whereType<Map<String, dynamic>>()
          .map((e) => WikiTocItem.fromJson(e))
          .toList(),
      readingTime: (json['reading_time'] as num?)?.toInt() ?? 1,
      breadcrumbs: rawCrumbs
          .whereType<Map<String, dynamic>>()
          .map((e) => WikiBreadcrumbItem.fromJson(e))
          .toList(),
      isPinned: json['is_pinned'] == true || json['is_pinned'] == 1,
      isLocked: json['is_locked'] == true || json['is_locked'] == 1,
      createdBy: creator,
      updatedBy: updater,
      children: rawChildren
          .whereType<Map<String, dynamic>>()
          .map((e) => WikiTreeNode.fromJson(e))
          .toList(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  WikiPageDetail copyWith({
    String? title,
    String? body,
    String? icon,
    String? coverColor,
    bool? isPinned,
    bool? isLocked,
    DateTime? updatedAt,
  }) {
    return WikiPageDetail(
      id: id,
      projectId: projectId,
      parentId: parentId,
      title: title ?? this.title,
      slug: slug,
      icon: icon ?? this.icon,
      coverColor: coverColor ?? this.coverColor,
      body: body ?? this.body,
      renderedHtml: renderedHtml,
      tableOfContents: tableOfContents,
      readingTime: readingTime,
      breadcrumbs: breadcrumbs,
      isPinned: isPinned ?? this.isPinned,
      isLocked: isLocked ?? this.isLocked,
      createdBy: createdBy,
      updatedBy: updatedBy,
      children: children,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Author/Updater details embedded in Wiki pages
class WikiPageAuthor {
  final int id;
  final String name;
  final String username;
  final String avatarColor;
  final String initials;
  final String? avatarUrl;

  WikiPageAuthor({
    required this.id,
    required this.name,
    required this.username,
    required this.avatarColor,
    required this.initials,
    this.avatarUrl,
  });

  factory WikiPageAuthor.fromJson(Map<String, dynamic> json) {
    return WikiPageAuthor(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? 'User',
      username: json['username']?.toString() ?? '',
      avatarColor: json['avatar_color']?.toString() ?? '#6D5BD0',
      initials: json['initials']?.toString() ?? 'U',
      avatarUrl: json['avatar_url']?.toString(),
    );
  }
}

/// Table of Contents anchor item
class WikiTocItem {
  final int level;
  final String title;
  final String anchor;

  WikiTocItem({
    required this.level,
    required this.title,
    required this.anchor,
  });

  factory WikiTocItem.fromJson(Map<String, dynamic> json) {
    return WikiTocItem(
      level: (json['level'] as num?)?.toInt() ?? 1,
      title: json['title']?.toString() ?? '',
      anchor: json['anchor']?.toString() ?? '',
    );
  }
}

/// Breadcrumb item for navigation
class WikiBreadcrumbItem {
  final int id;
  final String title;
  final String? slug;

  WikiBreadcrumbItem({
    required this.id,
    required this.title,
    this.slug,
  });

  factory WikiBreadcrumbItem.fromJson(Map<String, dynamic> json) {
    return WikiBreadcrumbItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      slug: json['slug']?.toString(),
    );
  }
}
