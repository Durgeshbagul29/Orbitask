import 'package:flutter/material.dart';
import 'package:projectchat/core/error/app_exception.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/data/widgets/pills.dart';
import 'package:projectchat/features/task/controllers/task_controller.dart';
import 'package:projectchat/features/task/models/task_model.dart';

void showTaskListStatusUpdateSheet({
  required BuildContext context,
  required TaskController controller,
  required TaskModel task,
}) {
  final c = context.colors;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(ctx).size.height * 0.8,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: SafeArea(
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: task.projectColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Update Status: ${task.title}',
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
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
                        final success =
                            await controller.updateTaskStatus(task.id, s);
                        if (success) {
                          AppToast.success('Task status updated to $s');
                        } else {
                          AppToast.error('Failed to update status on server');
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
  );
}

void showTasksBulkUpdateSheet({
  required BuildContext context,
  required TaskController controller,
}) {
  final c = context.colors;
  final selectedIds = controller.selectedTaskIds.toList();
  String? selectedStatus;
  String? selectedPriority;
  bool isUpdating = false;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    isDismissible: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final isEnabled =
              (selectedStatus != null || selectedPriority != null) &&
                  !isUpdating;

          return PopScope(
            canPop: !isUpdating,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.85,
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: c.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: c.accent.withAlpha(25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                                Icons.drive_file_rename_outline_rounded,
                                color: c.accent,
                                size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bulk Update (${controller.selectedCount} Tasks)',
                                  style: TextStyle(
                                    color: c.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 17,
                                  ),
                                ),
                                Text(
                                  'Select status and/or priority to apply',
                                  style: TextStyle(
                                      color: c.textMuted, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed:
                                isUpdating ? null : () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Update Status (Optional)',
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          {'key': 'todo', 'label': 'To Do'},
                          {'key': 'in_progress', 'label': 'In Progress'},
                          {'key': 'review', 'label': 'Review'},
                          {'key': 'testing', 'label': 'Testing'},
                          {'key': 'completed', 'label': 'Completed'},
                          {'key': 'blocked', 'label': 'Blocked'},
                        ].map((item) {
                          final key = item['key']!;
                          final label = item['label']!;
                          final isSel = selectedStatus == key;
                          final sColor = statusColor(label);
                          return ChoiceChip(
                            label: Text(label),
                            selected: isSel,
                            selectedColor: sColor.withAlpha(45),
                            labelStyle: TextStyle(
                              color: isSel ? sColor : c.textPrimary,
                              fontWeight:
                                  isSel ? FontWeight.w700 : FontWeight.w500,
                              fontSize: 13,
                            ),
                            backgroundColor: c.pageBg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(color: isSel ? sColor : c.border),
                            ),
                            onSelected: isUpdating
                                ? null
                                : (val) {
                                    setSheetState(() {
                                      selectedStatus = val ? key : null;
                                    });
                                  },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Update Priority (Optional)',
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          {'key': 'low', 'label': 'Low'},
                          {'key': 'medium', 'label': 'Medium'},
                          {'key': 'high', 'label': 'High'},
                          {'key': 'urgent', 'label': 'Urgent'},
                        ].map((item) {
                          final key = item['key']!;
                          final label = item['label']!;
                          final isSel = selectedPriority == key;
                          final pColor = priorityColor(label);
                          return ChoiceChip(
                            label: Text(label),
                            selected: isSel,
                            selectedColor: pColor.withAlpha(45),
                            labelStyle: TextStyle(
                              color: isSel ? pColor : c.textPrimary,
                              fontWeight:
                                  isSel ? FontWeight.w700 : FontWeight.w500,
                              fontSize: 13,
                            ),
                            backgroundColor: c.pageBg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(color: isSel ? pColor : c.border),
                            ),
                            onSelected: isUpdating
                                ? null
                                : (val) {
                                    setSheetState(() {
                                      selectedPriority = val ? key : null;
                                    });
                                  },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: !isEnabled
                              ? null
                              : () async {
                                  setSheetState(() {
                                    isUpdating = true;
                                  });
                                  debugPrint(
                                      '🔘 [TasksScreen] User tapped Apply Changes in Bulk Update Sheet');
                                  debugPrint(
                                      '   - Status: $selectedStatus, Priority: $selectedPriority');
                                  try {
                                    final res =
                                        await controller.bulkUpdateTasks(
                                      ids: selectedIds,
                                      status: selectedStatus,
                                      priority: selectedPriority,
                                    );
                                    if (ctx.mounted) {
                                      Navigator.pop(ctx);
                                    }
                                    final updatedCount = (res['data'] is Map)
                                        ? res['data']['updated_count']
                                        : null;
                                    final msg = res['message']?.toString() ??
                                        (updatedCount != null
                                            ? 'Bulk updated $updatedCount tasks'
                                            : 'Bulk updated tasks successfully');
                                    debugPrint(
                                        '🎉 [TasksScreen] Bulk Update Toast: "$msg"');
                                    AppToast.success(msg);
                                  } catch (e) {
                                    debugPrint(
                                        '⚠️ [TasksScreen] Bulk Update caught error: $e');
                                    if (ctx.mounted) {
                                      Navigator.pop(ctx);
                                    }
                                    final is404 = e is AppException &&
                                        (e.statusCode == 404 ||
                                            e.message
                                                .toLowerCase()
                                                .contains('not found'));
                                    final errorMsg = is404
                                        ? 'Some tasks were already removed. Task list refreshed.'
                                        : (e is AppException
                                            ? e.message
                                            : 'Failed to bulk update tasks');
                                    AppToast.error(errorMsg);
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: c.accent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          child: isUpdating
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Apply Changes',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

void showTasksBulkDeleteDialog({
  required BuildContext context,
  required TaskController controller,
}) {
  final c = context.colors;
  final selectedIds = controller.selectedTaskIds.toList();
  final count =
      selectedIds.isNotEmpty ? selectedIds.length : controller.selectedCount;
  bool isDeleting = false;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return PopScope(
            canPop: !isDeleting,
            child: AlertDialog(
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
                  Expanded(
                    child: Text(
                      'Delete $count Tasks?',
                      style: TextStyle(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
              content: Text(
                'Are you sure you want to delete $count selected tasks? This action cannot be undone.',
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
                          setDialogState(() {
                            isDeleting = true;
                          });
                          debugPrint(
                              '🔘 [TasksScreen] User confirmed Bulk Delete for $count tasks (IDs: $selectedIds)');
                          try {
                            final res = await controller.bulkDeleteTasks(
                              ids: selectedIds,
                            );
                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                            }
                            final deletedCount = (res['data'] is Map)
                                ? res['data']['deleted_count']
                                : null;
                            final msg = res['message']?.toString() ??
                                (deletedCount != null
                                    ? 'Bulk deleted $deletedCount tasks'
                                    : 'Bulk deleted tasks successfully');
                            debugPrint(
                                '🎉 [TasksScreen] Bulk Delete Toast: "$msg"');
                            AppToast.success(msg);
                          } catch (e) {
                            debugPrint(
                                '⚠️ [TasksScreen] Bulk Delete caught error: $e');
                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                            }
                            final is404 = e is AppException &&
                                (e.statusCode == 404 ||
                                    e.message
                                        .toLowerCase()
                                        .contains('not found'));
                            final errorMsg = is404
                                ? 'Selected tasks were already removed. Task list refreshed.'
                                : (e is AppException
                                    ? e.message
                                    : 'Failed to bulk delete tasks');
                            AppToast.error(errorMsg);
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
                      : const Text('Delete',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
