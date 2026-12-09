import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/pills.dart';
import 'package:projectchat/data/widgets/section_card.dart';
import 'package:projectchat/features/personalization/models/dashboard_model.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_utils.dart';

/// Upcoming deadlines, meetings, and release milestones card.
class DashboardDeadlinesSection extends StatelessWidget {
  final List<DashboardDeadline> deadlines;

  const DashboardDeadlinesSection({
    super.key,
    required this.deadlines,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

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
                        '${d.projectName.isNotEmpty ? d.projectName : 'Workspace'} · ${formatDashboardDate(d.eventDate)} ${d.eventTime ?? ''}',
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
}
