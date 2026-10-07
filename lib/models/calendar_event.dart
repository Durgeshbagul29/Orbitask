class CalEvent {
  final String id;
  final String title;
  final String type; // release, task, meeting
  final String projectId;
  final DateTime date;
  final String time;
  final String priority;
  final String assigneeId;
  final String notes;
  final bool completed;

  const CalEvent({
    required this.id,
    required this.title,
    required this.type,
    required this.projectId,
    required this.date,
    required this.time,
    required this.priority,
    required this.assigneeId,
    this.notes = '',
    this.completed = false,
  });

  String get emoji {
    switch (type) {
      case 'release':
        return '🚀';
      case 'task':
        return '📋';
      case 'meeting':
        return '📹';
      default:
        return '📌';
    }
  }
}
