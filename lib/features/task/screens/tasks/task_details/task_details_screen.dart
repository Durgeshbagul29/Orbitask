import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/pills.dart';
import 'package:projectchat/features/task/controllers/task_details_controller.dart';
import 'package:projectchat/features/task/models/task_details_model.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_comments_section.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_details_activity_timeline.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_details_description_card.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_details_dialogs.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_details_hero_card.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_details_linked_items_section.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_details_metrics_card.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_details_people_section.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_details_project_card.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_details_quick_actions_bar.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_details_states.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_details_subtasks_section.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/widgets/task_details_tab_bar.dart';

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

  void _showEditTaskDialog(TaskDetailsItem task) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => EditTaskDialog(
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
      builder: (ctx) => LogTimeDialog(
        task: task,
        onLogTime: (hours) => _controller.logTime(hours),
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    showDeleteTaskConfirmationDialog(
      context: context,
      controller: _controller,
      onDeleted: () {
        if (mounted) {
          Navigator.pop(context, true);
        }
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
                  onTap: () => showTaskStatusBottomSheet(
                    context: context,
                    controller: _controller,
                    task: _controller.task!,
                  ),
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
      return const TaskDetailsShimmerLoading();
    }

    if (_controller.errorMessage != null) {
      return TaskDetailsErrorState(
        taskId: _controller.taskId,
        isNotFound: _controller.isNotFound,
        errorMessage: _controller.errorMessage,
        onRetry: () => _controller.fetchTaskDetails(),
      );
    }

    final data = _controller.data;
    if (data == null) {
      return TaskDetailsEmptyState(
        taskId: _controller.taskId,
        onRefresh: () => _controller.fetchTaskDetails(),
      );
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
            TaskDetailsHeroCard(task: task),
            const SizedBox(height: 14),
            TaskDetailsQuickActionsBar(
              onEdit: () => _showEditTaskDialog(task),
              onLogTime: () => _showLogTimeDialog(task),
              onChangeStatus: () => showTaskStatusBottomSheet(
                context: context,
                controller: _controller,
                task: task,
              ),
              onDelete: _showDeleteConfirmationDialog,
            ),
            const SizedBox(height: 14),
            TaskDetailsDescriptionCard(task: task),
            const SizedBox(height: 14),
            TaskDetailsMetricsCard(
              task: task,
              onLogTime: () => _showLogTimeDialog(task),
            ),
            const SizedBox(height: 14),
            TaskDetailsSubtasksSection(
              task: task,
              controller: _controller,
              onAddSubtask: () => showAddSubtaskDialog(
                context: context,
                controller: _controller,
              ),
              onEditSubtask: (subtask) => showEditSubtaskDialog(
                context: context,
                controller: _controller,
                subtask: subtask,
              ),
              onDeleteSubtask: (subtask) => showDeleteSubtaskDialog(
                context: context,
                controller: _controller,
                subtask: subtask,
              ),
            ),
            const SizedBox(height: 14),
            TaskDetailsPeopleSection(task: task),
            const SizedBox(height: 14),
            if (task.project != null) ...[
              TaskDetailsProjectCard(project: task.project!),
              const SizedBox(height: 14),
            ],
            if (data.linkedIssues.isNotEmpty || task.sourceMessage != null) ...[
              TaskDetailsLinkedItemsSection(data: data),
              const SizedBox(height: 14),
            ],
            TaskDetailsTabBar(
              selectedTab: _selectedTab,
              commentsCount: _controller.comments.length,
              activityLogsCount: _controller.activityLogs.length,
              onTabChanged: (tab) => setState(() => _selectedTab = tab),
            ),
            const SizedBox(height: 12),
            if (_selectedTab == 0)
              TaskCommentsSection(controller: _controller)
            else
              TaskDetailsActivityTimeline(logs: _controller.activityLogs),
          ],
        ),
      ),
    );
  }
}
