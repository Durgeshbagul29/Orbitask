import 'package:sarachat/shared/models/user.dart';
import 'package:sarachat/features/projects/data/models/project.dart';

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
}
