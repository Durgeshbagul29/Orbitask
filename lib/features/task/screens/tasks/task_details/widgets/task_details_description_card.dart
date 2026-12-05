import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/task/models/task_details_model.dart';

class TaskDetailsDescriptionCard extends StatelessWidget {
  final TaskDetailsItem task;

  const TaskDetailsDescriptionCard({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasDesc =
        task.description != null && task.description!.trim().isNotEmpty;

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
              Icon(Icons.notes_rounded, size: 18, color: c.accent),
              const SizedBox(width: 8),
              Text(
                'Description',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            hasDesc
                ? task.description!.trim()
                : 'No description provided for this task.',
            style: TextStyle(
              fontSize: 14,
              color: hasDesc ? c.textPrimary : c.textMuted,
              fontStyle: hasDesc ? FontStyle.normal : FontStyle.italic,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
