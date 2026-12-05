import 'package:flutter/material.dart';
import 'package:projectchat/app/app.dart';
import 'package:projectchat/app/app_state.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/project/controllers/project_controller.dart';
import 'package:projectchat/features/task/controllers/task_controller.dart';
import 'package:projectchat/features/task/models/task_model.dart';
import 'package:projectchat/features/task/screens/calendar/calendar_screen.dart';
import 'package:projectchat/features/task/screens/tasks/create_task/create_task_screen.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/task_details_screen.dart';
import 'package:projectchat/features/task/screens/tasks/tasks/widgets/task_card.dart';
import 'package:projectchat/features/task/screens/tasks/tasks/widgets/task_filter_sheet.dart';
import 'package:projectchat/features/task/screens/tasks/tasks/widgets/tasks_active_filters_banner.dart';
import 'package:projectchat/features/task/screens/tasks/tasks/widgets/tasks_segmented_tabs.dart';
import 'package:projectchat/features/task/screens/tasks/tasks/widgets/tasks_selection_bottom_bar.dart';
import 'package:projectchat/features/task/screens/tasks/tasks/widgets/tasks_sheets_and_dialogs.dart';
import 'package:projectchat/features/task/screens/tasks/tasks/widgets/tasks_states.dart';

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
              IconButton(
                icon: const Icon(Icons.drive_file_rename_outline_rounded,
                    size: 22),
                tooltip: 'Bulk Update',
                onPressed: _controller.selectedCount == 0 ||
                        _controller.isBulkActionLoading
                    ? null
                    : () => showTasksBulkUpdateSheet(
                          context: context,
                          controller: _controller,
                        ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    size: 22, color: Color(0xFFEF4444)),
                tooltip: 'Bulk Delete',
                onPressed: _controller.selectedCount == 0 ||
                        _controller.isBulkActionLoading
                    ? null
                    : () => showTasksBulkDeleteDialog(
                          context: context,
                          controller: _controller,
                        ),
              ),
            ] else if (!_isSearching) ...[
              IconButton(
                icon: const Icon(Icons.search_rounded),
                tooltip: 'Search Tasks',
                onPressed: _startSearch,
              ),
              IconButton(
                icon: const Icon(Icons.checklist_rounded),
                tooltip: 'Select Tasks',
                onPressed: () => _controller.enterSelectionMode(),
              ),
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
              _FilterButton(
                hasActiveFilters: _controller.hasActiveFilters,
                onPressed: _openFilterBottomSheet,
              ),
            ] else ...[
              _FilterButton(
                hasActiveFilters: _controller.hasActiveFilters,
                onPressed: _openFilterBottomSheet,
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
            ? TasksSelectionBottomBar(
                isActionDisabled: _controller.selectedCount == 0 ||
                    _controller.isBulkActionLoading,
                onBulkUpdate: () => showTasksBulkUpdateSheet(
                  context: context,
                  controller: _controller,
                ),
                onBulkDelete: () => showTasksBulkDeleteDialog(
                  context: context,
                  controller: _controller,
                ),
              )
            : null,
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: TasksSegmentedTabs(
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
            if (_controller.hasActiveFilters)
              TasksActiveFiltersBanner(controller: _controller),
            const SizedBox(height: 4),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) {
                  _controller.setTabIndex(i);
                },
                children: [
                  _buildTabContent(
                    c: c,
                    tasks: _controller.filteredAllTasks,
                    isLoading: _controller.isAllTasksLoading,
                    error: _controller.allTasksError,
                    onRefresh: () => _controller.fetchAllTasks(isRefresh: true),
                    emptySubtitle: 'There are no project tasks created yet.',
                  ),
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

  Widget _buildTabContent({
    required AppColors c,
    required List<TaskModel> tasks,
    required bool isLoading,
    required String? error,
    required Future<void> Function() onRefresh,
    required String emptySubtitle,
  }) {
    if (isLoading) {
      return const TasksShimmerList();
    }

    if (error != null) {
      return TasksErrorState(
        errorMessage: error,
        onRetry: onRefresh,
      );
    }

    if (tasks.isEmpty) {
      if (_controller.isSearching) {
        return TasksSearchEmptyState(
          searchQuery: _controller.searchQuery,
          onClearSearch: () {
            _searchController.clear();
            _controller.clearSearch();
            setState(() {});
          },
        );
      }
      return TasksEmptyState(
        hasFilters: _controller.hasActiveFilters,
        defaultSubtitle: emptySubtitle,
        onClearFilters: () => _controller.clearFilters(),
        onRefresh: onRefresh,
      );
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
          return TaskCard(
            task: task,
            inSelectionMode: _controller.isSelectionMode,
            isSelected: _controller.isTaskSelected(task.id),
            onTap: () {
              if (_controller.isSelectionMode) {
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
              if (!_controller.isSelectionMode) {
                _controller.enterSelectionMode(task.id);
              } else {
                showTaskListStatusUpdateSheet(
                  context: context,
                  controller: _controller,
                  task: task,
                );
              }
            },
            onSelectionChanged: (_) => _controller.toggleTaskSelection(task.id),
            onStatusTap: () => showTaskListStatusUpdateSheet(
              context: context,
              controller: _controller,
              task: task,
            ),
          );
        },
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final bool hasActiveFilters;
  final VoidCallback onPressed;

  const _FilterButton({
    required this.hasActiveFilters,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.tune_rounded),
          tooltip: 'Filter Tasks',
          onPressed: onPressed,
        ),
        if (hasActiveFilters)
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
    );
  }
}
