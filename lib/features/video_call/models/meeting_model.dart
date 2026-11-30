import 'package:flutter/material.dart';

/// Status of a project video meeting
enum MeetingStatus {
  active,
  scheduled,
  waiting,
  ended,
  cancelled,
  unknown;

  static MeetingStatus fromString(String? raw) {
    switch (raw?.toLowerCase().trim()) {
      case 'active':
      case 'live':
      case 'ongoing':
      case 'started':
      case 'in_progress':
        return MeetingStatus.active;
      case 'scheduled':
      case 'upcoming':
        return MeetingStatus.scheduled;
      case 'waiting':
      case 'pending':
        return MeetingStatus.waiting;
      case 'ended':
      case 'completed':
      case 'finished':
        return MeetingStatus.ended;
      case 'cancelled':
      case 'canceled':
        return MeetingStatus.cancelled;
      default:
        return MeetingStatus.unknown;
    }
  }

  String get label {
    switch (this) {
      case MeetingStatus.active:
        return 'Live';
      case MeetingStatus.scheduled:
        return 'Scheduled';
      case MeetingStatus.waiting:
        return 'Waiting';
      case MeetingStatus.ended:
        return 'Ended';
      case MeetingStatus.cancelled:
        return 'Cancelled';
      case MeetingStatus.unknown:
        return 'Meeting';
    }
  }

  bool get isJoinable =>
      this == MeetingStatus.active ||
      this == MeetingStatus.waiting ||
      this == MeetingStatus.scheduled;

  bool get isLive => this == MeetingStatus.active || this == MeetingStatus.waiting;
}

/// Host summary for a video meeting
class MeetingHost {
  final int id;
  final String name;
  final String? avatarUrl;
  final String? avatarColor;

  const MeetingHost({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.avatarColor,
  });

  factory MeetingHost.fromJson(Map<String, dynamic> json) {
    return MeetingHost(
      id: _parseInt(json['id'] ?? json['user_id']) ?? 0,
      name: json['name']?.toString() ?? 'Host',
      avatarUrl: json['avatar_url']?.toString() ?? json['avatar']?.toString(),
      avatarColor: json['avatar_color']?.toString(),
    );
  }
}

/// Represents a project video meeting (instant, scheduled, or past).
class MeetingModel {
  final int id;
  final int projectId;
  final String? projectName;
  final String title;
  final String? description;
  final String? roomName;
  final MeetingStatus status;
  final int? hostId;
  final MeetingHost? host;
  final int participantCount;
  final int? durationMinutes;
  final DateTime? scheduledAt;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final DateTime? createdAt;
  final bool hasCalendarEvent;

  const MeetingModel({
    required this.id,
    required this.projectId,
    this.projectName,
    required this.title,
    this.description,
    this.roomName,
    this.status = MeetingStatus.unknown,
    this.hostId,
    this.host,
    this.participantCount = 0,
    this.durationMinutes,
    this.scheduledAt,
    this.startedAt,
    this.endedAt,
    this.createdAt,
    this.hasCalendarEvent = false,
  });

  String get hostName => host?.name ?? 'Team Member';

  bool get isLive => status.isLive;
  bool get isUpcoming => status == MeetingStatus.scheduled;
  bool get isEnded =>
      status == MeetingStatus.ended || status == MeetingStatus.cancelled;

  factory MeetingModel.fromJson(Map<String, dynamic> json) {
    final hostRaw = json['host'] ?? json['creator'] ?? json['started_by_user'];
    MeetingHost? parsedHost;
    if (hostRaw is Map<String, dynamic>) {
      parsedHost = MeetingHost.fromJson(hostRaw);
    } else if (hostRaw is Map) {
      parsedHost = MeetingHost.fromJson(Map<String, dynamic>.from(hostRaw));
    }

    final projectRaw = json['project'];
    String? parsedProjectName = json['project_name']?.toString();
    int? parsedProjectId = _parseInt(json['project_id']);
    if (projectRaw is Map) {
      parsedProjectName ??= projectRaw['name']?.toString();
      parsedProjectId ??= _parseInt(projectRaw['id']);
    }

    final participantsRaw = json['participants'];
    int count = _parseInt(json['participants_count']) ??
        _parseInt(json['participant_count']) ??
        _parseInt(json['active_participants_count']) ??
        0;
    if (count == 0 && participantsRaw is List) {
      count = participantsRaw.length;
    }

    return MeetingModel(
      id: _parseInt(json['id'] ?? json['call_id']) ?? 0,
      projectId: parsedProjectId ?? 0,
      projectName: parsedProjectName,
      title: json['title']?.toString().trim().isNotEmpty == true
          ? json['title'].toString().trim()
          : 'Project Video Meeting',
      description: json['description']?.toString(),
      roomName: json['room_name']?.toString() ?? json['room']?.toString(),
      status: MeetingStatus.fromString(json['status']?.toString()),
      hostId: _parseInt(json['host_id'] ?? json['created_by'] ?? json['started_by']) ??
          parsedHost?.id,
      host: parsedHost,
      participantCount: count,
      durationMinutes: _parseInt(json['duration_minutes'] ?? json['duration']),
      scheduledAt: _parseDate(json['scheduled_at']),
      startedAt: _parseDate(json['started_at']),
      endedAt: _parseDate(json['ended_at']),
      createdAt: _parseDate(json['created_at']),
      hasCalendarEvent: json['calendar_event_id'] != null ||
          json['create_calendar_event'] == true,
    );
  }

  MeetingModel copyWith({
    MeetingStatus? status,
    int? participantCount,
    DateTime? endedAt,
    String? title,
  }) {
    return MeetingModel(
      id: id,
      projectId: projectId,
      projectName: projectName,
      title: title ?? this.title,
      description: description,
      roomName: roomName,
      status: status ?? this.status,
      hostId: hostId,
      host: host,
      participantCount: participantCount ?? this.participantCount,
      durationMinutes: durationMinutes,
      scheduledAt: scheduledAt,
      startedAt: startedAt,
      endedAt: endedAt ?? this.endedAt,
      createdAt: createdAt,
      hasCalendarEvent: hasCalendarEvent,
    );
  }

  /// Effective display date (scheduledAt -> startedAt -> createdAt)
  DateTime? get displayDate => scheduledAt ?? startedAt ?? createdAt;

  Color statusColor(Color accent, Color warning, Color muted, Color danger) {
    switch (status) {
      case MeetingStatus.active:
      case MeetingStatus.waiting:
        return accent;
      case MeetingStatus.scheduled:
        return warning;
      case MeetingStatus.cancelled:
        return danger;
      case MeetingStatus.ended:
      case MeetingStatus.unknown:
        return muted;
    }
  }
}

/// Grouped response from GET /projects/{projectId}/calls
class ProjectMeetingsResponse {
  final List<MeetingModel> active;
  final List<MeetingModel> upcoming;
  final List<MeetingModel> history;

  const ProjectMeetingsResponse({
    this.active = const [],
    this.upcoming = const [],
    this.history = const [],
  });

  List<MeetingModel> get all => [...active, ...upcoming, ...history];

  bool get isEmpty => active.isEmpty && upcoming.isEmpty && history.isEmpty;

  factory ProjectMeetingsResponse.fromJson(Map<String, dynamic> json) {
    final root = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : (json['data'] is Map
            ? Map<String, dynamic>.from(json['data'] as Map)
            : json);

    // Handle grouped keys: active / live, upcoming / scheduled, history / past / ended
    final hasGroupedKeys = root.containsKey('active') ||
        root.containsKey('live') ||
        root.containsKey('upcoming') ||
        root.containsKey('scheduled') ||
        root.containsKey('history') ||
        root.containsKey('past');

    if (hasGroupedKeys) {
      final activeList = _parseMeetingList(root['active'] ?? root['live']);
      final upcomingList =
          _parseMeetingList(root['upcoming'] ?? root['scheduled']);
      final historyList =
          _parseMeetingList(root['history'] ?? root['past'] ?? root['ended']);
      return ProjectMeetingsResponse(
        active: activeList,
        upcoming: upcomingList,
        history: historyList,
      );
    }

    // Handle flat list in `calls` or `data`
    final flatRaw = root['calls'] ?? json['data'];
    final all = _parseMeetingList(flatRaw);

    final active = <MeetingModel>[];
    final upcoming = <MeetingModel>[];
    final history = <MeetingModel>[];

    for (final m in all) {
      if (m.isLive) {
        active.add(m);
      } else if (m.isUpcoming) {
        upcoming.add(m);
      } else {
        history.add(m);
      }
    }

    return ProjectMeetingsResponse(
      active: active,
      upcoming: upcoming,
      history: history,
    );
  }
}

List<MeetingModel> _parseMeetingList(dynamic raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((e) => MeetingModel.fromJson(Map<String, dynamic>.from(e)))
      .toList();
}

int? _parseInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v != null) return int.tryParse(v.toString());
  return null;
}

DateTime? _parseDate(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  if (s.isEmpty) return null;
  return DateTime.tryParse(s);
}
