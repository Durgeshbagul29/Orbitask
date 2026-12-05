import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/task/models/task_details_model.dart';

class TaskDetailsActivityTimeline extends StatelessWidget {
  final List<TaskActivityLogItem> logs;

  const TaskDetailsActivityTimeline({
    super.key,
    required this.logs,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (logs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border),
        ),
        alignment: Alignment.center,
        child: Column(
          children: [
            Icon(Icons.history_toggle_off_rounded,
                size: 36, color: c.textMuted),
            const SizedBox(height: 8),
            Text(
              'No activity logged yet',
              style: TextStyle(
                color: c.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 14.5,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: logs.length,
        separatorBuilder: (_, __) => Divider(height: 20, color: c.border),
        itemBuilder: (context, i) {
          final log = logs[i];
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: log.actionColor.withAlpha(25),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(log.actionIcon, color: log.actionColor, size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      log.description,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (log.user != null) ...[
                          Text(
                            log.user!.name,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: c.accentStrong,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(' • ',
                              style:
                                  TextStyle(fontSize: 11, color: c.textMuted)),
                        ],
                        Text(
                          log.formattedTime,
                          style: TextStyle(fontSize: 11, color: c.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
