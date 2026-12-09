import 'package:flutter/material.dart';
import 'package:projectchat/app/app_state.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/controllers/dashboard_controller.dart';
import 'package:projectchat/features/personalization/models/dashboard_model.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_activity_logs_section.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_deadlines_section.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_error_view.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_header.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_loading_view.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_my_tasks_section.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_projects_section.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_recent_dms_section.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_stats_grid.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_weekly_activity_card.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_wiki_hub_banner.dart';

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

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final appState = AppStateScope.of(context);
    final user = appState.currentUser;
    final data = _controller.dashboardData;

    if (_controller.isLoading && data == null) {
      return const DashboardLoadingView();
    }

    if (_controller.errorMessage != null && data == null) {
      return DashboardErrorView(
        errorMessage: _controller.errorMessage,
        onRetry: () => _controller.fetchDashboardData(),
      );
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
          DashboardHeader(
            userName: user.name,
            roleName: appState.activeRole.name,
          ),
          const SizedBox(height: 18),
          DashboardStatsGrid(stats: stats),
          const SizedBox(height: 18),
          if (data != null && data.weeklyActivity.isNotEmpty) ...[
            DashboardWeeklyActivityCard(items: data.weeklyActivity),
            const SizedBox(height: 18),
          ],
          if (data != null && data.projects.isNotEmpty) ...[
            DashboardProjectsSection(
              projects: data.projects,
              onOpenChat: widget.onOpenChat,
            ),
            const SizedBox(height: 18),
          ],
          if (data != null && data.myTasks.isNotEmpty) ...[
            DashboardMyTasksSection(tasks: data.myTasks),
            const SizedBox(height: 18),
          ],
          if (data != null && data.recentDms.isNotEmpty) ...[
            DashboardRecentDmsSection(dms: data.recentDms),
            const SizedBox(height: 18),
          ],
          if (data != null && data.deadlines.isNotEmpty) ...[
            DashboardDeadlinesSection(deadlines: data.deadlines),
            const SizedBox(height: 18),
          ],
          const DashboardWikiHubBanner(),
          const SizedBox(height: 18),
          if (data != null && data.activityLogs.isNotEmpty) ...[
            DashboardActivityLogsSection(logs: data.activityLogs),
            const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }
}
