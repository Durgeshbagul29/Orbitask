/// Notification item and nested project models for OrbiTask
library;

class NotificationModel {
  final int id;
  final int userId;
  final String type;
  final String title;
  final String body;
  final String? link;
  final int? projectId;
  final String? notifiableType;
  final int? notifiableId;
  final DateTime? readAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final NotificationProject? project;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.link,
    this.projectId,
    this.notifiableType,
    this.notifiableId,
    this.readAt,
    this.createdAt,
    this.updatedAt,
    this.project,
  });

  bool get isRead => readAt != null;
  bool get isUnread => readAt == null;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    NotificationProject? proj;
    if (json['project'] is Map<String, dynamic>) {
      proj = NotificationProject.fromJson(json['project']);
    }

    DateTime? parseDate(dynamic val) {
      if (val == null) return null;
      return DateTime.tryParse(val.toString());
    }

    return NotificationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      type: json['type']?.toString() ?? 'generic',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      link: json['link']?.toString(),
      projectId: (json['project_id'] as num?)?.toInt(),
      notifiableType: json['notifiable_type']?.toString(),
      notifiableId: (json['notifiable_id'] as num?)?.toInt(),
      readAt: parseDate(json['read_at']),
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
      project: proj,
    );
  }

  NotificationModel copyWith({
    DateTime? readAt,
  }) {
    return NotificationModel(
      id: id,
      userId: userId,
      type: type,
      title: title,
      body: body,
      link: link,
      projectId: projectId,
      notifiableType: notifiableType,
      notifiableId: notifiableId,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      project: project,
    );
  }
}

/// Project details associated with a notification
class NotificationProject {
  final int id;
  final String name;
  final String? color;

  NotificationProject({
    required this.id,
    required this.name,
    this.color,
  });

  factory NotificationProject.fromJson(Map<String, dynamic> json) {
    return NotificationProject(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      color: json['color']?.toString(),
    );
  }
}
