import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import '../../../models/meeting_model.dart';

/// Status badge for a meeting card (Live, Scheduled, Ended, Cancelled).
class MeetingStatusBadge extends StatelessWidget {
  final MeetingStatus status;

  const MeetingStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = status.isLive
        ? c.accent
        : status == MeetingStatus.scheduled
            ? c.warning
            : status == MeetingStatus.cancelled
                ? c.danger
                : c.textMuted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status.isLive) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
