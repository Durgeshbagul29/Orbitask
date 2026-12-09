import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/section_card.dart';
import 'package:projectchat/features/personalization/models/dashboard_model.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_user_avatar.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_utils.dart';

/// Recent workspace activity feed displaying user actions and timestamps.
class DashboardActivityLogsSection extends StatelessWidget {
  final List<DashboardActivityLog> logs;

  const DashboardActivityLogsSection({
    super.key,
    required this.logs,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SectionCard(
      title: 'Recent Activity Feed',
      child: Column(
        children: logs.take(6).map((log) {
          final uName = log.user?.name ?? 'Team Member';
          final uInitials = log.user?.initials ?? 'TM';
          final uColor = parseDashboardHexColor(
              log.user?.avatarColor ?? '#6D5BD0', c.accent);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DashboardUserAvatar(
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
                            formatDashboardRelativeTime(log.createdAt),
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
}
