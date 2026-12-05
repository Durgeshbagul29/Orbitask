import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import 'package:projectchat/features/project/controllers/project_controller.dart';



/// Modal bottom sheet allowing users to filter tasks by Project, Status, and Priority.
class TaskFilterSheet extends StatefulWidget {
  final dynamic initialProjectId;
  final String initialStatus;
  final String initialPriority;
  final void Function({
    dynamic projectId,
    required String status,
    required String priority,
  }) onApply;
  final VoidCallback onClear;

  const TaskFilterSheet({
    super.key,
    this.initialProjectId,
    required this.initialStatus,
    required this.initialPriority,
    required this.onApply,
    required this.onClear,
  });

  static const List<String> statusOptions = [
    'All',
    'To Do',
    'In Progress',
    'Review',
    'Testing',
    'Completed',
    'Blocked',
  ];

  static const List<String> priorityOptions = [
    'All',
    'Low',
    'Medium',
    'High',
    'Urgent',
  ];

  @override
  State<TaskFilterSheet> createState() => _TaskFilterSheetState();
}

class _TaskFilterSheetState extends State<TaskFilterSheet> {
  dynamic _selectedProjectId;
  late String _selectedStatus;
  late String _selectedPriority;

  static String _normalizeStatus(String s) {
    switch (s.toLowerCase().replaceAll(' ', '_')) {
      case 'todo':
      case 'to_do':
        return 'To Do';
      case 'in_progress':
        return 'In Progress';
      case 'review':
        return 'Review';
      case 'testing':
        return 'Testing';
      case 'completed':
        return 'Completed';
      case 'blocked':
        return 'Blocked';
      default:
        return 'All';
    }
  }

  static String _normalizePriority(String p) {
    switch (p.toLowerCase()) {
      case 'low':
        return 'Low';
      case 'medium':
        return 'Medium';
      case 'high':
        return 'High';
      case 'urgent':
        return 'Urgent';
      default:
        return 'All';
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedProjectId = widget.initialProjectId;
    _selectedStatus = _normalizeStatus(widget.initialStatus);
    _selectedPriority = _normalizePriority(widget.initialPriority);

    // Fetch projects if not loaded
    if (ProjectController.instance.projects.isEmpty) {
      ProjectController.instance.fetchProjects();
    }
  }

  bool get _hasActiveFilters =>
      _selectedProjectId != null ||
      _selectedStatus != 'All' ||
      _selectedPriority != 'All';

  int get _activeCount {
    int count = 0;
    if (_selectedProjectId != null) count++;
    if (_selectedStatus != 'All') count++;
    if (_selectedPriority != 'All') count++;
    return count;
  }

  void _resetLocalFilters() {
    setState(() {
      _selectedProjectId = null;
      _selectedStatus = 'All';
      _selectedPriority = 'All';
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final projects = ProjectController.instance.projects;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: c.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),

            // Header Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: c.accentSoft,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(Icons.tune_rounded, color: c.accent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Filter Tasks',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (_hasActiveFilters) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.accent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$_activeCount active',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (_hasActiveFilters)
                    TextButton(
                      onPressed: _resetLocalFilters,
                      style: TextButton.styleFrom(
                        foregroundColor: c.accent,
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text(
                        'Reset',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Scrollable Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Project Filter Section
                    _buildSectionTitle(
                      c,
                      'Project',
                      Icons.folder_outlined,
                      _selectedProjectId != null
                          ? projects
                              .where((p) =>
                                  p.id.toString() ==
                                  _selectedProjectId.toString())
                              .map((p) => p.name)
                              .firstOrNull
                          : 'All Projects',
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildOptionChip(
                          c: c,
                          label: 'All Projects',
                          isSelected: _selectedProjectId == null,
                          onTap: () {
                            setState(() => _selectedProjectId = null);
                          },
                        ),
                        ...projects.map((project) {
                          final isSelected = _selectedProjectId != null &&
                              _selectedProjectId.toString() ==
                                  project.id.toString();
                          return _buildOptionChip(
                            c: c,
                            label: project.name,
                            colorDot: project.color,
                            isSelected: isSelected,
                            onTap: () {
                              setState(() => _selectedProjectId = project.id);
                            },
                          );
                        }),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Status Filter Section
                    _buildSectionTitle(
                      c,
                      'Status',
                      Icons.task_alt_rounded,
                      _selectedStatus != 'All' ? _selectedStatus : null,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: TaskFilterSheet.statusOptions.map((status) {
                        final isSelected = _selectedStatus == status;
                        return _buildOptionChip(
                          c: c,
                          label: status,
                          isSelected: isSelected,
                          onTap: () {
                            setState(() => _selectedStatus = status);
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 22),

                    // Priority Filter Section
                    _buildSectionTitle(
                      c,
                      'Priority',
                      Icons.flag_outlined,
                      _selectedPriority != 'All' ? _selectedPriority : null,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: TaskFilterSheet.priorityOptions.map((priority) {
                        final isSelected = _selectedPriority == priority;
                        return _buildOptionChip(
                          c: c,
                          label: priority,
                          isSelected: isSelected,
                          onTap: () {
                            setState(() => _selectedPriority = priority);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            const Divider(height: 1),

            // Bottom Actions Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        widget.onClear();
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: c.border),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Clear Filters',
                        style: TextStyle(
                          color: c.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        widget.onApply(
                          projectId: _selectedProjectId,
                          status: _selectedStatus,
                          priority: _selectedPriority,
                        );
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Apply Filters',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(
    AppColors c,
    String title,
    IconData icon,
    String? activeValue,
  ) {
    return Row(
      children: [
        Icon(icon, size: 16, color: c.accent),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (activeValue != null) ...[
          const SizedBox(width: 8),
          Text(
            '($activeValue)',
            style: TextStyle(
              color: c.accent,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildOptionChip({
    required AppColors c,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Color? colorDot,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? c.accentSoft : c.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? c.accent : c.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (colorDot != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colorDot,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? c.accentStrong : c.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 12.5,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 5),
              Icon(Icons.check_rounded, size: 14, color: c.accentStrong),
            ],
          ],
        ),
      ),
    );
  }
}
