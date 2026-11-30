import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/user_details_model.dart';

/// Recent Activity Stream for user details screen
class ActivitySection extends StatelessWidget {
  final List<UserActivityItem> activities;

  const ActivitySection({
    super.key,
    required this.activities,
  });

  IconData _iconForType(String type) {
    switch (type.toLowerCase()) {
      case 'message':
        return Icons.chat_bubble_outline_rounded;
      case 'task':
        return Icons.check_circle_outline_rounded;
      case 'comment':
        return Icons.comment_outlined;
      case 'file':
        return Icons.attach_file_rounded;
      case 'issue':
        return Icons.bug_report_outlined;
      default:
        return Icons.bolt_rounded;
    }
  }

  Color _colorForType(String type, AppColors c) {
    switch (type.toLowerCase()) {
      case 'message':
        return const Color(0xFF3A7BD5);
      case 'task':
        return const Color(0xFF209D77);
      case 'comment':
        return const Color(0xFF8B5CF6);
      case 'file':
        return const Color(0xFFE08A2E);
      case 'issue':
        return c.danger;
      default:
        return c.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (activities.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: Text(
            'No recent activity recorded',
            style: TextStyle(fontSize: 12.5, color: c.textMuted),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: activities.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final a = activities[index];
        final icon = _iconForType(a.type);
        final color = _colorForType(a.type, c);

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.pageBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Badge
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 10),

              // Activity Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    if (a.preview != null && a.preview!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        a.preview!,
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (a.project != null && a.project!.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: c.border),
                            ),
                            child: Text(
                              a.project!,
                              style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: c.textMuted),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          a.timeAgo,
                          style: TextStyle(fontSize: 11, color: c.textFaint),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
