import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/pills.dart';
import 'package:projectchat/features/task/models/task_details_model.dart';

class TaskDetailsHeroCard extends StatelessWidget {
  final TaskDetailsItem task;

  const TaskDetailsHeroCard({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isOverdue = task.isOverdue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOverdue ? const Color(0xFFEF4444).withAlpha(120) : c.border,
          width: isOverdue ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project pill, Priority, and Overdue alert
          Row(
            children: [
              if (task.project != null) ...[
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: task.project!.color.withAlpha(25),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: task.project!.color.withAlpha(80),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: task.project!.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            task.project!.name,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: task.project!.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              const Spacer(),
              if (isOverdue) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFEF4444).withAlpha(90),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 13,
                        color: Color(0xFFEF4444),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'OVERDUE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFEF4444),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
              ],
              PriorityPill(task.priorityDisplay),
            ],
          ),

          const SizedBox(height: 12),

          // Task Title
          Text(
            task.title,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),

          const SizedBox(height: 14),
          Divider(height: 1, color: c.border),
          const SizedBox(height: 12),

          // Metadata row: Created date & Deadline
          Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 14, color: c.textMuted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Created: ${task.formattedCreatedAt}',
                  style: TextStyle(fontSize: 12.5, color: c.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Spacer(),
              Icon(
                isOverdue
                    ? Icons.alarm_rounded
                    : Icons.event_available_outlined,
                size: 15,
                color: isOverdue ? const Color(0xFFEF4444) : c.accent,
              ),
              const SizedBox(width: 4),
              Text(
                'Due: ${task.formattedDeadline}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isOverdue ? FontWeight.w700 : FontWeight.w600,
                  color: isOverdue ? const Color(0xFFEF4444) : c.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
