import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Formatted date, start time, and optional duration label for a meeting.
class MeetingDateLabel extends StatelessWidget {
  final DateTime? dateTime;
  final int? durationMinutes;

  const MeetingDateLabel({
    super.key,
    required this.dateTime,
    this.durationMinutes,
  });

  String _format(DateTime dt) {
    final local = dt.toLocal();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hour = local.hour == 0
        ? 12
        : (local.hour > 12 ? local.hour - 12 : local.hour);
    final amPm = local.hour >= 12 ? 'PM' : 'AM';
    final min = local.minute.toString().padLeft(2, '0');
    return '${months[local.month - 1]} ${local.day}, ${local.year} · $hour:$min $amPm';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = dateTime != null ? _format(dateTime!) : 'Instant meeting';
    final durationText =
        durationMinutes != null && durationMinutes! > 0
            ? ' · ${durationMinutes}m'
            : '';

    return Row(
      children: [
        Icon(Icons.schedule_rounded, size: 14, color: c.textMuted),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            '$text$durationText',
            style: TextStyle(
              fontSize: 12.5,
              color: c.textMuted,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
