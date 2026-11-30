import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/user_details_model.dart';

/// Task Statistics section with KPI cards and completion rate progress
class TaskStatsSection extends StatelessWidget {
  final UserTaskStats stats;

  const TaskStatsSection({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rate = (stats.completionRate / 100.0).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // KPI Grid
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                c,
                label: 'Total Tasks',
                value: '${stats.total}',
                color: c.accent,
                icon: Icons.assignment_outlined,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatCard(
                c,
                label: 'Completed',
                value: '${stats.completed}',
                color: const Color(0xFF209D77),
                icon: Icons.check_circle_outline_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                c,
                label: 'In Progress',
                value: '${stats.inProgress}',
                color: const Color(0xFF3A7BD5),
                icon: Icons.hourglass_top_rounded,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatCard(
                c,
                label: 'To Do',
                value: '${stats.todo}',
                color: const Color(0xFFE08A2E),
                icon: Icons.pending_actions_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Completion Rate Progress Card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: c.pageBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Completion Rate',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  Text(
                    '${stats.completionRate.toInt()}%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: stats.completionRate > 50 ? c.accent : c.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: rate.toDouble(),
                  minHeight: 7,
                  backgroundColor: c.border,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    stats.completionRate >= 100
                        ? const Color(0xFF209D77)
                        : (stats.completionRate > 0 ? c.accent : c.textMuted),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Logged & Estimated Hours
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.pageBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.timer_outlined, size: 16, color: c.textMuted),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Logged Hours',
                            style:
                                TextStyle(fontSize: 10.5, color: c.textMuted)),
                        Text('${stats.loggedHours}h',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: c.textPrimary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.pageBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.schedule_rounded, size: 16, color: c.textMuted),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Estimated Hours',
                            style:
                                TextStyle(fontSize: 10.5, color: c.textMuted)),
                        Text('${stats.estimatedHours}h',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: c.textPrimary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    AppColors c, {
    required String label,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.pageBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: c.textPrimary,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: c.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
