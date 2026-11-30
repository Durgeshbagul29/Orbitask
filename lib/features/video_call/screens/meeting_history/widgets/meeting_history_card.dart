import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import '../../../models/meeting_model.dart';
import 'meeting_date_label.dart';
import 'meeting_participant_summary.dart';
import 'meeting_status_badge.dart';

/// Card representing an active, upcoming, or historical project meeting.
class MeetingHistoryCard extends StatelessWidget {
  final MeetingModel meeting;
  final VoidCallback? onJoin;

  const MeetingHistoryCard({
    super.key,
    required this.meeting,
    this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final canJoin = meeting.status.isJoinable && onJoin != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: meeting.isLive
              ? c.accent.withValues(alpha: 0.45)
              : c.border.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  meeting.title,
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              MeetingStatusBadge(status: meeting.status),
            ],
          ),
          if (meeting.description != null &&
              meeting.description!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              meeting.description!,
              style: TextStyle(fontSize: 12.5, color: c.textMuted),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 10),
          MeetingDateLabel(
            dateTime: meeting.displayDate,
            durationMinutes: meeting.durationMinutes,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: MeetingParticipantSummary(
                  hostName: meeting.hostName,
                  participantCount: meeting.participantCount,
                ),
              ),
              if (canJoin)
                ElevatedButton(
                  onPressed: onJoin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    minimumSize: const Size(0, 34),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    meeting.isLive ? 'Join' : 'Join Early',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
