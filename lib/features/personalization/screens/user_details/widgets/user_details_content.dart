import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/user_details_model.dart';
import '../../settings/widgets/activity_section.dart';
import '../../settings/widgets/profile_header.dart';
import '../../settings/widgets/projects_section.dart';
import '../../settings/widgets/task_stats_section.dart';
import '../../settings/widgets/user_info_card.dart';

/// Main scrollable body for [UserDetailsScreen] showing profile header,
/// task statistics, assigned projects, and recent activity.
class UserDetailsContent extends StatelessWidget {
  final UserProfileData user;
  final UserTaskStats? taskStats;
  final List<UserProjectItem> projects;
  final List<UserActivityItem> activities;
  final Future<void> Function() onRefresh;

  const UserDetailsContent({
    super.key,
    required this.user,
    required this.taskStats,
    required this.projects,
    required this.activities,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return RefreshIndicator(
      color: c.accent,
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          56 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Profile Header
            ProfileHeader(user: user),
            const SizedBox(height: 16),

            // 2. Task Statistics
            if (taskStats != null) ...[
              UserInfoCard(
                title: 'Task Statistics',
                subtitle: 'Overview of assigned workloads & progress',
                icon: Icons.analytics_outlined,
                child: TaskStatsSection(stats: taskStats!),
              ),
              const SizedBox(height: 16),
            ],

            // 3. Projects Section
            UserInfoCard(
              title: 'Assigned Projects',
              subtitle:
                  '${projects.length} ${projects.length == 1 ? 'project' : 'projects'} involved',
              icon: Icons.folder_outlined,
              child: ProjectsSection(projects: projects),
            ),
            const SizedBox(height: 16),

            // 4. Recent Activity Section
            UserInfoCard(
              title: 'Recent Activity',
              subtitle: 'Latest actions, tasks, and discussions',
              icon: Icons.history_rounded,
              child: ActivitySection(activities: activities),
            ),
          ],
        ),
      ),
    );
  }
}
