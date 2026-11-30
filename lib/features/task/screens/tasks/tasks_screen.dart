import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/app/app_state.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/task/controllers/task_controller.dart';
import 'package:projectchat/features/task/screens/tasks/widgets/task_filter_sheet.dart';
import 'package:projectchat/features/task/screens/tasks/task_details_screen.dart';
import 'package:projectchat/core/error/app_exception.dart';
import 'package:projectchat/features/task/screens/tasks/create_task_screen.dart';
import 'package:projectchat/features/task/screens/calendar/calendar_screen.dart';
import 'package:projectchat/features/task/models/task_model.dart';
import 'package:projectchat/features/project/controllers/project_controller.dart';
import 'package:projectchat/app/app.dart';

import '../../../../data/widgets/avatar.dart';
import '../../../../data/widgets/pills.dart';
import '../../../../data/widgets/shimmer_loading.dart';


class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  /// Allows external navigation (e.g. RootShell bottom nav) to close active search
  static VoidCallback? closeActiveSearch;

  /// Allows external navigation (e.g. RootShell bottom nav) to reset bulk selection
  static VoidCallback? resetSelection;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with RouteAware {
  final TaskController _controller = TaskController.instance;
  late final PageController _pageController;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    TasksScreen.closeActiveSearch = _stopSearch;
    TasksScreen.resetSelection = () => _controller.exitSelectionMode();
    _pageController = PageController(initialPage: _controller.tabIndex);
    _controller.addListener(_onControllerChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.fetchCurrentTab();

        // Ensure projects are loaded
        if (ProjectController.instance.projects.isEmpty) {
          ProjectController.instance.fetchProjects();
        }
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute != null) {
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void didPushNext() {
    // Automatically close active search and reset bulk selection when navigating to another screen
    _stopSearch();
    _controller.exitSelectionMode();
    super.didPushNext();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    if (TasksScreen.closeActiveSearch == _stopSearch) {
      TasksScreen.closeActiveSearch = null;
    }
    TasksScreen.resetSelection = null;
    _controller.exitSelectionMode();
    _pageController.dispose();
    _controller.removeListener(_onControllerChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _startSearch() {
    setState(() {
      _isSearching = true;
    });
    _searchFocusNode.requestFocus();
  }

  void _stopSearch() {
    if (!_isSearching && _searchController.text.isEmpty) return;
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
    _searchFocusNode.unfocus();
    _controller.clearSearch();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // Sync page view if index changed outside
        if (_pageController.hasClients &&
            _pageController.page?.round() != _controller.tabIndex) {
          _pageController.animateToPage(
            _controller.tabIndex,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
          );
        }
        setState(() {});
      }
    });
  }

  void _openCreateTaskScreen() {
    _stopSearch();
    _controller.exitSelectionMode();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateTaskScreen(
          initialProjectId: _controller.selectedProjectId,
        ),
      ),
    ).then((val) {
      if (val == true && mounted) {
        _controller.fetchCurrentTab(isRefresh: true);
      }
    });
  }

  void _openFilterBottomSheet() {
    _searchFocusNode.unfocus();
    _controller.exitSelectionMode();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => TaskFilterSheet(
        initialProjectId: _controller.selectedProjectId,
        initialStatus: _controller.selectedStatus,
        initialPriority: _controller.selectedPriority,
        onApply: ({
          dynamic projectId,
          required String status,
          required String priority,
        }) {
          _controller.applyFilters(
            projectId: projectId,
            status: status,
            priority: priority,
          );
        },
        onClear: () {
          _controller.clearFilters();
        },
      ),
    );
  }

  void _showStatusUpdateSheet(TaskModel task) {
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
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
                              await _controller.updateTaskStatus(task.id, s);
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

  void _showBulkUpdateSheet() {
    final c = context.colors;
    final selectedIds = _controller.selectedTaskIds.toList();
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
                                    'Bulk Update (${_controller.selectedCount} Tasks)',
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
                                side: BorderSide(
                                    color: isSel ? sColor : c.border),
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
                                side: BorderSide(
                                    color: isSel ? pColor : c.border),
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
                                          await _controller.bulkUpdateTasks(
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

  void _showBulkDeleteDialog() {
    final c = context.colors;
    final selectedIds = _controller.selectedTaskIds.toList();
    final count =
        selectedIds.isNotEmpty ? selectedIds.length : _controller.selectedCount;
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
                              final res = await _controller.bulkDeleteTasks(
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

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final appState = AppStateScope.of(context);
    final canCreateTask = appState.isManagerPlus;

    return PopScope(
      canPop: !_isSearching && !_controller.isSelectionMode,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          if (_controller.isSelectionMode) {
            _controller.exitSelectionMode();
          } else if (_isSearching) {
            _stopSearch();
          }
        }
      },
      child: Scaffold(
        backgroundColor: c.pageBg,
        appBar: AppBar(
          toolbarHeight: _controller.isSelectionMode ? 54 : null,
          leadingWidth: _isSearching ? 42 : null,
          titleSpacing: (_isSearching || _controller.isSelectionMode)
              ? 0
              : NavigationToolbar.kMiddleSpacing,
          leading: _controller.isSelectionMode
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 22),
                  tooltip: 'Exit Selection',
                  onPressed: () => _controller.exitSelectionMode(),
                )
              : (_isSearching
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 18),
                      tooltip: 'Back',
                      splashRadius: 20,
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 40, minHeight: 40),
                      onPressed: _stopSearch,
                    )
                  : null),
          title: _controller.isSelectionMode
              ? Text(
                  '${_controller.selectedCount} selected',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 18),
                )
              : (_isSearching
                  ? Container(
                      height: 40,
                      margin: const EdgeInsets.only(left: 4, right: 8),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: c.border,
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        textAlignVertical: TextAlignVertical.center,
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 0),
                          hintText: 'Search tasks or projects...',
                          hintStyle: TextStyle(
                            color: c.textMuted.withAlpha(170),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                          ),
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          prefixIcon: Icon(Icons.search_rounded,
                              size: 19, color: c.textMuted),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 36, minHeight: 36),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? GestureDetector(
                                  onTap: () {
                                    _searchController.clear();
                                    _controller.clearSearch();
                                    setState(() {});
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(9.0),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: c.textMuted,
                                    ),
                                  ),
                                )
                              : null,
                          suffixIconConstraints:
                              const BoxConstraints(minWidth: 34, minHeight: 34),
                        ),
                        onChanged: (val) {
                          _controller.setSearchQuery(val);
                          setState(() {});
                        },
                      ),
                    )
                  : const Text(
                      'Tasks',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                    )),
          actions: [
            if (_controller.isSelectionMode) ...[
              // Select All / Deselect All
              IconButton(
                icon: Icon(
                  _controller.tasks.isNotEmpty &&
                          _controller.tasks
                              .every((t) => _controller.isTaskSelected(t.id))
                      ? Icons.deselect_rounded
                      : Icons.select_all_rounded,
                  size: 22,
                ),
                tooltip: _controller.tasks.isNotEmpty &&
                        _controller.tasks
                            .every((t) => _controller.isTaskSelected(t.id))
                    ? 'Deselect All'
                    : 'Select All',
                onPressed: () => _controller.toggleSelectAll(),
              ),

              // Bulk Update Action
              IconButton(
                icon: const Icon(Icons.drive_file_rename_outline_rounded,
                    size: 22),
                tooltip: 'Bulk Update',
                onPressed: _controller.selectedCount == 0 ||
                        _controller.isBulkActionLoading
                    ? null
                    : _showBulkUpdateSheet,
              ),

              // Bulk Delete Action
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    size: 22, color: Color(0xFFEF4444)),
                tooltip: 'Bulk Delete',
                onPressed: _controller.selectedCount == 0 ||
                        _controller.isBulkActionLoading
                    ? null
                    : _showBulkDeleteDialog,
              ),
            ] else if (!_isSearching) ...[
              // Search Icon
              IconButton(
                icon: const Icon(Icons.search_rounded),
                tooltip: 'Search Tasks',
                onPressed: _startSearch,
              ),

              // Multi-Select Icon
              IconButton(
                icon: const Icon(Icons.checklist_rounded),
                tooltip: 'Select Tasks',
                onPressed: () => _controller.enterSelectionMode(),
              ),

              // Calendar Icon
              IconButton(
                icon: const Icon(Icons.calendar_month_rounded),
                tooltip: 'Calendar & Deadlines',
                onPressed: () {
                  _stopSearch();
                  _controller.exitSelectionMode();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CalendarScreen(),
                    ),
                  );
                },
              ),

              // Filter Icon (always accessible so user can filter while searching)
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.tune_rounded),
                    tooltip: 'Filter Tasks',
                    onPressed: _openFilterBottomSheet,
                  ),
                  if (_controller.hasActiveFilters)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: c.accent,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.surface, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ] else ...[
              // Filter Icon while searching
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.tune_rounded),
                    tooltip: 'Filter Tasks',
                    onPressed: _openFilterBottomSheet,
                  ),
                  if (_controller.hasActiveFilters)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: c.accent,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.surface, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(width: 6),
          ],
        ),
        floatingActionButton: _controller.isSelectionMode
            ? null
            : (canCreateTask
                ? FloatingActionButton.extended(
                    heroTag: 'tasks_fab',
                    onPressed: _openCreateTaskScreen,
                    backgroundColor: c.accent,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text(
                      'New Task',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                  )
                : null),
        bottomNavigationBar: _controller.isSelectionMode
            ? Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border(top: BorderSide(color: c.border)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _controller.selectedCount == 0 ||
                                  _controller.isBulkActionLoading
                              ? null
                              : _showBulkUpdateSheet,
                          icon: const Icon(
                              Icons.drive_file_rename_outline_rounded,
                              size: 18),
                          label: const Text('Bulk Update',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _controller.selectedCount == 0 ||
                                  _controller.isBulkActionLoading
                              ? null
                              : _showBulkDeleteDialog,
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18),
                          label: const Text('Bulk Delete',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF4444),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : null,
        body: Column(
          children: [
            // Segmented Tabs: All Tasks / My Tasks
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: _SegmentedTabs(
                labels: const ['All Tasks', 'My Tasks'],
                index: _controller.tabIndex,
                onChanged: (i) {
                  _pageController.animateToPage(
                    i,
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeInOut,
                  );
                },
              ),
            ),

            // Active Filter Chips & Clear Filters Banner (Shown only when filters are active)
            if (_controller.hasActiveFilters) _buildActiveFiltersBanner(c),

            const SizedBox(height: 4),

            // Swipeable PageView for All Tasks & My Tasks with Shimmer and Pull-to-Refresh
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) {
                  _controller.setTabIndex(i);
                },
                children: [
                  // Page 0: All Project Tasks
                  _buildTabContent(
                    c: c,
                    tasks: _controller.filteredAllTasks,
                    isLoading: _controller.isAllTasksLoading,
                    error: _controller.allTasksError,
                    onRefresh: () => _controller.fetchAllTasks(isRefresh: true),
                    emptySubtitle: 'There are no project tasks created yet.',
                  ),

                  // Page 1: My Assigned Tasks
                  _buildTabContent(
                    c: c,
                    tasks: _controller.filteredMyTasks,
                    isLoading: _controller.isMyTasksLoading,
                    error: _controller.myTasksError,
                    onRefresh: () => _controller.fetchMyTasks(isRefresh: true),
                    emptySubtitle:
                        'You do not have any tasks assigned to you right now.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Active filter indicators with one-tap removal and Clear Filters action
  Widget _buildActiveFiltersBanner(AppColors c) {
    String? projectName;
    if (_controller.selectedProjectId != null) {
      final matches = ProjectController.instance.projects.where(
          (p) => p.id.toString() == _controller.selectedProjectId.toString());
      projectName = matches.isNotEmpty
          ? matches.first.name
          : 'Project #${_controller.selectedProjectId}';
    }

    final activeStatus =
        _controller.selectedStatus != 'All' ? _controller.selectedStatus : null;
    final activePriority = _controller.selectedPriority != 'All'
        ? _controller.selectedPriority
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
                    _buildActiveFilterBadge(
                      label: 'Project: $projectName',
                      onClear: () => _controller.setProjectFilter(null),
                      c: c,
                    ),
                  if (activeStatus != null)
                    _buildActiveFilterBadge(
                      label: 'Status: $activeStatus',
                      onClear: () => _controller.setStatusFilter('All'),
                      c: c,
                    ),
                  if (activePriority != null)
                    _buildActiveFilterBadge(
                      label: 'Priority: $activePriority',
                      onClear: () => _controller.setPriorityFilter('All'),
                      c: c,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: () => _controller.clearFilters(),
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

  Widget _buildActiveFilterBadge({
    required String label,
    required VoidCallback onClear,
    required AppColors c,
  }) {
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

  /// Builds tab content with Shimmer, Error, Empty, and Task Cards
  Widget _buildTabContent({
    required AppColors c,
    required List<TaskModel> tasks,
    required bool isLoading,
    required String? error,
    required Future<void> Function() onRefresh,
    required String emptySubtitle,
  }) {
    if (isLoading) {
      return _buildShimmerList();
    }

    if (error != null) {
      return _buildErrorState(c, error, onRefresh);
    }

    if (tasks.isEmpty) {
      if (_controller.isSearching) {
        return _buildSearchEmptyState(c);
      }
      return _buildEmptyState(c, emptySubtitle, onRefresh);
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: c.accent,
      backgroundColor: c.surface,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
        itemCount: tasks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final task = tasks[i];
          return _buildTaskCard(c, task);
        },
      ),
    );
  }

  /// Professional, responsive task card featuring title, status, priority,
  /// deadline, assignee, project name & color indicator, and overdue alert
  Widget _buildTaskCard(AppColors c, TaskModel task) {
    final isOverdue = task.isOverdue;
    final inSelectionMode = _controller.isSelectionMode;
    final isSelected = _controller.isTaskSelected(task.id);

    return InkWell(
      onTap: () {
        if (inSelectionMode) {
          _controller.toggleTaskSelection(task.id);
        } else {
          _stopSearch();
          _controller.exitSelectionMode();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TaskDetailsScreen(taskId: task.id),
            ),
          ).then((_) {
            _controller.exitSelectionMode();
            if (mounted) {
              _controller.fetchCurrentTab(isRefresh: true);
            }
          });
        }
      },
      onLongPress: () {
        if (!inSelectionMode) {
          _controller.enterSelectionMode(task.id);
        } else {
          _showStatusUpdateSheet(task);
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? c.accent.withAlpha(22) : c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? c.accent
                : (isOverdue
                    ? const Color(0xFFEF4444).withAlpha(120)
                    : c.border),
            width: isSelected || isOverdue ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isOverdue ? 12 : 6),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (inSelectionMode) ...[
              Padding(
                padding: const EdgeInsets.only(right: 10, top: 2),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: isSelected,
                    activeColor: c.accent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4)),
                    onChanged: (_) => _controller.toggleTaskSelection(task.id),
                  ),
                ),
              ),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Project Badge & Priority Pill & Overdue Indicator
                  Row(
                    children: [
                      // Project badge with dot
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: task.projectColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          task.projectName,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Overdue warning pill
                      if (isOverdue) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444).withAlpha(25),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: const Color(0xFFEF4444).withAlpha(90),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                size: 11,
                                color: Color(0xFFEF4444),
                              ),
                              SizedBox(width: 3),
                              Text(
                                'OVERDUE',
                                style: TextStyle(
                                  fontSize: 10,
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

                      // Priority Pill
                      PriorityPill(task.priorityDisplay),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Task Title
                  Text(
                    task.title,
                    style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      height: 1.25,
                    ),
                  ),

                  // Description snippet if available
                  if (task.description != null &&
                      task.description!.trim().isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      task.description!.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: c.textMuted,
                        height: 1.3,
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),

                  // Progress Bar line if active or completed
                  if (task.progress > 0 || task.isCompleted) ...[
                    ProgressBarLine(task.progress),
                    const SizedBox(height: 10),
                  ],

                  // Bottom Meta Row: Assignee, Deadline & Status
                  Row(
                    children: [
                      // Assignee representation
                      if (task.assignees.length > 1)
                        SizedBox(
                          width: 44,
                          height: 24,
                          child: Stack(
                            children: [
                              UserAvatar(
                                name: task.assignees[0].name,
                                initials: task.assignees[0].initials,
                                avatarUrl: task.assignees[0].avatarUrl,
                                avatarColor: task.assignees[0].avatarColor,
                                size: 24,
                              ),
                              Positioned(
                                left: 14,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: c.accentSoft,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: c.surface,
                                      width: 1.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '+${task.assignees.length - 1}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: c.accentStrong,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (task.assignee != null)
                        UserAvatar(
                          name: task.assignee!.name,
                          initials: task.assignee!.initials,
                          avatarUrl: task.assignee!.avatarUrl,
                          avatarColor: task.assignee!.avatarColor,
                          size: 24,
                        )
                      else
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: c.border,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.person_outline_rounded,
                            size: 14,
                            color: c.textMuted,
                          ),
                        ),

                      const SizedBox(width: 8),

                      // Assignee Name
                      Expanded(
                        child: Text(
                          task.assignees.length > 1
                              ? '${task.assignees[0].name} +${task.assignees.length - 1}'
                              : (task.assignee?.name ?? 'Unassigned'),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      const SizedBox(width: 6),

                      // Deadline Indicator (Highlighted if Overdue)
                      Icon(
                        isOverdue
                            ? Icons.alarm_rounded
                            : Icons.calendar_today_outlined,
                        size: 13,
                        color:
                            isOverdue ? const Color(0xFFEF4444) : c.textFaint,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        task.formattedDeadline,
                        style: TextStyle(
                          fontSize: 11.5,
                          color:
                              isOverdue ? const Color(0xFFEF4444) : c.textFaint,
                          fontWeight:
                              isOverdue ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),

                      const SizedBox(width: 10),

                      // Status Pill (tap to update status)
                      InkWell(
                        onTap: () => _showStatusUpdateSheet(task),
                        borderRadius: BorderRadius.circular(12),
                        child: StatusPill(task.statusDisplay),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Shimmer skeleton loading list
  Widget _buildShimmerList() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 80),
      itemCount: 5,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, __) => const AppShimmer(
        child: _TaskCardSkeleton(),
      ),
    );
  }

  /// Error state view with retry action
  Widget _buildErrorState(
    AppColors c,
    String errorMessage,
    Future<void> Function() onRetry,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.red.withAlpha(25),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.error_outline_rounded,
                size: 36,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load tasks',
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              errorMessage,
              style: TextStyle(color: c.textMuted, fontSize: 13.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Empty state view with contextual advice and Clear Filters action
  Widget _buildEmptyState(
    AppColors c,
    String defaultSubtitle,
    Future<void> Function() onRefresh,
  ) {
    final hasFilters = _controller.hasActiveFilters;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: c.accentSoft,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                hasFilters
                    ? Icons.filter_alt_off_rounded
                    : Icons.task_alt_outlined,
                size: 38,
                color: c.accent,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasFilters ? 'No Matching Tasks' : 'No Tasks Found',
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasFilters
                  ? 'No tasks matched your active filter criteria.\nTry clearing or adjusting filters.'
                  : defaultSubtitle,
              style: TextStyle(color: c.textMuted, fontSize: 13.5, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            if (hasFilters)
              ElevatedButton.icon(
                onPressed: () => _controller.clearFilters(),
                icon: const Icon(Icons.clear_all_rounded, size: 18),
                label: const Text('Clear Filters'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              )
            else
              OutlinedButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Refresh'),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: c.border),
                  foregroundColor: c.textPrimary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Empty state view when search query produces no results
  Widget _buildSearchEmptyState(AppColors c) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: c.accent.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 38,
                color: c.accent,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No Matching Tasks',
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No tasks matched "${_controller.searchQuery}". Try searching with another task title or project name.',
              style: TextStyle(
                color: c.textMuted,
                fontSize: 13.5,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                _searchController.clear();
                _controller.clearSearch();
                setState(() {});
              },
              icon: const Icon(Icons.clear_rounded, size: 18),
              label: const Text('Clear Search'),
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer skeleton item for loading task cards
class _TaskCardSkeleton extends StatelessWidget {
  const _TaskCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ShimmerCircle(size: 8),
              SizedBox(width: 8),
              ShimmerBox(width: 90, height: 14),
              Spacer(),
              ShimmerBox(width: 60, height: 20, borderRadius: 10),
            ],
          ),
          SizedBox(height: 12),
          ShimmerBox(width: double.infinity, height: 16),
          SizedBox(height: 6),
          ShimmerBox(width: 220, height: 13),
          SizedBox(height: 14),
          Row(
            children: [
              ShimmerCircle(size: 24),
              SizedBox(width: 8),
              ShimmerBox(width: 100, height: 12),
              Spacer(),
              ShimmerBox(width: 70, height: 12),
              SizedBox(width: 8),
              ShimmerBox(width: 65, height: 20, borderRadius: 10),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  const _SegmentedTabs({
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.pageBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = i == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? c.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: selected
                      ? [BoxShadow(color: c.border, blurRadius: 2)]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? c.textPrimary : c.textMuted,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
