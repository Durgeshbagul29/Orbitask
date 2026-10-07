import 'package:sarachat/shared/models/user.dart';
import 'package:sarachat/features/projects/data/models/project.dart';
import 'package:sarachat/features/tasks/data/models/task_item.dart';
import 'package:sarachat/features/chat/data/models/chat_message.dart';
import 'package:sarachat/features/files/data/models/file_item.dart';
import 'package:sarachat/features/issues/data/models/issue.dart';
import 'package:sarachat/features/calendar/data/models/calendar_event.dart';

/// All mock/seed data for SaraChat. No network calls anywhere in this app —
/// every screen reads from here and mutates these in-memory lists directly.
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

  void addMemberToProject(String projectId, String userId) {
    final project = projectById(projectId);
    if (!project.teamIds.contains(userId)) {
      project.teamIds.add(userId);
    }
  }

  void removeMemberFromProject(String projectId, String userId) {
    final project = projectById(projectId);
    project.teamIds.remove(userId);
  }

  void addProject(Project project) {
    projects.insert(0, project);
    if (!chatByProject.containsKey(project.id)) {
      chatByProject[project.id] = [
        ChatMessage(
          id: 'm_${DateTime.now().millisecondsSinceEpoch}',
          projectId: project.id,
          senderId: project.teamIds.isNotEmpty ? project.teamIds.first : 'u1',
          text: '👋 Welcome to #${project.name}! Project created.',
          time: 'Just now',
        ),
      ];
    }
  }

  void deleteProject(String projectId) {
    projects.removeWhere((p) => p.id == projectId);
    chatByProject.remove(projectId);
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

  /// Single chat thread per project (no channels).
  final Map<String, List<ChatMessage>> chatByProject = {
    'p1': [
      ChatMessage(
          id: 'm1',
          projectId: 'p1',
          senderId: 'u2',
          text: 'Morning team — standup notes are up, please check the '
              'sprint board before our 11am sync.',
          time: '9:02 AM',
          pinned: true),
      ChatMessage(
          id: 'm2',
          projectId: 'p1',
          senderId: 'u3',
          text: 'Pushed the new onboarding flow mockups, would love a look '
              'from @Arjun Mehta when you get a sec.',
          time: '9:14 AM',
          attachmentName: 'onboarding-flow-v3.fig',
          attachmentSize: '4.2 MB'),
      ChatMessage(
          id: 'm3',
          projectId: 'p1',
          senderId: 'u7',
          text: 'Nice, this looks a lot cleaner than v2 👍',
          time: '9:20 AM',
          reactions: {'👍': 3, '🎉': 1}),
      ChatMessage(
          id: 'm4',
          projectId: 'p1',
          senderId: 'u1',
          text: 'Great progress this week — sharing a screenshot from the '
              'latest build.',
          time: '11:41 AM',
          hasImage: true,
          reactions: {'❤️': 2}),
    ],
    'p2': [
      ChatMessage(
          id: 'm5',
          projectId: 'p2',
          senderId: 'u5',
          text: 'Updated the portal nav wireframes based on last week\'s '
              'feedback.',
          time: 'Yesterday',
          attachmentName: 'portal-nav-wireframes.pdf',
          attachmentSize: '1.1 MB'),
      ChatMessage(
          id: 'm6',
          projectId: 'p2',
          senderId: 'u4',
          text: 'Billing API contract is finalized, sending the doc over.',
          time: 'Yesterday',
          reactions: {'👍': 2}),
      ChatMessage(
          id: 'm7',
          projectId: 'p2',
          senderId: 'u2',
          text: 'Thanks both — let\'s review in tomorrow\'s sync.',
          time: '9:05 AM'),
    ],
    'p3': [
      ChatMessage(
          id: 'm8',
          projectId: 'p3',
          senderId: 'u8',
          text: 'Kicking off analytics suite planning — data sources doc '
              'attached.',
          time: 'Mon',
          attachmentName: 'data-sources.xlsx',
          attachmentSize: '380 KB',
          pinned: true),
      ChatMessage(
          id: 'm9',
          projectId: 'p3',
          senderId: 'u1',
          text: 'Looks good, let\'s scope the first milestone this week.',
          time: 'Mon'),
    ],
    'p4': [
      ChatMessage(
          id: 'm10',
          projectId: 'p4',
          senderId: 'u6',
          text: 'Regression pass is 75% done, a couple of edge cases in '
              'refunds flagged.',
          time: '8:40 AM',
          reactions: {'👍': 1}),
      ChatMessage(
          id: 'm11',
          projectId: 'p4',
          senderId: 'u2',
          text: '@Ravi Kulkarni can you file issues for those so we track '
              'them properly?',
          time: '8:44 AM'),
      ChatMessage(
          id: 'm12',
          projectId: 'p4',
          senderId: 'u3',
          text: 'On it, will have them logged by EOD.',
          time: '8:46 AM'),
    ],
    'p5': [
      ChatMessage(
          id: 'm13',
          projectId: 'p5',
          senderId: 'u5',
          text: 'Heads up — homepage hero is blocked on final copy from '
              'marketing.',
          time: '2 days ago',
          reactions: {'🎉': 0}),
      ChatMessage(
          id: 'm14',
          projectId: 'p5',
          senderId: 'u7',
          text: 'Image assets are optimized and ready to drop in once '
              'copy lands.',
          time: 'Yesterday'),
    ],
  };

  final List<FileItem> files = const [
    FileItem(
        id: 'f1',
        projectId: 'p1',
        name: 'onboarding-flow-v3.fig',
        type: 'design',
        size: '4.2 MB',
        uploaderId: 'u3',
        date: '2026-09-08'),
    FileItem(
        id: 'f2',
        projectId: 'p2',
        name: 'portal-nav-wireframes.pdf',
        type: 'document',
        size: '1.1 MB',
        uploaderId: 'u5',
        date: '2026-09-07'),
    FileItem(
        id: 'f3',
        projectId: 'p4',
        name: 'billing-api-contract.json',
        type: 'api',
        size: '48 KB',
        uploaderId: 'u4',
        date: '2026-09-07'),
    FileItem(
        id: 'f4',
        projectId: 'p3',
        name: 'data-sources.xlsx',
        type: 'document',
        size: '380 KB',
        uploaderId: 'u8',
        date: '2026-09-04'),
    FileItem(
        id: 'f5',
        projectId: 'p1',
        name: 'build-screenshot.png',
        type: 'image',
        size: '890 KB',
        uploaderId: 'u1',
        date: '2026-09-09'),
    FileItem(
        id: 'f6',
        projectId: 'p2',
        name: 'sprint-demo-recording.mp4',
        type: 'video',
        size: '86 MB',
        uploaderId: 'u2',
        date: '2026-09-05'),
    FileItem(
        id: 'f7',
        projectId: 'p3',
        name: 'q3-delivery-report.pdf',
        type: 'report',
        size: '640 KB',
        uploaderId: 'u1',
        date: '2026-09-01'),
    FileItem(
        id: 'f8',
        projectId: 'p5',
        name: 'hero-image-assets.zip',
        type: 'image',
        size: '12 MB',
        uploaderId: 'u7',
        date: '2026-09-06'),
    FileItem(
        id: 'f9',
        projectId: 'p1',
        name: 'mobile-app-spec-v2.pdf',
        type: 'document',
        size: '2.4 MB',
        uploaderId: 'u2',
        date: '2026-09-10'),
    FileItem(
        id: 'f10',
        projectId: 'p4',
        name: 'pci-compliance-checklist.pdf',
        type: 'document',
        size: '512 KB',
        uploaderId: 'u6',
        date: '2026-09-09'),
    FileItem(
        id: 'f11',
        projectId: 'p5',
        name: 'brand-guidelines-2026.pdf',
        type: 'design',
        size: '5.8 MB',
        uploaderId: 'u5',
        date: '2026-09-03'),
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

  final List<CalEvent> calendarEvents = [
    CalEvent(
        id: 'c1',
        title: 'Payments Migration go-live',
        type: 'release',
        projectId: 'p4',
        date: DateTime(2026, 9, 25),
        time: '10:00 AM',
        priority: 'Urgent',
        assigneeId: 'u2'),
    CalEvent(
        id: 'c2',
        title: 'Marketing site copy deadline',
        type: 'task',
        projectId: 'p5',
        date: DateTime(2026, 9, 18),
        time: '5:00 PM',
        priority: 'High',
        assigneeId: 'u5'),
    CalEvent(
        id: 'c3',
        title: 'Sprint review',
        type: 'meeting',
        projectId: 'p1',
        date: DateTime(2026, 9, 15),
        time: '4:00 PM',
        priority: 'Medium',
        assigneeId: 'u1'),
    CalEvent(
        id: 'c4',
        title: 'Regression sign-off',
        type: 'task',
        projectId: 'p4',
        date: DateTime(2026, 9, 16),
        time: '2:00 PM',
        priority: 'Urgent',
        assigneeId: 'u6'),
    CalEvent(
        id: 'c5',
        title: 'Design crit',
        type: 'meeting',
        projectId: 'p2',
        date: DateTime(2026, 9, 17),
        time: '11:00 AM',
        priority: 'Low',
        assigneeId: 'u5'),
    CalEvent(
        id: 'c6',
        title: 'Analytics kickoff milestone',
        type: 'release',
        projectId: 'p3',
        date: DateTime(2026, 9, 22),
        time: '9:00 AM',
        priority: 'Medium',
        assigneeId: 'u8'),
    CalEvent(
        id: 'c7',
        title: 'Customer Portal 2.0 beta',
        type: 'release',
        projectId: 'p2',
        date: DateTime(2026, 11, 30),
        time: '9:00 AM',
        priority: 'High',
        assigneeId: 'u2'),
    CalEvent(
        id: 'c8',
        title: 'Mobile App Revamp launch',
        type: 'release',
        projectId: 'p1',
        date: DateTime(2026, 10, 12),
        time: '9:00 AM',
        priority: 'Urgent',
        assigneeId: 'u1'),
    CalEvent(
        id: 'c9',
        title: 'QA sync',
        type: 'meeting',
        projectId: 'p4',
        date: DateTime(2026, 9, 14),
        time: '3:00 PM',
        priority: 'Medium',
        assigneeId: 'u6'),
    CalEvent(
        id: 'c10',
        title: 'Onboarding flow review',
        type: 'task',
        projectId: 'p1',
        date: DateTime(2026, 9, 20),
        time: '1:00 PM',
        priority: 'High',
        assigneeId: 'u3'),
    CalEvent(
        id: 'c11',
        title: 'Analytics data warehouse deadline',
        type: 'task',
        projectId: 'p3',
        date: DateTime(2027, 1, 15),
        time: '5:00 PM',
        priority: 'Medium',
        assigneeId: 'u4'),
    CalEvent(
        id: 'c12',
        title: 'Portal design handoff',
        type: 'task',
        projectId: 'p2',
        date: DateTime(2026, 9, 24),
        time: '11:00 AM',
        priority: 'Medium',
        assigneeId: 'u5'),
    CalEvent(
        id: 'c13',
        title: 'All-hands',
        type: 'meeting',
        projectId: 'p1',
        date: DateTime(2026, 9, 29),
        time: '10:00 AM',
        priority: 'Low',
        assigneeId: 'u1'),
    CalEvent(
        id: 'c14',
        title: 'Marketing Site Refresh launch',
        type: 'release',
        projectId: 'p5',
        date: DateTime(2026, 9, 18),
        time: '9:00 AM',
        priority: 'Urgent',
        assigneeId: 'u5'),
  ];

  final List<Map<String, String>> recentActivity = const [
    {
      'text': "Sara moved 'Design onboarding empty states' to In Progress",
      'time': '12m ago'
    },
    {'text': 'Arjun mentioned you in Mobile App Revamp', 'time': '38m ago'},
    {
      'text': "Devon uploaded billing-api-contract.json",
      'time': '1h ago',
    },
    {
      'text': "Ravi filed a new issue: 'Push notification crash on Android'",
      'time': '2h ago',
    },
    {'text': 'Naomi updated Marketing Site Refresh to 52%', 'time': '4h ago'},
    {
      'text': "Tomas scheduled 'Analytics kickoff milestone'",
      'time': 'Yesterday',
    },
  ];

  /// Deprecated mock notifications list - replaced with real Notifications module API
  final List<Map<String, String>> notifications = const [];

  final List<Map<String, dynamic>> directMessages = const [
    {
      'userId': 'u2',
      'preview': "Thanks both — let's review in tomorrow's sync.",
      'unread': 0,
    },
    {
      'userId': 'u5',
      'preview': 'Sent over the updated wireframes, take a look?',
      'unread': 2,
    },
    {
      'userId': 'u7',
      'preview': 'Image assets are ready whenever copy lands.',
      'unread': 0,
    },
    {
      'userId': 'u6',
      'preview': 'Filed those edge-case issues, check Issues tab.',
      'unread': 1,
    },
  ];
}
