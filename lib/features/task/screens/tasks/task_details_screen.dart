import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/task/controllers/task_details_controller.dart';
import 'package:projectchat/features/task/screens/tasks/widgets/task_comments_section.dart';
import 'package:projectchat/features/personalization/screens/user_details/user_details_screen.dart';
import 'package:projectchat/features/task/models/task_details_model.dart';

import '../../../../data/widgets/avatar.dart';
import '../../../../data/widgets/pills.dart';
import '../../../../data/widgets/shimmer_loading.dart';

/// Professional, comprehensive Task Details Screen matching GET /tasks/{id}
class TaskDetailsScreen extends StatefulWidget {
  final dynamic taskId;

  const TaskDetailsScreen({
    super.key,
    required this.taskId,
  });

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late final TaskDetailsController _controller;
  int _selectedTab = 0; // 0 = Comments, 1 = Activity Logs

  @override
  void initState() {
    super.initState();
    _controller = TaskDetailsController(taskId: widget.taskId);
    _controller.addListener(_onControllerChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.fetchTaskDetails();
      }
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _showAddSubtaskDialog() {
    final c = context.colors;
    final titleController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: c.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: c.accent.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child:
                        Icon(Icons.add_task_rounded, color: c.accent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Add Subtask',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: titleController,
                      autofocus: true,
                      style: TextStyle(color: c.textPrimary, fontSize: 14.5),
                      decoration: const InputDecoration(
                        labelText: 'Subtask Title *',
                        hintText: 'e.g. Write feature tests for Google OAuth',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter a subtask title';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                  child: Text('Cancel', style: TextStyle(color: c.textMuted)),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setDialogState(() => isSubmitting = true);
                          final success = await _controller.addSubtask(
                            titleController.text.trim(),
                          );
                          if (!ctx.mounted) return;
                          if (success) {
                            Navigator.pop(ctx);
                            AppToast.success('Subtask added successfully');
                          } else {
                            setDialogState(() => isSubmitting = false);
                            AppToast.error('Failed to add subtask');
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Add Subtask',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditSubtaskDialog(TaskSubtaskItem subtask) {
    final c = context.colors;
    final titleController = TextEditingController(text: subtask.title);
    final formKey = GlobalKey<FormState>();
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: c.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: c.accent.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.edit_note_rounded,
                        color: c.accent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Edit Subtask',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: titleController,
                      autofocus: true,
                      style: TextStyle(color: c.textPrimary, fontSize: 14.5),
                      decoration: const InputDecoration(
                        labelText: 'Subtask Title *',
                        prefixIcon: Icon(Icons.edit_outlined),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter a subtask title';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                  child: Text('Cancel', style: TextStyle(color: c.textMuted)),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setDialogState(() => isSubmitting = true);
                          final success = await _controller.updateSubtaskTitle(
                            subtask.id,
                            titleController.text.trim(),
                          );
                          if (!ctx.mounted) return;
                          if (success) {
                            Navigator.pop(ctx);
                            AppToast.success('Subtask updated successfully');
                          } else {
                            setDialogState(() => isSubmitting = false);
                            AppToast.error('Failed to update subtask');
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Changes',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteSubtaskDialog(TaskSubtaskItem subtask) {
    final c = context.colors;
    bool isDeleting = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: c.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.delete_outline_rounded,
                        color: Color(0xFFEF4444), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Delete Subtask?',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              content: Text(
                'Are you sure you want to delete "${subtask.title}"? This action cannot be undone.',
                style: TextStyle(color: c.textMuted, fontSize: 14),
              ),
              actions: [
                TextButton(
                  onPressed: isDeleting ? null : () => Navigator.pop(ctx),
                  child: Text('Cancel', style: TextStyle(color: c.textMuted)),
                ),
                ElevatedButton(
                  onPressed: isDeleting
                      ? null
                      : () async {
                          setDialogState(() => isDeleting = true);
                          final success =
                              await _controller.deleteSubtask(subtask.id);
                          if (!ctx.mounted) return;
                          if (success) {
                            Navigator.pop(ctx);
                            AppToast.success('Subtask deleted successfully');
                          } else {
                            setDialogState(() => isDeleting = false);
                            AppToast.error('Failed to delete subtask');
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: isDeleting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Delete',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showStatusBottomSheet(TaskDetailsItem task) {
    final c = context.colors;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
        ),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: SafeArea(
          top: false,
          maintainBottomViewPadding: true,
          minimum: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Text(
                    'Change Task Status',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Divider(height: 1, color: c.border),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        'To Do',
                        'In Progress',
                        'Review',
                        'Testing',
                        'Completed',
                        'Blocked',
                      ].map((s) {
                        final isSelected =
                            s.toLowerCase() == task.statusDisplay.toLowerCase();
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 2),
                          leading: StatusPill(s),
                          title: Text(
                            s,
                            style: TextStyle(
                              color: isSelected ? c.accent : c.textPrimary,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(Icons.check_circle_rounded,
                                  color: c.accent)
                              : null,
                          onTap: () async {
                            Navigator.pop(ctx);
                            final success = await _controller.updateStatus(s);
                            if (success) {
                              AppToast.success('Task status updated to $s');
                            } else {
                              AppToast.error('Failed to update status');
                            }
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditTaskDialog(TaskDetailsItem task) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _EditTaskDialog(
        task: task,
        onSave: ({
          required String title,
          required String priority,
          double? estimatedHours,
        }) =>
            _controller.updateTask(
          title: title,
          priority: priority,
          estimatedHours: estimatedHours,
        ),
      ),
    );
  }

  void _showLogTimeDialog(TaskDetailsItem task) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _LogTimeDialog(
        task: task,
        onLogTime: (hours) => _controller.logTime(hours),
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    final c = context.colors;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        bool isDeleting = false;
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              backgroundColor: c.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFEF4444),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Delete Task',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              content: Text(
                'Are you sure you want to delete this task? This action cannot be undone.',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isDeleting ? null : () => Navigator.pop(ctx),
                  child: Text('Cancel', style: TextStyle(color: c.textMuted)),
                ),
                ElevatedButton(
                  onPressed: isDeleting
                      ? null
                      : () async {
                          setDialogState(() {
                            isDeleting = true;
                          });
                          final success = await _controller.deleteTask();
                          if (ctx.mounted) {
                            Navigator.pop(
                                ctx); // Close confirmation dialog after response
                          }
                          if (success) {
                            AppToast.success('Task deleted successfully');
                            if (mounted) {
                              Navigator.pop(
                                  context, true); // Navigate back to task list
                            }
                          } else {
                            AppToast.error('Failed to delete task');
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                  ),
                  child: isDeleting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Delete',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        title: Text(
          'Task #${widget.taskId}',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          if (_controller.task != null) ...[
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: InkWell(
                  onTap: () => _showStatusBottomSheet(_controller.task!),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StatusPill(_controller.task!.statusDisplay),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_drop_down_rounded,
                          size: 18,
                          color: c.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: c.textPrimary),
              color: c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: c.border),
              ),
              onSelected: (val) {
                if (_controller.task == null) return;
                switch (val) {
                  case 'edit':
                    _showEditTaskDialog(_controller.task!);
                    break;
                  case 'log_time':
                    _showLogTimeDialog(_controller.task!);
                    break;
                  case 'refresh':
                    _controller.fetchTaskDetails(isRefresh: true);
                    break;
                  case 'delete':
                    _showDeleteConfirmationDialog();
                    break;
                }
              },
              itemBuilder: (ctx) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18, color: c.accent),
                      const SizedBox(width: 10),
                      Text('Edit Task', style: TextStyle(color: c.textPrimary)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'log_time',
                  child: Row(
                    children: [
                      Icon(Icons.timer_outlined,
                          size: 18, color: Color(0xFF3B82F6)),
                      SizedBox(width: 10),
                      Text('Log Time'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'refresh',
                  child: Row(
                    children: [
                      Icon(Icons.refresh_rounded,
                          size: 18, color: c.textPrimary),
                      const SizedBox(width: 10),
                      Text('Refresh', style: TextStyle(color: c.textPrimary)),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 18, color: Color(0xFFEF4444)),
                      SizedBox(width: 10),
                      Text(
                        'Delete Task',
                        style: TextStyle(
                          color: Color(0xFFEF4444),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Refresh',
              onPressed: () => _controller.fetchTaskDetails(isRefresh: true),
            ),
          ],
          const SizedBox(width: 4),
        ],
      ),
      body: _buildBody(c),
      bottomNavigationBar: null,
    );
  }

  Widget _buildBody(AppColors c) {
    if (_controller.isLoading) {
      return _buildShimmerLoading();
    }

    if (_controller.errorMessage != null) {
      return _buildErrorState(c);
    }

    final data = _controller.data;
    if (data == null) {
      return _buildEmptyState(c);
    }

    final task = data.task;

    return RefreshIndicator(
      onRefresh: () => _controller.fetchTaskDetails(isRefresh: true),
      color: c.accent,
      backgroundColor: c.surface,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          100 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Hero Card: Title, Status, Priority, Overdue Alert, Project Pill
            _buildHeroCard(c, task),

            const SizedBox(height: 14),

            // Quick Actions Bar: Edit, Log Time, Status, Delete
            _buildQuickActionsBar(c, task),

            const SizedBox(height: 14),

            // 2. Description Card
            _buildDescriptionCard(c, task),

            const SizedBox(height: 14),

            // 3. Time, Hours & Progress Metrics Grid
            _buildTimeAndProgressMetrics(c, task),

            const SizedBox(height: 14),

            // 4. Subtasks Section
            _buildSubtasksSection(c, task),

            const SizedBox(height: 14),

            // 5. People Section (Assignee & Creator)
            _buildPeopleSection(c, task),

            const SizedBox(height: 14),

            // 6. Project Overview Card
            if (task.project != null) ...[
              _buildProjectCard(c, task.project!),
              const SizedBox(height: 14),
            ],

            // 7. Linked Issues & Source Message (when available)
            if (data.linkedIssues.isNotEmpty || task.sourceMessage != null) ...[
              _buildLinkedItemsSection(c, data),
              const SizedBox(height: 14),
            ],

            // 8. Segmented Tab Bar for Comments & Activity Logs
            _buildSectionTabBar(c, task, _controller.activityLogs.length),

            const SizedBox(height: 12),

            // 9. Tab Content: Comments or Activity Timeline
            if (_selectedTab == 0)
              TaskCommentsSection(controller: _controller)
            else
              _buildActivityTimeline(c, _controller.activityLogs),
          ],
        ),
      ),
    );
  }

  /// 1. Hero Card
  Widget _buildHeroCard(AppColors c, TaskDetailsItem task) {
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

  /// Quick Actions Bar: Edit, Log Time, Change Status, Delete
  Widget _buildQuickActionsBar(AppColors c, TaskDetailsItem task) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Edit
          _buildQuickActionButton(
            c: c,
            icon: Icons.edit_outlined,
            label: 'Edit',
            color: c.accent,
            onTap: () => _showEditTaskDialog(task),
          ),
          Container(width: 1, height: 26, color: c.border),

          // Log Time
          _buildQuickActionButton(
            c: c,
            icon: Icons.timer_outlined,
            label: 'Log Time',
            color: const Color(0xFF3B82F6),
            onTap: () => _showLogTimeDialog(task),
          ),
          Container(width: 1, height: 26, color: c.border),

          // Status
          _buildQuickActionButton(
            c: c,
            icon: Icons.published_with_changes_rounded,
            label: 'Status',
            color: const Color(0xFF10B981),
            onTap: () => _showStatusBottomSheet(task),
          ),
          Container(width: 1, height: 26, color: c.border),

          // Delete
          _buildQuickActionButton(
            c: c,
            icon: Icons.delete_outline_rounded,
            label: 'Delete',
            color: const Color(0xFFEF4444),
            onTap: _showDeleteConfirmationDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required AppColors c,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 2. Description Card
  Widget _buildDescriptionCard(AppColors c, TaskDetailsItem task) {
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

  /// 3. Time & Progress Metrics Grid
  Widget _buildTimeAndProgressMetrics(AppColors c, TaskDetailsItem task) {
    return Container(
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
              Icon(Icons.analytics_outlined, size: 18, color: c.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Hours & Subtask Progress',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              InkWell(
                onTap: () => _showLogTimeDialog(task),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: const Color(0xFF3B82F6).withAlpha(80)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded,
                          size: 14, color: Color(0xFF3B82F6)),
                      SizedBox(width: 4),
                      Text(
                        'Log Time',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF3B82F6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              // Logged Hours
              Expanded(
                child: _buildMetricTile(
                  c: c,
                  label: 'Logged Hours',
                  value: '${task.loggedHours}h',
                  icon: Icons.timer_outlined,
                  color: const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 12),
              // Estimated Hours
              Expanded(
                child: _buildMetricTile(
                  c: c,
                  label: 'Estimated',
                  value: task.estimatedHours != null
                      ? '${task.estimatedHours}h'
                      : 'None',
                  icon: Icons.hourglass_empty_rounded,
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
          if (task.subtasks.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtask Completion',
                  style: TextStyle(fontSize: 13, color: c.textMuted),
                ),
                Text(
                  '${task.completedSubtasksCount}/${task.subtasks.length} Done',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: task.subtasksProgress,
                minHeight: 7,
                backgroundColor: c.pageBg,
                valueColor: AlwaysStoppedAnimation<Color>(
                  task.completedSubtasksCount == task.subtasks.length
                      ? const Color(0xFF10B981)
                      : c.accent,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required AppColors c,
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.pageBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: c.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 4. Subtasks Section
  Widget _buildSubtasksSection(AppColors c, TaskDetailsItem task) {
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
                onPressed: _showAddSubtaskDialog,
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
                      onPressed: _showAddSubtaskDialog,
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
                final isItemLoading = _controller.isSubtaskLoading(subtask.id);

                return InkWell(
                  onTap: isItemLoading
                      ? null
                      : () => _controller.toggleSubtask(subtask.id),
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
                                _controller.toggleSubtask(subtask.id);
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
                              : () => _showEditSubtaskDialog(subtask),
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
                              : () => _showDeleteSubtaskDialog(subtask),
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

  /// 5. People Section (Assignee & Creator)
  Widget _buildPeopleSection(AppColors c, TaskDetailsItem task) {
    return Container(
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
              Icon(Icons.group_outlined, size: 18, color: c.accent),
              const SizedBox(width: 8),
              Text(
                'People & Ownership',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Assignee Card
          _buildPersonRow(
            c: c,
            roleLabel: 'Assignee',
            user: task.assignee,
            roleColor: const Color(0xFF10B981),
          ),

          const SizedBox(height: 12),
          Divider(height: 1, color: c.border),
          const SizedBox(height: 12),

          // Creator Card
          _buildPersonRow(
            c: c,
            roleLabel: 'Created By',
            user: task.creator,
            roleColor: const Color(0xFF6D5BD0),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonRow({
    required AppColors c,
    required String roleLabel,
    required TaskDetailsUser? user,
    required Color roleColor,
  }) {
    if (user == null) {
      return Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: c.border, shape: BoxShape.circle),
            child: Icon(Icons.person_outline, color: c.textMuted),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                roleLabel,
                style: TextStyle(fontSize: 11, color: c.textMuted),
              ),
              Text(
                'Unassigned',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UserDetailsScreen(
              userId: user.id,
              userName: user.name,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            UserAvatar(
              name: user.name,
              initials: user.initials,
              avatarUrl: user.avatarUrl,
              avatarColor: user.avatarColor,
              size: 42,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        roleLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: roleColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: c.pageBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: c.border),
                        ),
                        child: Text(
                          user.role.toUpperCase(),
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.name,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  if (user.title.isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(
                      user.title,
                      style: TextStyle(fontSize: 12, color: c.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.textMuted),
          ],
        ),
      ),
    );
  }

  /// 6. Project Card
  Widget _buildProjectCard(AppColors c, TaskDetailsProject project) {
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
              Icon(Icons.folder_special_outlined,
                  size: 18, color: project.color),
              const SizedBox(width: 8),
              Text(
                'Linked Project',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: project.color.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  project.statusDisplay,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: project.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            project.name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          if (project.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              project.description,
              style: TextStyle(fontSize: 13, color: c.textMuted, height: 1.4),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 14),

          // Project Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Overall Progress',
                style: TextStyle(fontSize: 12.5, color: c.textMuted),
              ),
              Text(
                '${project.progress}%',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: project.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: project.progress / 100,
              minHeight: 6,
              backgroundColor: c.pageBg,
              valueColor: AlwaysStoppedAnimation<Color>(project.color),
            ),
          ),

          // Project Members Pile
          if (project.members.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                SizedBox(
                  height: 28,
                  width: (project.members.length.clamp(1, 4) * 20.0) + 12,
                  child: Stack(
                    children: List.generate(
                      project.members.length.clamp(1, 4),
                      (index) {
                        final member = project.members[index];
                        return Positioned(
                          left: index * 18.0,
                          child: UserAvatar(
                            name: member.user.name,
                            initials: member.user.initials,
                            avatarUrl: member.user.avatarUrl,
                            avatarColor: member.user.avatarColor,
                            size: 26,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${project.members.length} project member${project.members.length > 1 ? "s" : ""}',
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// 7. Linked Items Section (Issues & Source Message)
  Widget _buildLinkedItemsSection(AppColors c, TaskDetailsData data) {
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
              Icon(Icons.link_rounded, size: 18, color: c.accent),
              const SizedBox(width: 8),
              Text(
                'Linked Resources',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Source Message Card if present
          if (data.task.sourceMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.pageBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.chat_bubble_outline_rounded,
                      color: c.accent, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Converted from Chat Message',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: c.accentStrong,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          data.task.sourceMessage!.content,
                          style: TextStyle(fontSize: 13, color: c.textPrimary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Linked issues
          if (data.linkedIssues.isNotEmpty) ...[
            ...data.linkedIssues.map((issue) {
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: c.pageBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.bug_report_outlined,
                        size: 16, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        issue.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    StatusPill(issue.status),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  /// 8. Section Tab Bar (Comments & Activity Logs)
  Widget _buildSectionTabBar(
    AppColors c,
    TaskDetailsItem task,
    int activityLogsCount,
  ) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              c: c,
              label: 'Comments (${_controller.comments.length})',
              icon: Icons.chat_bubble_outline_rounded,
              isSelected: _selectedTab == 0,
              onTap: () => setState(() => _selectedTab = 0),
            ),
          ),
          Expanded(
            child: _buildTabButton(
              c: c,
              label: 'Activity Logs ($activityLogsCount)',
              icon: Icons.history_rounded,
              isSelected: _selectedTab == 1,
              onTap: () => setState(() => _selectedTab = 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required AppColors c,
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? c.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? c.accentStrong : c.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? c.accentStrong : c.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 9. Activity Timeline
  Widget _buildActivityTimeline(
    AppColors c,
    List<TaskActivityLogItem> logs,
  ) {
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

  /// Shimmer loading placeholder
  Widget _buildShimmerLoading() {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
      child: AppShimmer(
        child: Column(
          children: [
            Container(
              height: 140,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  /// Error State
  Widget _buildErrorState(AppColors c) {
    final isNotFound = _controller.isNotFound ||
        (_controller.errorMessage != null &&
            (_controller.errorMessage!.toLowerCase().contains('not found') ||
                _controller.errorMessage!.toLowerCase().contains('404')));

    final iconData =
        isNotFound ? Icons.assignment_late_outlined : Icons.cloud_off_rounded;
    final iconColor = isNotFound ? c.accentStrong : const Color(0xFFEF4444);
    final iconBgColor =
        isNotFound ? c.accentSoft : const Color(0xFFEF4444).withAlpha(25);
    final titleText =
        isNotFound ? 'Task Details Not Found' : 'Failed to Load Task Details';
    final descText = isNotFound
        ? 'The task (#${_controller.taskId}) does not exist, may have been deleted, or is no longer available.'
        : (_controller.errorMessage ??
            'An unexpected error occurred while fetching task details.');

    return SafeArea(
      top: false,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  iconData,
                  size: 40,
                  color: iconColor,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                titleText,
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Outfit',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  descText,
                  style: TextStyle(
                    color: c.textMuted,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Go Back'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.textPrimary,
                      side: BorderSide(color: c.border),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () => _controller.fetchTaskDetails(),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(isNotFound ? 'Retry' : 'Try Again'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Empty State
  Widget _buildEmptyState(AppColors c) {
    return SafeArea(
      top: false,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.assignment_outlined,
                  size: 40,
                  color: c.accentStrong,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Task Details Not Found',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Outfit',
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  'The requested task (#${_controller.taskId}) could not be retrieved from the server.',
                  style: TextStyle(
                    color: c.textMuted,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Go Back'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.textPrimary,
                      side: BorderSide(color: c.border),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () => _controller.fetchTaskDetails(),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Refresh'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog allowing users to edit task title, priority, and estimated hours
class _EditTaskDialog extends StatefulWidget {
  final TaskDetailsItem task;
  final Future<bool> Function({
    required String title,
    required String priority,
    double? estimatedHours,
  }) onSave;

  const _EditTaskDialog({
    required this.task,
    required this.onSave,
  });

  @override
  State<_EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<_EditTaskDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _hoursController;
  late String _selectedPriority;
  bool _isSaving = false;

  final List<String> _priorityOptions = [
    'urgent',
    'high',
    'medium',
    'low',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _hoursController = TextEditingController(
      text: widget.task.estimatedHours != null
          ? (widget.task.estimatedHours! % 1 == 0
              ? widget.task.estimatedHours!.toInt().toString()
              : widget.task.estimatedHours!.toString())
          : '',
    );
    _selectedPriority = widget.task.priority.toLowerCase();
    if (!_priorityOptions.contains(_selectedPriority)) {
      _selectedPriority = 'medium';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      AppToast.error('Please enter a task title');
      return;
    }

    double? estimatedHours;
    final hoursText = _hoursController.text.trim();
    if (hoursText.isNotEmpty) {
      estimatedHours = double.tryParse(hoursText);
      if (estimatedHours == null || estimatedHours < 0) {
        AppToast.error('Please enter a valid number of hours');
        return;
      }
    }

    setState(() => _isSaving = true);
    final success = await widget.onSave(
      title: title,
      priority: _selectedPriority,
      estimatedHours: estimatedHours,
    );

    if (mounted) {
      setState(() => _isSaving = false);
      if (success) {
        Navigator.pop(context);
        AppToast.success('Task updated successfully');
      } else {
        AppToast.error('Failed to update task');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Dialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: c.accent.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.edit_rounded, color: c.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Edit Task',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: c.textMuted),
                  onPressed: _isSaving ? null : () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Title
            Text(
              'Task Title *',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              enabled: !_isSaving,
              style: TextStyle(color: c.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Enter task title',
                hintStyle: TextStyle(color: c.textMuted),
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
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: c.accent, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Priority
            Text(
              'Priority',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _priorityOptions.map((p) {
                final isSelected = _selectedPriority == p;
                final pillColor = switch (p) {
                  'urgent' => const Color(0xFFEF4444),
                  'high' => const Color(0xFFF97316),
                  'medium' => const Color(0xFF3B82F6),
                  _ => const Color(0xFF10B981),
                };

                return InkWell(
                  onTap: _isSaving
                      ? null
                      : () => setState(() => _selectedPriority = p),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? pillColor.withAlpha(35) : c.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? pillColor : c.border,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: pillColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          p[0].toUpperCase() + p.substring(1),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? pillColor : c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Estimated Hours
            Text(
              'Estimated Hours',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _hoursController,
              enabled: !_isSaving,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(color: c.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'e.g. 10 or 2.5',
                hintStyle: TextStyle(color: c.textMuted),
                suffixText: 'hours',
                suffixStyle: TextStyle(color: c.textMuted, fontSize: 13),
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
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: c.accent, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isSaving ? null : () => Navigator.pop(context),
                  child: Text('Cancel', style: TextStyle(color: c.textMuted)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isSaving ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 11,
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Save Changes',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog allowing users to log hours spent on a task
class _LogTimeDialog extends StatefulWidget {
  final TaskDetailsItem task;
  final Future<bool> Function(double hours) onLogTime;

  const _LogTimeDialog({
    required this.task,
    required this.onLogTime,
  });

  @override
  State<_LogTimeDialog> createState() => _LogTimeDialogState();
}

class _LogTimeDialogState extends State<_LogTimeDialog> {
  final TextEditingController _hoursController = TextEditingController();
  bool _isLogging = false;

  @override
  void dispose() {
    _hoursController.dispose();
    super.dispose();
  }

  void _addQuickHours(double add) {
    final current = double.tryParse(_hoursController.text.trim()) ?? 0;
    final total = current + add;
    _hoursController.text =
        total % 1 == 0 ? total.toInt().toString() : total.toString();
  }

  Future<void> _submit() async {
    final val = double.tryParse(_hoursController.text.trim());
    if (val == null || val <= 0) {
      AppToast.error('Please enter a valid positive number of hours');
      return;
    }

    setState(() => _isLogging = true);
    final success = await widget.onLogTime(val);

    if (mounted) {
      setState(() => _isLogging = false);
      if (success) {
        Navigator.pop(context);
        AppToast.success('Logged ${val}h successfully');
      } else {
        AppToast.error('Failed to log time');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Dialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.timer_outlined,
                    color: Color(0xFF3B82F6),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Log Time',
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Currently logged: ${widget.task.loggedHours}h',
                        style: TextStyle(color: c.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: c.textMuted),
                  onPressed: _isLogging ? null : () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 18),

            Text(
              'Hours to Log *',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _hoursController,
              enabled: !_isLogging,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'e.g. 2.5',
                hintStyle: TextStyle(color: c.textMuted),
                suffixText: 'hours',
                suffixStyle: TextStyle(color: c.textMuted, fontSize: 14),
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
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: c.accent, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Quick add chips
            Text(
              'Quick Add',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: c.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [0.5, 1.0, 2.0, 4.0, 8.0].map((hours) {
                return ActionChip(
                  label: Text('+${hours % 1 == 0 ? hours.toInt() : hours}h'),
                  backgroundColor: c.pageBg,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                  side: BorderSide(color: c.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  onPressed: _isLogging ? null : () => _addQuickHours(hours),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isLogging ? null : () => Navigator.pop(context),
                  child: Text('Cancel', style: TextStyle(color: c.textMuted)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLogging ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 11,
                    ),
                  ),
                  child: _isLogging
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Log Hours',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
