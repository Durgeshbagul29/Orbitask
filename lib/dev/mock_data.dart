import 'package:sarachat/shared/models/user.dart';
import 'package:sarachat/features/projects/data/models/project.dart';
import 'package:sarachat/features/tasks/data/models/task_item.dart';
import 'package:sarachat/features/issues/data/models/issue.dart';

/// Seed data used as fallback for team directory and project member selection.
class MockData {
  MockData._();
  static final MockData instance = MockData._();

  final String currentUserId = 'u1';

  final List<AppUser> users = const [
    AppUser(
        id: 'u1',
        name: 'Durgesh Bagul',
        role: UserRole.admin,
        title: 'Senior Product Manager',
        email: 'durgesh.bagul@sarachat.com',
        phone: '+91 98765 43210'),
    AppUser(
        id: 'u2',
        name: 'Arjun Mehta',
        role: UserRole.manager,
        title: 'Engineering Manager',
        email: 'arjun.mehta@sarachat.com',
        phone: '+91 98765 43211'),
    AppUser(
        id: 'u3',
        name: 'Sara Iqbal',
        role: UserRole.employee,
        title: 'Frontend Developer',
        email: 'sara.iqbal@sarachat.com',
        phone: '+91 98765 43212'),
    AppUser(
        id: 'u4',
        name: 'Devon Clarke',
        role: UserRole.employee,
        title: 'Backend Developer',
        email: 'devon.clarke@sarachat.com',
        phone: '+91 98765 43213'),
    AppUser(
        id: 'u5',
        name: 'Naomi Chen',
        role: UserRole.manager,
        title: 'Design Lead',
        email: 'naomi.chen@sarachat.com',
        phone: '+91 98765 43214'),
    AppUser(
        id: 'u6',
        name: 'Ravi Kulkarni',
        role: UserRole.employee,
        title: 'QA Engineer',
        email: 'ravi.kulkarni@sarachat.com',
        phone: '+91 98765 43215'),
    AppUser(
        id: 'u7',
        name: 'Lena Fischer',
        role: UserRole.employee,
        title: 'Mobile Developer',
        email: 'lena.fischer@sarachat.com',
        phone: '+91 98765 43216'),
    AppUser(
        id: 'u8',
        name: 'Tomas Alvarez',
        role: UserRole.admin,
        title: 'VP of Engineering',
        email: 'tomas.alvarez@sarachat.com',
        phone: '+91 98765 43217'),
  ];

  AppUser userById(String id) =>
      users.firstWhere((u) => u.id == id, orElse: () => users.first);

  final List<Project> projects = [
    const Project(
        id: 'p1',
        name: 'Mobile App Revamp',
        status: 'In Progress',
        progress: 68,
        totalTasks: 42,
        doneTasks: 29,
        deadline: '2026-10-12',
        teamIds: ['u1', 'u2', 'u3', 'u7']),
    const Project(
        id: 'p2',
        name: 'Customer Portal 2.0',
        status: 'Active',
        progress: 41,
        totalTasks: 56,
        doneTasks: 23,
        deadline: '2026-11-30',
        teamIds: ['u2', 'u4', 'u5', 'u6']),
    const Project(
        id: 'p3',
        name: 'Internal Analytics Suite',
        status: 'Planning',
        progress: 8,
        totalTasks: 18,
        doneTasks: 1,
        deadline: '2027-01-15',
        teamIds: ['u1', 'u8', 'u4']),
    const Project(
        id: 'p4',
        name: 'Payments Migration',
        status: 'Testing',
        progress: 87,
        totalTasks: 30,
        doneTasks: 26,
        deadline: '2026-09-25',
        teamIds: ['u2', 'u6', 'u3']),
    const Project(
        id: 'p5',
        name: 'Marketing Site Refresh',
        status: 'Delayed',
        progress: 52,
        totalTasks: 20,
        doneTasks: 10,
        deadline: '2026-09-18',
        teamIds: ['u5', 'u7']),
  ];

  Project projectById(String id) =>
      projects.firstWhere((p) => p.id == id, orElse: () => projects.first);

  void addProject(Project project) {
    projects.insert(0, project);
  }

  final List<TaskItem> tasks = [
    TaskItem(
        id: 't1',
        title: 'Design onboarding empty states',
        projectId: 'p1',
        assigneeId: 'u3',
        priority: 'Medium',
        deadline: '2026-09-18',
        status: 'In Progress',
        progress: 55,
        comments: 4),
    TaskItem(
        id: 't2',
        title: 'Wire profile screen to new API',
        projectId: 'p1',
        assigneeId: 'u7',
        priority: 'High',
        deadline: '2026-09-20',
        status: 'To Do',
        progress: 0,
        comments: 1),
    TaskItem(
        id: 't3',
        title: 'Fix push notification crash on Android',
        projectId: 'p1',
        assigneeId: 'u7',
        priority: 'Urgent',
        deadline: '2026-09-14',
        status: 'Review',
        progress: 90,
        comments: 7),
    TaskItem(
        id: 't4',
        title: 'Build customer billing dashboard',
        projectId: 'p2',
        assigneeId: 'u4',
        priority: 'High',
        deadline: '2026-09-28',
        status: 'In Progress',
        progress: 40,
        comments: 2),
    TaskItem(
        id: 't5',
        title: 'Redesign portal navigation',
        projectId: 'p2',
        assigneeId: 'u5',
        priority: 'Medium',
        deadline: '2026-10-02',
        status: 'To Do',
        progress: 0,
        comments: 0),
    TaskItem(
        id: 't6',
        title: 'Set up analytics data warehouse schema',
        projectId: 'p3',
        assigneeId: 'u4',
        priority: 'Medium',
        deadline: '2026-11-10',
        status: 'To Do',
        progress: 5,
        comments: 0),
    TaskItem(
        id: 't7',
        title: 'QA regression pass on checkout flow',
        projectId: 'p4',
        assigneeId: 'u6',
        priority: 'Urgent',
        deadline: '2026-09-16',
        status: 'Testing',
        progress: 75,
        comments: 5),
    TaskItem(
        id: 't8',
        title: 'Reconcile ledger migration edge cases',
        projectId: 'p4',
        assigneeId: 'u2',
        priority: 'High',
        deadline: '2026-09-19',
        status: 'In Progress',
        progress: 60,
        comments: 3),
    TaskItem(
        id: 't9',
        title: 'Refresh homepage hero section',
        projectId: 'p5',
        assigneeId: 'u5',
        priority: 'Low',
        deadline: '2026-09-15',
        status: 'Blocked',
        progress: 30,
        comments: 6),
    TaskItem(
        id: 't10',
        title: 'Optimize image assets for mobile web',
        projectId: 'p5',
        assigneeId: 'u7',
        priority: 'Medium',
        deadline: '2026-09-17',
        status: 'Completed',
        progress: 100,
        comments: 2),
  ];

  final List<Issue> issues = [
    Issue(
        id: 'i1',
        title: 'Refund edge case fails on partial captures',
        projectId: 'p4',
        priority: 'Critical',
        status: 'In Progress',
        assigneeId: 'u6',
        comments: 5,
        createdAt: DateTime.now().subtract(const Duration(hours: 3))),
    Issue(
        id: 'i2',
        title: 'Push notification crash on Android 14',
        projectId: 'p1',
        priority: 'High',
        status: 'Testing',
        assigneeId: 'u7',
        comments: 3,
        createdAt: DateTime.now().subtract(const Duration(days: 1))),
    Issue(
        id: 'i3',
        title: 'Portal nav breaks on tablet breakpoint',
        projectId: 'p2',
        priority: 'Medium',
        status: 'Open',
        assigneeId: 'u5',
        comments: 1,
        createdAt: DateTime.now().subtract(const Duration(days: 2))),
    Issue(
        id: 'i4',
        title: 'Analytics schema missing timezone column',
        projectId: 'p3',
        priority: 'Low',
        status: 'Assigned',
        assigneeId: 'u4',
        comments: 0,
        createdAt: DateTime.now().subtract(const Duration(days: 4))),
    Issue(
        id: 'i5',
        title: 'Hero section CLS regression on mobile',
        projectId: 'p5',
        priority: 'Medium',
        status: 'Open',
        assigneeId: 'u7',
        comments: 2,
        createdAt: DateTime.now().subtract(const Duration(days: 5))),
    Issue(
        id: 'i6',
        title: 'Billing API returns stale currency rates',
        projectId: 'p2',
        priority: 'High',
        status: 'Resolved',
        assigneeId: 'u4',
        comments: 4,
        createdAt: DateTime.now().subtract(const Duration(days: 8))),
  ];
}
