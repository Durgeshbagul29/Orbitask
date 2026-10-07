class Issue {
  final String id;
  final String title;
  final String projectId;
  final String priority; // Low, Medium, High, Critical
  String status; // Open, Assigned, In Progress, Testing, Resolved, Closed
  final String assigneeId;
  final List<String> assigneeIds;
  final int comments;
  final DateTime createdAt;

  Issue({
    required this.id,
    required this.title,
    required this.projectId,
    required this.priority,
    required this.status,
    required this.assigneeId,
    List<String>? assigneeIds,
    required this.comments,
    DateTime? createdAt,
  })  : assigneeIds = assigneeIds ?? [assigneeId],
        createdAt = createdAt ?? DateTime.now();
}

const List<String> kIssueStatuses = [
  'Open',
  'Assigned',
  'In Progress',
  'Testing',
  'Resolved',
  'Closed',
];
