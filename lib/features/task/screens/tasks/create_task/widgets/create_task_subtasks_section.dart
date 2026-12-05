import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/task/screens/tasks/create_task/widgets/create_task_section_header.dart';

class CreateTaskSubtasksSection extends StatelessWidget {
  final TextEditingController inputController;
  final List<String> subtasks;
  final VoidCallback onAddSubtask;
  final ValueChanged<int> onRemoveSubtask;

  const CreateTaskSubtasksSection({
    super.key,
    required this.inputController,
    required this.subtasks,
    required this.onAddSubtask,
    required this.onRemoveSubtask,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: CreateTaskSectionHeader(
                title: 'Subtasks',
                icon: Icons.checklist_rounded,
              ),
            ),
            if (subtasks.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: c.accentStrong.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${subtasks.length}',
                  style: TextStyle(
                    color: c.accentStrong,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: inputController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => onAddSubtask(),
                style: TextStyle(color: c.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Add a subtask...',
                  prefixIcon: const Icon(Icons.add_task_rounded, size: 20),
                  filled: true,
                  fillColor: c.surface,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: c.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: c.border),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: onAddSubtask,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Add',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        if (subtasks.isNotEmpty) ...[
          const SizedBox(height: 12),
          ...subtasks.asMap().entries.map((entry) {
            final idx = entry.key;
            final subtaskText = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.border.withAlpha(150)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: c.accentStrong,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      subtaskText,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded,
                        size: 18, color: c.textMuted),
                    splashRadius: 18,
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                    onPressed: () => onRemoveSubtask(idx),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}
