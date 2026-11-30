import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../controllers/user_details_controller.dart';
import '../settings/widgets/activity_section.dart';
import '../settings/widgets/profile_header.dart';
import '../settings/widgets/projects_section.dart';
import '../settings/widgets/settings_shimmer_loader.dart';
import '../settings/widgets/task_stats_section.dart';
import '../settings/widgets/user_info_card.dart';

/// Reusable User Details Screen for viewing any user's profile, task stats, projects, and activities
class UserDetailsScreen extends StatefulWidget {
  final dynamic userId;
  final String? userName;

  const UserDetailsScreen({
    super.key,
    required this.userId,
    this.userName,
  });

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  late final UserDetailsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = UserDetailsController(userId: widget.userId);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final title =
            _controller.user?.name ?? widget.userName ?? 'User Profile';

        return Scaffold(
          backgroundColor: c.pageBg,
          appBar: AppBar(
            title: Text(title),
            centerTitle: false,
            elevation: 0,
            leading: Navigator.canPop(context)
                ? IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: c.textPrimary,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 20),
                tooltip: 'Refresh',
                onPressed: _controller.isLoading ? null : _controller.refresh,
              ),
            ],
          ),
          body: _buildBody(context, c),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AppColors c) {
    if (_controller.isLoading && _controller.userDetails == null) {
      return const UserDetailsShimmerLoader();
    }

    if (_controller.errorMessage != null && _controller.userDetails == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded, size: 48, color: c.danger),
              const SizedBox(height: 12),
              Text(
                'Failed to load profile',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Sora',
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _controller.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textMuted),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _controller.refresh,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final user = _controller.user;
    if (user == null) {
      return const SizedBox.shrink();
    }

    final stats = _controller.taskStats;
    final projects = _controller.projects;
    final activities = _controller.activities;

    return RefreshIndicator(
      color: c.accent,
      onRefresh: _controller.refresh,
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
            if (stats != null) ...[
              UserInfoCard(
                title: 'Task Statistics',
                subtitle: 'Overview of assigned workloads & progress',
                icon: Icons.analytics_outlined,
                child: TaskStatsSection(stats: stats),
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
