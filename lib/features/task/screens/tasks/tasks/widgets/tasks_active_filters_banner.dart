import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/project/controllers/project_controller.dart';
import 'package:projectchat/features/task/controllers/task_controller.dart';

class TasksActiveFiltersBanner extends StatelessWidget {
  final TaskController controller;

  const TasksActiveFiltersBanner({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    String? projectName;
    if (controller.selectedProjectId != null) {
      final matches = ProjectController.instance.projects.where(
          (p) => p.id.toString() == controller.selectedProjectId.toString());
      projectName = matches.isNotEmpty
          ? matches.first.name
          : 'Project #${controller.selectedProjectId}';
    }

    final activeStatus =
        controller.selectedStatus != 'All' ? controller.selectedStatus : null;
    final activePriority = controller.selectedPriority != 'All'
        ? controller.selectedPriority
        : null;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 2, 16, 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Icon(Icons.filter_list_rounded, size: 14, color: c.accent),
          const SizedBox(width: 6),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (projectName != null)
                    _ActiveFilterBadge(
                      label: 'Project: $projectName',
                      onClear: () => controller.setProjectFilter(null),
                    ),
                  if (activeStatus != null)
                    _ActiveFilterBadge(
                      label: 'Status: $activeStatus',
                      onClear: () => controller.setStatusFilter('All'),
                    ),
                  if (activePriority != null)
                    _ActiveFilterBadge(
                      label: 'Priority: $activePriority',
                      onClear: () => controller.setPriorityFilter('All'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: () => controller.clearFilters(),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: c.accent,
            ),
            child: const Text(
              'Clear Filters',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveFilterBadge extends StatelessWidget {
  final String label;
  final VoidCallback onClear;

  const _ActiveFilterBadge({
    required this.label,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.fromLTRB(8, 3, 4, 3),
      decoration: BoxDecoration(
        color: c.accentSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.accent.withAlpha(80)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: c.accentStrong,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onClear,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(1.0),
              child: Icon(Icons.close_rounded, size: 13, color: c.accentStrong),
            ),
          ),
        ],
      ),
    );
  }
}
