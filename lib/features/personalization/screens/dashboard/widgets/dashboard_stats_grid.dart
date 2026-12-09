import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/models/dashboard_model.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_stat_card.dart';

/// 2x2 KPI stat cards grid displaying live workspace metrics.
class DashboardStatsGrid extends StatelessWidget {
  final DashboardStats stats;

  const DashboardStatsGrid({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.38,
      children: [
        DashboardStatCard(
          label: 'Active Projects',
          value: '${stats.activeProjects}',
          trend: '${stats.totalProjects} total',
          up: true,
          icon: Icons.workspaces_rounded,
          color: c.accent,
        ),
        DashboardStatCard(
          label: 'Open Tasks',
          value: '${stats.openTasks}',
          trend: '${stats.completedTasks} completed',
          up: stats.openTasks < 40,
          icon: Icons.task_alt_rounded,
          color: const Color(0xFF3B82F6),
        ),
        DashboardStatCard(
          label: 'Due This Week',
          value: '${stats.tasksDueWeek}',
          trend: stats.tasksDueWeek > 0 ? 'Action required' : 'On schedule',
          up: stats.tasksDueWeek == 0 ? true : null,
          icon: Icons.event_note_rounded,
          color: const Color(0xFFF59E0B),
        ),
        DashboardStatCard(
          label: 'On-Time Delivery',
          value: '${stats.onTimeRate}%',
          trend: stats.onTimeRate >= 80 ? 'Target achieved' : 'Needs attention',
          up: stats.onTimeRate >= 80,
          icon: Icons.verified_rounded,
          color: const Color(0xFF10B981),
        ),
      ],
    );
  }
}
