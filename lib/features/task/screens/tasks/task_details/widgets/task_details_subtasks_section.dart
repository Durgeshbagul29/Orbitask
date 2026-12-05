import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/task/controllers/task_details_controller.dart';
import 'package:projectchat/features/task/models/task_details_model.dart';

class TaskDetailsSubtasksSection extends StatelessWidget {
  final TaskDetailsItem task;
  final TaskDetailsController controller;
  final VoidCallback onAddSubtask;
  final ValueChanged<TaskSubtaskItem> onEditSubtask;
  final ValueChanged<TaskSubtaskItem> onDeleteSubtask;

  const TaskDetailsSubtasksSection({
    super.key,
    required this.task,
    required this.controller,
    required this.onAddSubtask,
    required this.onEditSubtask,
    required this.onDeleteSubtask,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.checklist_rounded, size: 20, color: c.accent),
              const SizedBox(width: 8),
              Text(
                'Subtasks (${task.subtasks.length})',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onAddSubtask,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Add Subtask',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: c.accent,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          if (task.subtasks.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: task.subtasksProgress,
                      minHeight: 5,
                      backgroundColor: c.border.withAlpha(80),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        task.completedSubtasksCount == task.subtasks.length
                            ? const Color(0xFF10B981)
                            : c.accent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${task.completedSubtasksCount}/${task.subtasks.length}',
                  style: TextStyle(
                    color: c.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          if (task.subtasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.checklist_rounded,
                        size: 36, color: c.textMuted.withAlpha(120)),
                    const SizedBox(height: 6),
                    Text(
                      'No subtasks created for this task.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: c.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: onAddSubtask,
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('Add your first subtask'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.accent,
                        side: BorderSide(color: c.accent.withAlpha(120)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: task.subtasks.length,
              separatorBuilder: (_, __) => Divider(height: 12, color: c.border),
              itemBuilder: (context, i) {
                final subtask = task.subtasks[i];
                final isItemLoading = controller.isSubtaskLoading(subtask.id);

                return InkWell(
                  onTap: isItemLoading
                      ? null
                      : () => controller.toggleSubtask(subtask.id),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (isItemLoading)
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Center(
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: c.accent,
                                ),
                              ),
                            ),
                          )
                        else
                          Transform.scale(
                            scale: 1.1,
                            child: Checkbox(
                              value: subtask.isCompleted,
                              activeColor: c.accent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              onChanged: (_) {
                                controller.toggleSubtask(subtask.id);
                              },
                            ),
                          ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            subtask.title,
                            style: TextStyle(
                              fontSize: 14,
                              color: subtask.isCompleted
                                  ? c.textMuted
                                  : c.textPrimary,
                              decoration: subtask.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              fontWeight: subtask.isCompleted
                                  ? FontWeight.w400
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.edit_outlined,
                              size: 18, color: c.textMuted),
                          tooltip: 'Edit Subtask',
                          splashRadius: 18,
                          padding: EdgeInsets.zero,
                          constraints:
                              const BoxConstraints(minWidth: 32, minHeight: 32),
                          onPressed: isItemLoading
                              ? null
                              : () => onEditSubtask(subtask),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18, color: Color(0xFFEF4444)),
                          tooltip: 'Delete Subtask',
                          splashRadius: 18,
                          padding: EdgeInsets.zero,
                          constraints:
                              const BoxConstraints(minWidth: 32, minHeight: 32),
                          onPressed: isItemLoading
                              ? null
                              : () => onDeleteSubtask(subtask),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
