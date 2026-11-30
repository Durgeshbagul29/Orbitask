import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Reusable empty state card for meeting lists and history.
class MeetingEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const MeetingEmptyState({
    super.key,
    this.title = 'No meetings yet',
    this.subtitle = 'Start an instant LiveKit call or schedule one for later.',
    this.icon = Icons.videocam_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: c.textMuted, size: 44),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textMuted, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
