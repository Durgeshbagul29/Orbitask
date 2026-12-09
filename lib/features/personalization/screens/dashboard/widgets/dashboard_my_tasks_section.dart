import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/pills.dart';
import 'package:projectchat/data/widgets/section_card.dart';
import 'package:projectchat/features/personalization/models/dashboard_model.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_utils.dart';
import 'package:projectchat/features/task/screens/tasks/tasks/tasks_screen.dart';

/// Displays up to four assigned tasks with status pills and navigation to all tasks.
class DashboardMyTasksSection extends StatelessWidget {
  final List<DashboardTask> tasks;

  const DashboardMyTasksSection({
    super.key,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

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
          final pColor = parseDashboardHexColor(t.projectColor, c.accent);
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
                              formatDashboardDate(t.deadline),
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
}
