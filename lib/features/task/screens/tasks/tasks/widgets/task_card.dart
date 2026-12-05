import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/avatar.dart';
import 'package:projectchat/data/widgets/pills.dart';
import 'package:projectchat/data/widgets/shimmer_loading.dart';
import 'package:projectchat/features/task/models/task_model.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final bool inSelectionMode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final ValueChanged<bool?> onSelectionChanged;
  final VoidCallback onStatusTap;

  const TaskCard({
    super.key,
    required this.task,
    required this.inSelectionMode,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
    required this.onSelectionChanged,
    required this.onStatusTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isOverdue = task.isOverdue;

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? c.accent.withAlpha(22) : c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? c.accent
                : (isOverdue
                    ? const Color(0xFFEF4444).withAlpha(120)
                    : c.border),
            width: isSelected || isOverdue ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isOverdue ? 12 : 6),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (inSelectionMode) ...[
              Padding(
                padding: const EdgeInsets.only(right: 10, top: 2),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: isSelected,
                    activeColor: c.accent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4)),
                    onChanged: onSelectionChanged,
                  ),
                ),
              ),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: task.projectColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          task.projectName,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isOverdue) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444).withAlpha(25),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: const Color(0xFFEF4444).withAlpha(90),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                size: 11,
                                color: Color(0xFFEF4444),
                              ),
                              SizedBox(width: 3),
                              Text(
                                'OVERDUE',
                                style: TextStyle(
                                  fontSize: 10,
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
                  const SizedBox(height: 8),
                  Text(
                    task.title,
                    style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      height: 1.25,
                    ),
                  ),
                  if (task.description != null &&
                      task.description!.trim().isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      task.description!.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: c.textMuted,
                        height: 1.3,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  if (task.progress > 0 || task.isCompleted) ...[
                    ProgressBarLine(task.progress),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      if (task.assignees.length > 1)
                        SizedBox(
                          width: 44,
                          height: 24,
                          child: Stack(
                            children: [
                              UserAvatar(
                                name: task.assignees[0].name,
                                initials: task.assignees[0].initials,
                                avatarUrl: task.assignees[0].avatarUrl,
                                avatarColor: task.assignees[0].avatarColor,
                                size: 24,
                              ),
                              Positioned(
                                left: 14,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: c.accentSoft,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: c.surface,
                                      width: 1.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '+${task.assignees.length - 1}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: c.accentStrong,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (task.assignee != null)
                        UserAvatar(
                          name: task.assignee!.name,
                          initials: task.assignee!.initials,
                          avatarUrl: task.assignee!.avatarUrl,
                          avatarColor: task.assignee!.avatarColor,
                          size: 24,
                        )
                      else
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: c.border,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.person_outline_rounded,
                            size: 14,
                            color: c.textMuted,
                          ),
                        ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          task.assignees.length > 1
                              ? '${task.assignees[0].name} +${task.assignees.length - 1}'
                              : (task.assignee?.name ?? 'Unassigned'),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        isOverdue
                            ? Icons.alarm_rounded
                            : Icons.calendar_today_outlined,
                        size: 13,
                        color:
                            isOverdue ? const Color(0xFFEF4444) : c.textFaint,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        task.formattedDeadline,
                        style: TextStyle(
                          fontSize: 11.5,
                          color:
                              isOverdue ? const Color(0xFFEF4444) : c.textFaint,
                          fontWeight:
                              isOverdue ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 10),
                      InkWell(
                        onTap: onStatusTap,
                        borderRadius: BorderRadius.circular(12),
                        child: StatusPill(task.statusDisplay),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer skeleton item for loading task cards
class TaskCardSkeleton extends StatelessWidget {
  const TaskCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ShimmerCircle(size: 8),
              SizedBox(width: 8),
              ShimmerBox(width: 90, height: 14),
              Spacer(),
              ShimmerBox(width: 60, height: 20, borderRadius: 10),
            ],
          ),
          SizedBox(height: 12),
          ShimmerBox(width: double.infinity, height: 16),
          SizedBox(height: 6),
          ShimmerBox(width: 220, height: 13),
          SizedBox(height: 14),
          Row(
            children: [
              ShimmerCircle(size: 24),
              SizedBox(width: 8),
              ShimmerBox(width: 100, height: 12),
              Spacer(),
              ShimmerBox(width: 70, height: 12),
              SizedBox(width: 8),
              ShimmerBox(width: 65, height: 20, borderRadius: 10),
            ],
          ),
        ],
      ),
    );
  }
}
