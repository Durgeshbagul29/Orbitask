import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/data/widgets/pills.dart';
import 'package:projectchat/features/task/controllers/task_details_controller.dart';
import 'package:projectchat/features/task/models/task_details_model.dart';

void showAddSubtaskDialog({
  required BuildContext context,
  required TaskDetailsController controller,
}) {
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
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                        final success = await controller.addSubtask(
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

void showEditSubtaskDialog({
  required BuildContext context,
  required TaskDetailsController controller,
  required TaskSubtaskItem subtask,
}) {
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
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                      Icon(Icons.edit_note_rounded, color: c.accent, size: 20),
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
                        final success = await controller.updateSubtaskTitle(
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

void showDeleteSubtaskDialog({
  required BuildContext context,
  required TaskDetailsController controller,
  required TaskSubtaskItem subtask,
}) {
  final c = context.colors;
  bool isDeleting = false;

  showDialog(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: c.surface,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                            await controller.deleteSubtask(subtask.id);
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

void showTaskStatusBottomSheet({
  required BuildContext context,
  required TaskDetailsController controller,
  required TaskDetailsItem task,
}) {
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
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(Icons.check_circle_rounded, color: c.accent)
                            : null,
                        onTap: () async {
                          Navigator.pop(ctx);
                          final success = await controller.updateStatus(s);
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

void showDeleteTaskConfirmationDialog({
  required BuildContext context,
  required TaskDetailsController controller,
  required VoidCallback onDeleted,
}) {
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
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
                        setDialogState(() => isDeleting = true);
                        final success = await controller.deleteTask();
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                        }
                        if (success) {
                          AppToast.success('Task deleted successfully');
                          onDeleted();
                        } else {
                          AppToast.error('Failed to delete task');
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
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

/// Dialog allowing users to edit task title, priority, and estimated hours
class EditTaskDialog extends StatefulWidget {
  final TaskDetailsItem task;
  final Future<bool> Function({
    required String title,
    required String priority,
    double? estimatedHours,
  }) onSave;

  const EditTaskDialog({
    super.key,
    required this.task,
    required this.onSave,
  });

  @override
  State<EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<EditTaskDialog> {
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
class LogTimeDialog extends StatefulWidget {
  final TaskDetailsItem task;
  final Future<bool> Function(double hours) onLogTime;

  const LogTimeDialog({
    super.key,
    required this.task,
    required this.onLogTime,
  });

  @override
  State<LogTimeDialog> createState() => _LogTimeDialogState();
}

class _LogTimeDialogState extends State<LogTimeDialog> {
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
