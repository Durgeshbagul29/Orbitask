import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/features/projects/models/project_details_model.dart';

/// Project Statistics & Metadata card displaying key project metrics and properties.
class ProjectInfoCard extends StatelessWidget {
  final ProjectDetailModel project;
  final ProjectMetricsModel metrics;

  const ProjectInfoCard({
    super.key,
    required this.project,
    this.metrics = const ProjectMetricsModel(),
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final totalTasks =
        metrics.totalTasks > 0 ? metrics.totalTasks : project.tasks.length;
    final completedTasks = metrics.completedTasks > 0
        ? metrics.completedTasks
        : project.tasks.where((t) => t.isCompleted).length;
    final totalIssues =
        metrics.totalIssues > 0 ? metrics.totalIssues : project.issues.length;
    final totalMembers = project.members.length;
    final totalFiles = project.files.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Statistics 4-Card Grid
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                context,
                title: 'Members',
                value: '$totalMembers',
                icon: Icons.group_outlined,
                color: c.info,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatItem(
                context,
                title: 'Tasks',
                value: totalTasks > 0
                    ? '$completedTasks/$totalTasks'
                    : '$completedTasks',
                icon: Icons.check_circle_outline_rounded,
                color: c.accent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatItem(
                context,
                title: 'Issues',
                value: '$totalIssues',
                icon: Icons.bug_report_outlined,
                color: const Color(0xFFE08A2E),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatItem(
                context,
                title: 'Files',
                value: '$totalFiles',
                icon: Icons.folder_open_rounded,
                color: const Color(0xFF8B5CF6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 2. Project Information Overview Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.border.withValues(alpha: 0.8)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: c.accent),
                  const SizedBox(width: 8),
                  Text(
                    'Project Information',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(height: 1, color: c.border.withValues(alpha: 0.7)),
              const SizedBox(height: 12),

              // Owner / Creator
              _buildInfoRow(
                context,
                icon: Icons.person_outline_rounded,
                label: 'Project Owner',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (project.creator != null) ...[
                      CircleAvatar(
                        radius: 11,
                        backgroundColor: project.creator!.color,
                        child: Text(
                          project.creator!.initials,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      project.creator?.name ?? 'Admin',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Created Date
              _buildInfoRow(
                context,
                icon: Icons.calendar_today_outlined,
                label: 'Created Date',
                child: Text(
                  project.formattedCreatedAt.isNotEmpty
                      ? project.formattedCreatedAt
                      : 'Unknown',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Target Deadline
              _buildInfoRow(
                context,
                icon: Icons.alarm_rounded,
                label: 'Deadline',
                child: Text(
                  project.formattedDeadline,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Status
              _buildInfoRow(
                context,
                icon: Icons.flag_outlined,
                label: 'Current Status',
                child: Text(
                  project.status.replaceAll('_', ' ').toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.accentStrong,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: c.textPrimary,
              letterSpacing: -0.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: c.textMuted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Widget child,
  }) {
    final c = context.colors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 15, color: c.textMuted),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: c.textMuted,
              ),
            ),
          ],
        ),
        child,
      ],
    );
  }
}
