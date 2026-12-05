import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/app/app_state.dart';
import 'package:projectchat/data/widgets/pills.dart';
import 'package:projectchat/data/widgets/section_card.dart';
import 'package:projectchat/data/widgets/shimmer_loading.dart';
import 'package:projectchat/features/personalization/controllers/dashboard_controller.dart';
import 'package:projectchat/features/personalization/models/dashboard_model.dart';
import 'package:projectchat/features/project/screens/dm/dm_conversations/dm_conversations_screen.dart';
import 'package:projectchat/features/project/screens/dm/dm_chat/dm_chat_screen.dart';
import 'package:projectchat/features/task/screens/tasks/tasks/tasks_screen.dart';
import 'package:projectchat/features/wiki/screens/wiki_hub/wiki_hub_screen.dart';

/// Production-ready Dashboard Screen consuming live data from GET {{baseUrl}}/dashboard
class DashboardScreen extends StatefulWidget {
  final VoidCallback onOpenChat;
  const DashboardScreen({super.key, required this.onOpenChat});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardController _controller = DashboardController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerUpdate);
    _controller.fetchDashboardData();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Color _parseHexColor(String hex, Color fallback) {
    try {
      final clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) {
        return Color(int.parse('FF$clean', radix: 16));
      } else if (clean.length == 8) {
        return Color(int.parse(clean, radix: 16));
      }
    } catch (_) {}
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final user = AppStateScope.of(context).currentUser;
    final appState = AppStateScope.of(context);
    final data = _controller.dashboardData;

    if (_controller.isLoading && data == null) {
      return _buildLoadingState(c);
    }

    if (_controller.errorMessage != null && data == null) {
      return _buildErrorState(c);
    }

    final stats = data?.stats ?? const DashboardStats();

    return RefreshIndicator(
      color: c.accent,
      onRefresh: () => _controller.fetchDashboardData(isRefresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Header Greeting & Role Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${_getGreeting()}, ${user.name.split(' ').first} 👋',
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: c.accent.withAlpha(25),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: c.accent.withAlpha(60)),
                          ),
                          child: Text(
                            appState.activeRole.name.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: c.accent,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "Here's what's happening across your workspace today.",
                      style: TextStyle(color: c.textMuted, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // KPI Stat Cards Grid (Live from API)
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.38,
            children: [
              _StatCard(
                label: 'Active Projects',
                value: '${stats.activeProjects}',
                trend: '${stats.totalProjects} total',
                up: true,
                icon: Icons.workspaces_rounded,
                color: c.accent,
              ),
              _StatCard(
                label: 'Open Tasks',
                value: '${stats.openTasks}',
                trend: '${stats.completedTasks} completed',
                up: stats.openTasks < 40,
                icon: Icons.task_alt_rounded,
                color: const Color(0xFF3B82F6),
              ),
              _StatCard(
                label: 'Due This Week',
                value: '${stats.tasksDueWeek}',
                trend:
                    stats.tasksDueWeek > 0 ? 'Action required' : 'On schedule',
                up: stats.tasksDueWeek == 0 ? true : null,
                icon: Icons.event_note_rounded,
                color: const Color(0xFFF59E0B),
              ),
              _StatCard(
                label: 'On-Time Delivery',
                value: '${stats.onTimeRate}%',
                trend: stats.onTimeRate >= 80
                    ? 'Target achieved'
                    : 'Needs attention',
                up: stats.onTimeRate >= 80,
                icon: Icons.verified_rounded,
                color: const Color(0xFF10B981),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Weekly Activity Bar Trend (from API)
          if (data != null && data.weeklyActivity.isNotEmpty) ...[
            _buildWeeklyActivityCard(c, data.weeklyActivity),
            const SizedBox(height: 18),
          ],

          // Active Projects (Live from API)
          if (data != null && data.projects.isNotEmpty) ...[
            _buildProjectsSection(c, data.projects),
            const SizedBox(height: 18),
          ],

          // My Assigned Tasks (Live from API)
          if (data != null && data.myTasks.isNotEmpty) ...[
            _buildMyTasksSection(c, data.myTasks),
            const SizedBox(height: 18),
          ],

          // Recent Direct Messages (Live from API)
          if (data != null && data.recentDms.isNotEmpty) ...[
            _buildRecentDmsSection(c, data.recentDms),
            const SizedBox(height: 18),
          ],

          // Upcoming Deadlines & Calendar (Live from API)
          if (data != null && data.deadlines.isNotEmpty) ...[
            _buildDeadlinesSection(c, data.deadlines),
            const SizedBox(height: 18),
          ],

          // Knowledge Base & Wiki Section
          _buildWikiHubBanner(c),
          const SizedBox(height: 18),

          // Activity Logs Stream (Live from API)
          if (data != null && data.activityLogs.isNotEmpty) ...[
            _buildActivityLogsSection(c, data.activityLogs),
            const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }

  /// Knowledge Base & Wiki Quick Access Banner
  Widget _buildWikiHubBanner(AppColors c) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const WikiHubScreen()),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border.withAlpha(50)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: c.accentSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  Icon(Icons.auto_stories_rounded, color: c.accent, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Knowledge Base & Wiki',
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Read engineering architecture, guides & docs',
                    style: TextStyle(fontSize: 12, color: c.textMuted),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: c.textMuted),
          ],
        ),
      ),
    );
  }

  /// Weekly Activity Bar Chart
  Widget _buildWeeklyActivityCard(AppColors c, List<WeeklyActivityItem> items) {
    final maxCount =
        items.fold<int>(1, (max, item) => item.count > max ? item.count : max);

    return SectionCard(
      title: 'Weekly Velocity',
      child: Column(
        children: [
          const SizedBox(height: 8),
          SizedBox(
            height: 115,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: items.map((item) {
                final ratio = maxCount > 0
                    ? (item.count / maxCount).clamp(0.08, 1.0)
                    : 0.08;
                final isHighlight = item.count > 0;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.count > 0)
                      Text(
                        '${item.count}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: c.accent,
                        ),
                      )
                    else
                      const SizedBox(height: 14),
                    const SizedBox(height: 4),
                    Container(
                      width: 20,
                      height: 52 * ratio,
                      decoration: BoxDecoration(
                        color: isHighlight ? c.accent : c.border.withAlpha(120),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.day,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            isHighlight ? FontWeight.w700 : FontWeight.w500,
                        color: isHighlight ? c.textPrimary : c.textMuted,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// Active Projects Section
  Widget _buildProjectsSection(AppColors c, List<DashboardProject> projects) {
    return SectionCard(
      title: 'Active Projects',
      trailing: TextButton.icon(
        onPressed: widget.onOpenChat,
        icon: const Icon(Icons.arrow_forward_rounded, size: 14),
        label: const Text('View all',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        ),
      ),
      child: Column(
        children: projects.take(5).map((p) {
          final projColor = _parseHexColor(p.color, c.accent);
          return InkWell(
            onTap: () {
              // Navigates to project details or chat
              widget.onOpenChat();
            },
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 38,
                    decoration: BoxDecoration(
                      color: projColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                p.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '${p.progress}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: projColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (p.progress / 100.0).clamp(0.0, 1.0),
                            backgroundColor: c.border.withAlpha(80),
                            valueColor: AlwaysStoppedAnimation(projColor),
                            minHeight: 5,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(Icons.task_alt_rounded,
                                size: 12, color: c.textMuted),
                            const SizedBox(width: 3),
                            Text('${p.tasksCount} tasks',
                                style: TextStyle(
                                    fontSize: 11, color: c.textMuted)),
                            const SizedBox(width: 10),
                            Icon(Icons.people_outline_rounded,
                                size: 12, color: c.textMuted),
                            const SizedBox(width: 3),
                            Text('${p.membersCount} members',
                                style: TextStyle(
                                    fontSize: 11, color: c.textMuted)),
                            if (p.role != null) ...[
                              const Spacer(),
                              Text(
                                p.role!.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// My Tasks Section
  Widget _buildMyTasksSection(AppColors c, List<DashboardTask> tasks) {
    return SectionCard(
      title: 'My Assigned Tasks',
      trailing: TextButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TasksScreen()),
          );
        },
        icon: const Icon(Icons.arrow_forward_rounded, size: 14),
        label: const Text('View all',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        ),
      ),
      child: Column(
        children: tasks.take(4).map((t) {
          final pColor = _parseHexColor(t.projectColor, c.accent);
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.pageBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.border.withAlpha(80)),
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 32,
                  decoration: BoxDecoration(
                    color: pColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (t.projectName.isNotEmpty)
                            Text(
                              t.projectName,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: c.textMuted,
                                  fontWeight: FontWeight.w500),
                            ),
                          if (t.deadline != null) ...[
                            Text(' · ', style: TextStyle(color: c.textMuted)),
                            Icon(Icons.calendar_today_rounded,
                                size: 10, color: c.textMuted),
                            const SizedBox(width: 2),
                            Text(
                              _formatDate(t.deadline),
                              style:
                                  TextStyle(fontSize: 11, color: c.textMuted),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill(t.status),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Safe User Avatar with Image Error Handling & Initials Fallback
  Widget _buildUserAvatar({
    required String name,
    required String initials,
    String? avatarUrl,
    Color? bgColor,
    double radius = 18,
  }) {
    final fallback = CircleAvatar(
      radius: radius,
      backgroundColor: bgColor ?? const Color(0xFF6D5BD0),
      child: Text(
        initials.isNotEmpty
            ? initials
            : (name.isNotEmpty ? name[0].toUpperCase() : 'U'),
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.7,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    if (avatarUrl == null || avatarUrl.trim().isEmpty) {
      return fallback;
    }

    return ClipOval(
      child: Image.network(
        avatarUrl.trim(),
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return fallback;
        },
      ),
    );
  }

  /// Recent DMs Section
  Widget _buildRecentDmsSection(AppColors c, List<DashboardRecentDm> dms) {
    return SectionCard(
      title: 'Recent Direct Messages',
      trailing: TextButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DmConversationsScreen()),
          );
        },
        icon: const Icon(Icons.arrow_forward_rounded, size: 14),
        label: const Text('Open Chat',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        ),
      ),
      child: Column(
        children: dms.take(3).map((dm) {
          final u = dm.otherUser;
          final avatarColor =
              _parseHexColor(u.avatarColor ?? '#00B8A9', c.accent);

          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DmChatScreen(userId: u.id),
                ),
              );
            },
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
              child: Row(
                children: [
                  _buildUserAvatar(
                    name: u.name,
                    initials: u.initials,
                    avatarUrl: u.avatarUrl,
                    bgColor: avatarColor,
                    radius: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          u.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dm.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12,
                              color: dm.unread ? c.textPrimary : c.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dm.time,
                    style: TextStyle(fontSize: 10.5, color: c.textMuted),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Upcoming Deadlines Section
  Widget _buildDeadlinesSection(
      AppColors c, List<DashboardDeadline> deadlines) {
    return SectionCard(
      title: 'Upcoming Deadlines & Events',
      child: Column(
        children: deadlines.take(4).map((d) {
          IconData icon = Icons.event_rounded;
          Color badgeColor = c.accent;

          if (d.type == 'meeting') {
            icon = Icons.video_call_rounded;
            badgeColor = const Color(0xFF3B82F6);
          } else if (d.type == 'release' || d.type == 'milestone') {
            icon = Icons.rocket_launch_rounded;
            badgeColor = const Color(0xFFF59E0B);
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: c.pageBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: badgeColor.withAlpha(25),
                  child: Icon(icon, size: 16, color: badgeColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${d.projectName.isNotEmpty ? d.projectName : 'Workspace'} · ${_formatDate(d.eventDate)} ${d.eventTime ?? ''}',
                        style: TextStyle(fontSize: 11.5, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                PriorityPill(d.priority),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Activity Logs Section
  Widget _buildActivityLogsSection(
      AppColors c, List<DashboardActivityLog> logs) {
    return SectionCard(
      title: 'Recent Activity Feed',
      child: Column(
        children: logs.take(6).map((log) {
          final uName = log.user?.name ?? 'Team Member';
          final uInitials = log.user?.initials ?? 'TM';
          final uColor =
              _parseHexColor(log.user?.avatarColor ?? '#6D5BD0', c.accent);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildUserAvatar(
                  name: uName,
                  initials: uInitials,
                  avatarUrl: log.user?.avatarUrl,
                  bgColor: uColor,
                  radius: 14,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style:
                              TextStyle(color: c.textPrimary, fontSize: 12.5),
                          children: [
                            TextSpan(
                              text: '$uName ',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: log.description),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (log.projectName != null &&
                              log.projectName!.isNotEmpty) ...[
                            Text(
                              log.projectName!,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: c.accent,
                                  fontWeight: FontWeight.w600),
                            ),
                            Text(' · ', style: TextStyle(color: c.textMuted)),
                          ],
                          Text(
                            _formatRelativeTime(log.createdAt),
                            style: TextStyle(fontSize: 11, color: c.textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final dt = DateTime.parse(dateStr);
      return '${dt.month}/${dt.day}';
    } catch (_) {
      return dateStr;
    }
  }

  String _formatRelativeTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final dt = DateTime.parse(dateStr);
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return '${dt.month}/${dt.day}';
    } catch (_) {
      return dateStr;
    }
  }

  /// Shimmer / Skeleton Loading State
  Widget _buildLoadingState(AppColors c) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Header Greeting Skeleton
          const Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ShimmerBox(width: 160, height: 24, borderRadius: 6),
                      SizedBox(width: 8),
                      ShimmerBox(width: 55, height: 20, borderRadius: 6),
                    ],
                  ),
                  SizedBox(height: 6),
                  ShimmerBox(width: 240, height: 14, borderRadius: 4),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 2x2 KPI Stat Cards Grid Skeleton
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.38,
            children: List.generate(
              4,
              (index) => Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border.withAlpha(80)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ShimmerBox(width: 75, height: 12, borderRadius: 4),
                        ShimmerCircle(size: 26),
                      ],
                    ),
                    ShimmerBox(width: 50, height: 24, borderRadius: 6),
                    ShimmerBox(width: 85, height: 10, borderRadius: 4),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Weekly Velocity Chart Skeleton
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border.withAlpha(80)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBox(width: 120, height: 16, borderRadius: 4),
                const SizedBox(height: 20),
                const SizedBox(
                  height: 90,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ShimmerBox(width: 20, height: 35, borderRadius: 5),
                      ShimmerBox(width: 20, height: 60, borderRadius: 5),
                      ShimmerBox(width: 20, height: 45, borderRadius: 5),
                      ShimmerBox(width: 20, height: 75, borderRadius: 5),
                      ShimmerBox(width: 20, height: 30, borderRadius: 5),
                      ShimmerBox(width: 20, height: 50, borderRadius: 5),
                      ShimmerBox(width: 20, height: 25, borderRadius: 5),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(
                    7,
                    (i) => const ShimmerBox(
                        width: 20, height: 10, borderRadius: 3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Active Projects Section Skeleton
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border.withAlpha(80)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerBox(width: 110, height: 16, borderRadius: 4),
                    ShimmerBox(width: 60, height: 14, borderRadius: 4),
                  ],
                ),
                const SizedBox(height: 16),
                ...List.generate(
                  2,
                  (i) => const Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        ShimmerBox(width: 10, height: 38, borderRadius: 4),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShimmerBox(
                                  width: 140, height: 14, borderRadius: 4),
                              SizedBox(height: 8),
                              ShimmerBox(height: 5, borderRadius: 4),
                              SizedBox(height: 8),
                              ShimmerBox(
                                  width: 110, height: 10, borderRadius: 4),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Error State with Retry CTA
  Widget _buildErrorState(AppColors c) {
    return Scaffold(
      backgroundColor: c.pageBg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_rounded, size: 48, color: c.danger),
              const SizedBox(height: 16),
              const Text(
                'Unable to load dashboard',
                style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 17,
                    fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                _controller.errorMessage ??
                    'Something went wrong while fetching workspace data.',
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => _controller.fetchDashboardData(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String trend;
  final bool? up;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.trend,
    required this.up,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final trendColor =
        up == null ? c.textMuted : (up! ? const Color(0xFF10B981) : c.danger);
    final trendIcon = up == null
        ? Icons.horizontal_rule_rounded
        : (up! ? Icons.trending_up_rounded : Icons.trending_down_rounded);

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(trendIcon, size: 13, color: trendColor),
                  const SizedBox(width: 3),
                  Text(
                    trend,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: trendColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: TextStyle(
                fontSize: 12, color: c.textMuted, fontWeight: FontWeight.w500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
