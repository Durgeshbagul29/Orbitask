class TaskItem {
  final String id;
  final String title;
  final String projectId;
  final String assigneeId;
  final List<String> assigneeIds;
  final String priority; // Low, Medium, High, Urgent
  final String deadline;
  String status; // To Do, In Progress, Review, Testing, Completed, Blocked
  final int progress;
  final int comments;

  TaskItem({
    required this.id,
    required this.title,
    required this.projectId,
    required this.assigneeId,
    List<String>? assigneeIds,
    required this.priority,
    required this.deadline,
    required this.status,
    required this.progress,
    required this.comments,
  }) : assigneeIds = assigneeIds ?? [assigneeId];
}

const List<String> kTaskStatuses = [
  'To Do',
  'In Progress',
  'Review',
  'Testing',
  'Completed',
  'Blocked',
];
