/// Comprehensive Admin System Analytics & KPIs
class AdminAnalytics {
  final int totalUsers;
  final int totalProjects;
  final int totalTasks;
  final int completedTasks;
  final int totalMessages;
  final int totalFiles;
  final double totalHours;
  final int openIssues;

  const AdminAnalytics({
    this.totalUsers = 0,
    this.totalProjects = 0,
    this.totalTasks = 0,
    this.completedTasks = 0,
    this.totalMessages = 0,
    this.totalFiles = 0,
    this.totalHours = 0.0,
    this.openIssues = 0,
  });

  factory AdminAnalytics.fromJson(Map<String, dynamic> json) {
    return AdminAnalytics(
      totalUsers: json['total_users'] is int
          ? json['total_users'] as int
          : int.tryParse(json['total_users']?.toString() ?? '0') ?? 0,
      totalProjects: json['total_projects'] is int
          ? json['total_projects'] as int
          : int.tryParse(json['total_projects']?.toString() ?? '0') ?? 0,
      totalTasks: json['total_tasks'] is int
          ? json['total_tasks'] as int
          : int.tryParse(json['total_tasks']?.toString() ?? '0') ?? 0,
      completedTasks: json['completed_tasks'] is int
          ? json['completed_tasks'] as int
          : int.tryParse(json['completed_tasks']?.toString() ?? '0') ?? 0,
      totalMessages: json['total_messages'] is int
          ? json['total_messages'] as int
          : int.tryParse(json['total_messages']?.toString() ?? '0') ?? 0,
      totalFiles: json['total_files'] is int
          ? json['total_files'] as int
          : int.tryParse(json['total_files']?.toString() ?? '0') ?? 0,
      totalHours: json['total_hours'] is num
          ? (json['total_hours'] as num).toDouble()
          : double.tryParse(json['total_hours']?.toString() ?? '0.0') ?? 0.0,
      openIssues: json['open_issues'] is int
          ? json['open_issues'] as int
          : int.tryParse(json['open_issues']?.toString() ?? '0') ?? 0,
    );
  }
}
