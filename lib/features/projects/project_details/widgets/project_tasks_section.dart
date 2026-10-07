import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/features/projects/models/project_details_model.dart';

/// Tasks Section displaying project tasks, priority indicators, completion status, and filter tabs.
class ProjectTasksSection extends StatefulWidget {
  final List<ProjectTaskDetailModel> tasks;
  final ValueChanged<ProjectTaskDetailModel>? onTaskTap;

  const ProjectTasksSection({
    super.key,
    required this.tasks,
    this.onTaskTap,
  });

  @override
  State<ProjectTasksSection> createState() => _ProjectTasksSectionState();
}

class _ProjectTasksSectionState extends State<ProjectTasksSection> {
  String _selectedFilter = 'all'; // 'all', 'in_progress', 'completed'

  List<ProjectTaskDetailModel> get _filteredTasks {
    if (_selectedFilter == 'completed') {
      return widget.tasks.where((t) => t.isCompleted).toList();
    }
    if (_selectedFilter == 'in_progress') {
      return widget.tasks.where((t) => !t.isCompleted).toList();
    }
    return widget.tasks;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final total = widget.tasks.length;
    final completed = widget.tasks.where((t) => t.isCompleted).length;
    final inProgress = total - completed;
    final filtered = _filteredTasks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'Project Tasks',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: c.accentSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$completed/$total',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.accentStrong,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Filter Pills Row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('All ($total)', 'all'),
              const SizedBox(width: 8),
              _buildFilterChip('Active ($inProgress)', 'in_progress'),
              const SizedBox(width: 8),
              _buildFilterChip('Completed ($completed)', 'completed'),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Tasks List
        if (filtered.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border.withValues(alpha: 0.8)),
            ),
            alignment: Alignment.center,
            child: Column(
              children: [
                Icon(Icons.assignment_outlined, size: 36, color: c.textMuted),
                const SizedBox(height: 8),
                Text(
                  'No tasks in this category',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: c.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final task = filtered[index];
              return _buildTaskCard(context, task);
            },
          ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final c = context.colors;
    final isSelected = _selectedFilter == value;

    return InkWell(
      onTap: () => setState(() => _selectedFilter = value),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? c.accent : c.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? c.accent : c.border.withValues(alpha: 0.8),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : c.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, ProjectTaskDetailModel task) {
    final c = context.colors;
    final isDone = task.isCompleted;

    return InkWell(
      onTap: () => widget.onTaskTap?.call(task),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border.withValues(alpha: 0.8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Checkmark + Title + Priority Pill
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Completed Checkmark
                Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.only(top: 2, right: 10),
                  decoration: BoxDecoration(
                    color: isDone ? c.accent : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDone ? c.accent : c.border,
                      width: 1.6,
                    ),
                  ),
                  child: isDone
                      ? const Icon(Icons.check, size: 13, color: Colors.white)
                      : null,
                ),

                // Title
                Expanded(
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDone ? c.textMuted : c.textPrimary,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),

                // Priority Badge
                _buildPriorityBadge(c, task.priorityDisplay),
              ],
            ),
            const SizedBox(height: 10),

            // Bottom Row: Assignee + Status + Due Date
            Row(
              children: [
                // Assignee
                if (task.assignee != null) ...[
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: task.assignee!.color,
                    child: Text(
                      task.assignee!.initials,
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    task.assignee!.name,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: c.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],

                // Status chip
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: c.pageBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    task.statusDisplay,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: isDone ? c.accentStrong : c.textMuted,
                    ),
                  ),
                ),
                const Spacer(),

                // Deadline
                if (task.deadline != null && task.deadline!.isNotEmpty) ...[
                  Icon(Icons.schedule_rounded, size: 12, color: c.textMuted),
                  const SizedBox(width: 4),
                  Text(
                    task.dueDateFormatted,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: c.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(AppColors c, String priority) {
    Color bg;
    Color fg;

    switch (priority.toLowerCase()) {
      case 'urgent':
      case 'critical':
      case 'high':
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFFDC2626);
        break;
      case 'medium':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFD97706);
        break;
      case 'low':
      default:
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0284C7);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        priority.toUpperCase(),
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: fg,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
