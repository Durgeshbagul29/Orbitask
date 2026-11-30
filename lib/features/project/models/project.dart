class Project {
  final String id;
  final String name;
  final String status;
  final int progress;
  final int totalTasks;
  final int doneTasks;
  final String deadline;
  final List<String> teamIds;

  const Project({
    required this.id,
    required this.name,
    required this.status,
    required this.progress,
    required this.totalTasks,
    required this.doneTasks,
    required this.deadline,
    required this.teamIds,
  });
}
