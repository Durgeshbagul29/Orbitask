import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/section_card.dart';
import 'package:projectchat/features/personalization/models/dashboard_model.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_utils.dart';

/// Active projects summary list with progress indicators and member counts.
class DashboardProjectsSection extends StatelessWidget {
  final List<DashboardProject> projects;
  final VoidCallback onOpenChat;

  const DashboardProjectsSection({
    super.key,
    required this.projects,
    required this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SectionCard(
      title: 'Active Projects',
      trailing: TextButton.icon(
        onPressed: onOpenChat,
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
          final projColor = parseDashboardHexColor(p.color, c.accent);
          return InkWell(
            onTap: onOpenChat,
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
}
