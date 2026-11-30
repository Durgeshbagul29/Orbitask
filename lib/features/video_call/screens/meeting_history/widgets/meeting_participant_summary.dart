import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Host & participant count summary row for a meeting card.
class MeetingParticipantSummary extends StatelessWidget {
  final String hostName;
  final int participantCount;

  const MeetingParticipantSummary({
    super.key,
    required this.hostName,
    required this.participantCount,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Icon(Icons.person_outline_rounded, size: 14, color: c.textMuted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            'Host: $hostName',
            style: TextStyle(fontSize: 12.5, color: c.textMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        Icon(Icons.people_outline_rounded, size: 14, color: c.textMuted),
        const SizedBox(width: 4),
        Text(
          '$participantCount',
          style: TextStyle(
            fontSize: 12.5,
            color: c.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
