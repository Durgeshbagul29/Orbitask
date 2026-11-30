import 'package:flutter/foundation.dart';
import 'package:projectchat/features/task/models/task_model.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/error_messages.dart';
import '../services/task_service.dart';

/// Controller managing tasks, tabs, filters, project selection, swipe-to-change state, and API calls
class TaskController extends ChangeNotifier {
  final TaskService _service;

  static final TaskController instance = TaskController();

  TaskController({TaskService? service})
      : _service = service ?? const TaskService();

  List<TaskModel> _allTasks = [];
  List<TaskModel> _myTasks = [];
  bool _isAllTasksLoading = false;
  bool _isMyTasksLoading = false;
  String? _allTasksError;
  String? _myTasksError;

  // Tabs: 0 = All Tasks, 1 = My Tasks
  int _tabIndex = 0;

  // Filter states
  dynamic _selectedProjectId; // null means "All Projects"
  String _selectedStatus =
      'All'; // All, To Do, In Progress, Review, Testing, Completed, Blocked
  String _selectedPriority = 'All'; // All, Low, Medium, High, Urgent

  String _searchQuery = '';

  // Bulk selection states
  final Set<String> _selectedTaskIds = <String>{};
  bool _isSelectionMode = false;
  bool _isBulkActionLoading = false;

  int get tabIndex => _tabIndex;
  dynamic get selectedProjectId => _selectedProjectId;
  String get selectedStatus => _selectedStatus;
  String get selectedPriority => _selectedPriority;
  String get searchQuery => _searchQuery;
  bool get isSearching => _searchQuery.trim().isNotEmpty;

  bool get isSelectionMode => _isSelectionMode;
  Set<String> get selectedTaskIds => _selectedTaskIds;
  int get selectedCount => _selectedTaskIds.length;
  bool isTaskSelected(dynamic taskId) =>
      _selectedTaskIds.contains(taskId.toString());
  bool get isBulkActionLoading => _isBulkActionLoading;

  List<TaskModel> get allTasks => _allTasks;
  List<TaskModel> get myTasks => _myTasks;
  bool get isAllTasksLoading => _isAllTasksLoading;
  bool get isMyTasksLoading => _isMyTasksLoading;
  String? get allTasksError => _allTasksError;
  String? get myTasksError => _myTasksError;

  /// Filtered All Tasks based on search query (Task title or Project name, case-insensitive)
  List<TaskModel> get filteredAllTasks {
    if (_searchQuery.trim().isEmpty) return _allTasks;
    final q = _searchQuery.toLowerCase().trim();
    return _allTasks.where((t) {
      final matchesTitle = t.title.toLowerCase().contains(q);
      final matchesProject = t.projectName.toLowerCase().contains(q) ||
          (t.project?.name ?? '').toLowerCase().contains(q);
      return matchesTitle || matchesProject;
    }).toList();
  }

  /// Filtered My Tasks based on search query (Task title or Project name, case-insensitive)
  List<TaskModel> get filteredMyTasks {
    if (_searchQuery.trim().isEmpty) return _myTasks;
    final q = _searchQuery.toLowerCase().trim();
    return _myTasks.where((t) {
      final matchesTitle = t.title.toLowerCase().contains(q);
      final matchesProject = t.projectName.toLowerCase().contains(q) ||
          (t.project?.name ?? '').toLowerCase().contains(q);
      return matchesTitle || matchesProject;
    }).toList();
  }

  /// Current active tasks list based on selected tab
  List<TaskModel> get tasks =>
      _tabIndex == 0 ? filteredAllTasks : filteredMyTasks;

  /// Loading state of currently active tab
  bool get isLoading => _tabIndex == 0 ? _isAllTasksLoading : _isMyTasksLoading;

  /// Error message of currently active tab
  String? get errorMessage => _tabIndex == 0 ? _allTasksError : _myTasksError;

  /// Whether any filter is currently applied
  bool get hasActiveFilters =>
      _selectedProjectId != null ||
      _selectedStatus != 'All' ||
      _selectedPriority != 'All';

  /// Total count of active filters
  int get activeFilterCount {
    int count = 0;
    if (_selectedProjectId != null) count++;
    if (_selectedStatus != 'All') count++;
    if (_selectedPriority != 'All') count++;
    return count;
  }

  /// Sets active tab index (e.g. via swipe or tab tap) and loads data if needed
  void setTabIndex(int index) {
    if (_tabIndex != index) {
      debugPrint(
          '📑 [TaskController] Switch tab: $index (${index == 0 ? "All Tasks" : "My Tasks"})');
      _tabIndex = index;
      exitSelectionMode();
      notifyListeners();

      // If data for the switched tab hasn't been fetched yet, fetch it
      if (index == 0 && _allTasks.isEmpty && !_isAllTasksLoading) {
        fetchAllTasks();
      } else if (index == 1 && _myTasks.isEmpty && !_isMyTasksLoading) {
        fetchMyTasks();
      }
    }
  }

  /// Multi-select Mode Helpers
  void enterSelectionMode([dynamic initialTaskId]) {
    _isSelectionMode = true;
    if (initialTaskId != null) {
      _selectedTaskIds.add(initialTaskId.toString());
    }
    notifyListeners();
  }

  void exitSelectionMode() {
    if (_isSelectionMode || _selectedTaskIds.isNotEmpty) {
      _isSelectionMode = false;
      _selectedTaskIds.clear();
      notifyListeners();
    }
  }

  void toggleTaskSelection(dynamic taskId) {
    final key = taskId.toString();
    if (_selectedTaskIds.contains(key)) {
      _selectedTaskIds.remove(key);
      if (_selectedTaskIds.isEmpty) {
        _isSelectionMode = false;
      }
    } else {
      _isSelectionMode = true;
      _selectedTaskIds.add(key);
    }
    notifyListeners();
  }

  void selectAllVisibleTasks() {
    final currentTasks = tasks;
    for (final t in currentTasks) {
      _selectedTaskIds.add(t.id.toString());
    }
    _isSelectionMode = true;
    notifyListeners();
  }

  void clearSelection() {
    _selectedTaskIds.clear();
    notifyListeners();
  }

  void toggleSelectAll() {
    final currentTasks = tasks;
    if (currentTasks.isEmpty) return;
    final allSelected =
        currentTasks.every((t) => _selectedTaskIds.contains(t.id.toString()));
    if (allSelected) {
      _selectedTaskIds.clear();
      _isSelectionMode = false;
    } else {
      _isSelectionMode = true;
      for (final t in currentTasks) {
        _selectedTaskIds.add(t.id.toString());
      }
    }
    notifyListeners();
  }

  /// Sets search query and updates UI in real-time
  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      notifyListeners();
    }
  }

  /// Clears active search query
  void clearSearch() {
    if (_searchQuery.isNotEmpty) {
      _searchQuery = '';
      notifyListeners();
    }
  }

  /// Sets project filter specifically
  void setProjectFilter(dynamic projectId) {
    if (_selectedProjectId != projectId) {
      debugPrint('🔍 [TaskController] Set Project Filter: $projectId');
      _selectedProjectId = projectId;
      _allTasks = [];
      exitSelectionMode();
      fetchCurrentTab();
    }
  }

  /// Applies all filters (Project, Status, Priority)
  void applyFilters({
    dynamic projectId,
    required String status,
    required String priority,
  }) {
    debugPrint(
        '🔍 [TaskController] Apply Filters -> Project: $projectId, Status: "$status", Priority: "$priority"');
    _selectedProjectId = projectId;
    _selectedStatus = status;
    _selectedPriority = priority;

    _allTasks = [];
    _myTasks = [];
    exitSelectionMode();
    fetchCurrentTab();
  }

  /// Clears all filters and reloads data from API
  void clearFilters() {
    debugPrint('🧹 [TaskController] Clear all filters called');
    _selectedProjectId = null;
    _selectedStatus = 'All';
    _selectedPriority = 'All';
    _allTasks = [];
    _myTasks = [];
    exitSelectionMode();
    fetchCurrentTab();
  }

  /// Sets single status filter and reloads
  void setStatusFilter(String status) {
    if (_selectedStatus != status) {
      _selectedStatus = status;
      _allTasks = [];
      _myTasks = [];
      fetchCurrentTab();
    }
  }

  /// Sets single priority filter and reloads
  void setPriorityFilter(String priority) {
    if (_selectedPriority != priority) {
      _selectedPriority = priority;
      _allTasks = [];
      _myTasks = [];
      fetchCurrentTab();
    }
  }

  /// Fetches data for whichever tab is currently active
  Future<void> fetchCurrentTab({bool isRefresh = false}) async {
    if (_tabIndex == 0) {
      await fetchAllTasks(isRefresh: isRefresh);
    } else {
      await fetchMyTasks(isRefresh: isRefresh);
    }
  }

  /// Convenience method matching previous signature
  Future<void> fetchTasks({bool isRefresh = false}) async {
    await fetchCurrentTab(isRefresh: isRefresh);
  }

  /// Fetches All Project Tasks:
  /// GET {{baseUrl}}/tasks?project_id={{projectId}}&status=&priority=
  Future<void> fetchAllTasks({bool isRefresh = false}) async {
    debugPrint(
        '🔄 [TaskController] Fetching All Tasks -> project_id: $_selectedProjectId, status: "$_selectedStatus", priority: "$_selectedPriority", isRefresh: $isRefresh');

    if (!isRefresh) {
      _isAllTasksLoading = true;
      _allTasksError = null;
      notifyListeners();
    }

    try {
      final result = await _service.getTasks(
        projectId: _selectedProjectId,
        status: _selectedStatus,
        priority: _selectedPriority,
      );
      _allTasks = result;
      _allTasksError = null;
      debugPrint(
          '✅ [TaskController] Successfully loaded ${_allTasks.length} All Tasks.');
    } on AppException catch (e) {
      _allTasksError = e.message;
      debugPrint('❌ [TaskController] AppException: ${e.message}');
    } catch (e) {
      _allTasksError = ErrorMessages.serverError;
      debugPrint('❌ [TaskController] Unexpected error: $e');
    } finally {
      _isAllTasksLoading = false;
      notifyListeners();
    }
  }

  /// Fetches My Assigned Tasks:
  /// GET {{baseUrl}}/tasks/mine
  Future<void> fetchMyTasks({bool isRefresh = false}) async {
    debugPrint(
        '🔄 [TaskController] Fetching My Tasks -> status: "$_selectedStatus", priority: "$_selectedPriority", isRefresh: $isRefresh');

    if (!isRefresh) {
      _isMyTasksLoading = true;
      _myTasksError = null;
      notifyListeners();
    }

    try {
      final result = await _service.getMyAssignedTasks(
        status: _selectedStatus,
        priority: _selectedPriority,
      );
      _myTasks = result;
      _myTasksError = null;
      debugPrint(
          '✅ [TaskController] Successfully loaded ${_myTasks.length} My Tasks.');
    } on AppException catch (e) {
      _myTasksError = e.message;
      debugPrint('❌ [TaskController] AppException: ${e.message}');
    } catch (e) {
      _myTasksError = ErrorMessages.serverError;
      debugPrint('❌ [TaskController] Unexpected error: $e');
    } finally {
      _isMyTasksLoading = false;
      notifyListeners();
    }
  }

  /// Updates status for a task via PUT API and reflects locally
  Future<bool> updateTaskStatus(dynamic taskId, String newStatus,
      {int position = 0}) async {
    debugPrint(
        '🚀 [TaskController] Requesting status update for Task #$taskId to "$newStatus" (position: $position)');
    final mappedStatus = TaskService.mapStatusToApi(newStatus);
    final isDone = mappedStatus == 'completed';

    try {
      await _service.updateTaskStatus(
        taskId: taskId,
        status: mappedStatus,
        position: position,
      );

      // Update in _allTasks
      final allIdx =
          _allTasks.indexWhere((t) => t.id.toString() == taskId.toString());
      if (allIdx != -1) {
        final cur = _allTasks[allIdx];
        _allTasks[allIdx] = cur.copyWith(
          status: mappedStatus,
          progress: isDone ? 100 : cur.progress,
        );
      }

      // Update in _myTasks
      final myIdx =
          _myTasks.indexWhere((t) => t.id.toString() == taskId.toString());
      if (myIdx != -1) {
        final cur = _myTasks[myIdx];
        _myTasks[myIdx] = cur.copyWith(
          status: mappedStatus,
          progress: isDone ? 100 : cur.progress,
        );
      }

      notifyListeners();
      debugPrint(
          '✅ [TaskController] Task #$taskId status updated locally to "$newStatus"');
      return true;
    } catch (e) {
      debugPrint('❌ [TaskController] Failed to update task status: $e');
      return false;
    }
  }

  /// Creates a new task via API, refreshes the task list, and returns the response
  Future<Map<String, dynamic>> createTask({
    required dynamic projectId,
    required String title,
    String? description,
    String status = 'todo',
    String priority = 'medium',
    dynamic assignedTo,
    String? deadline,
    num? estimatedHours,
    List<String>? subtasks,
  }) async {
    debugPrint(
        '🚀 [TaskController] Creating task: "$title" for Project #$projectId');
    try {
      final response = await _service.createTask(
        projectId: projectId,
        title: title,
        description: description,
        status: status,
        priority: priority,
        assignedTo: assignedTo,
        deadline: deadline,
        estimatedHours: estimatedHours,
        subtasks: subtasks,
      );

      // Refresh tasks in background/current tab
      await fetchCurrentTab(isRefresh: true);
      return response;
    } catch (e) {
      debugPrint('❌ [TaskController] Failed to create task: $e');
      rethrow;
    }
  }

  /// Reloads tasks for both All Tasks and My Tasks tabs with visible shimmer loading
  Future<void> reloadAllTasks({bool showLoading = true}) async {
    if (showLoading) {
      if (_tabIndex == 0) {
        _isAllTasksLoading = true;
      } else {
        _isMyTasksLoading = true;
      }
      notifyListeners();
    }

    try {
      if (_tabIndex == 0) {
        await fetchAllTasks(isRefresh: !showLoading);
        await fetchMyTasks(isRefresh: true);
      } else {
        await fetchMyTasks(isRefresh: !showLoading);
        await fetchAllTasks(isRefresh: true);
      }
    } catch (e) {
      debugPrint('❌ [TaskController] Error in reloadAllTasks: $e');
    } finally {
      _isAllTasksLoading = false;
      _isMyTasksLoading = false;
      notifyListeners();
    }
  }

  /// Bulk updates all selected tasks via PUT /tasks/bulk-update
  Future<Map<String, dynamic>> bulkUpdateTasks({
    List<dynamic>? ids,
    String? status,
    String? priority,
  }) async {
    final targetIds = (ids != null && ids.isNotEmpty)
        ? ids.map((id) => id.toString()).toList()
        : _selectedTaskIds.toList();

    if (targetIds.isEmpty) {
      debugPrint(
          '⚠️ [TaskController] bulkUpdateTasks aborted: No tasks selected.');
      return {'success': false, 'message': 'No tasks selected'};
    }

    _isBulkActionLoading = true;
    notifyListeners();

    final selectedIds = Set<String>.from(targetIds);
    debugPrint(
        '⚡ [TaskController] Starting bulkUpdateTasks for ${targetIds.length} tasks: $targetIds (status: $status, priority: $priority)');

    try {
      final response = await _service.bulkUpdateTasks(
        ids: targetIds,
        status: status,
        priority: priority,
      );

      final apiStatus = TaskService.mapStatusToApi(status);
      final apiPriority = TaskService.mapPriorityToApi(priority);
      final isDone = apiStatus == 'completed';

      // Optimistic in-memory update for instant feedback
      for (int i = 0; i < _allTasks.length; i++) {
        if (selectedIds.contains(_allTasks[i].id.toString())) {
          final cur = _allTasks[i];
          _allTasks[i] = cur.copyWith(
            status: apiStatus.isNotEmpty ? apiStatus : cur.status,
            priority: apiPriority.isNotEmpty ? apiPriority : cur.priority,
            progress: isDone ? 100 : cur.progress,
          );
        }
      }

      for (int i = 0; i < _myTasks.length; i++) {
        if (selectedIds.contains(_myTasks[i].id.toString())) {
          final cur = _myTasks[i];
          _myTasks[i] = cur.copyWith(
            status: apiStatus.isNotEmpty ? apiStatus : cur.status,
            priority: apiPriority.isNotEmpty ? apiPriority : cur.priority,
            progress: isDone ? 100 : cur.progress,
          );
        }
      }

      debugPrint(
          '🔄 [TaskController] Applied optimistic update to ${selectedIds.length} tasks in local state');
      _selectedTaskIds.clear();
      _isSelectionMode = false;
      notifyListeners();

      // Full reload from server with shimmer loading indicator
      debugPrint(
          '🔄 [TaskController] Triggering reloadAllTasks() to fetch fresh state...');
      await reloadAllTasks(showLoading: true);
      debugPrint(
          '✅ [TaskController] Bulk update and task list reload completed successfully');
      return response;
    } catch (e) {
      debugPrint('❌ [TaskController] Failed to bulk update tasks: $e');
      _selectedTaskIds.clear();
      _isSelectionMode = false;
      notifyListeners();
      await reloadAllTasks(showLoading: true);
      rethrow;
    } finally {
      _isBulkActionLoading = false;
      notifyListeners();
    }
  }

  /// Bulk deletes all selected tasks via DELETE /tasks/bulk-delete
  Future<Map<String, dynamic>> bulkDeleteTasks({
    List<dynamic>? ids,
  }) async {
    final targetIds = (ids != null && ids.isNotEmpty)
        ? ids.map((id) => id.toString()).toList()
        : _selectedTaskIds.toList();

    if (targetIds.isEmpty) {
      debugPrint(
          '⚠️ [TaskController] bulkDeleteTasks aborted: No tasks selected.');
      return {'success': false, 'message': 'No tasks selected'};
    }

    _isBulkActionLoading = true;
    notifyListeners();

    final idsToDelete = Set<String>.from(targetIds);
    debugPrint(
        '🗑️ [TaskController] Starting bulkDeleteTasks for ${targetIds.length} tasks: $targetIds');

    try {
      final response = await _service.bulkDeleteTasks(
        ids: targetIds,
      );

      // Optimistic local cleanup
      _allTasks.removeWhere((t) => idsToDelete.contains(t.id.toString()));
      _myTasks.removeWhere((t) => idsToDelete.contains(t.id.toString()));

      debugPrint(
          '🔄 [TaskController] Removed ${idsToDelete.length} tasks from local state');
      _selectedTaskIds.clear();
      _isSelectionMode = false;
      notifyListeners();

      // Full reload from server with shimmer loading indicator
      debugPrint(
          '🔄 [TaskController] Triggering reloadAllTasks() after deletion...');
      await reloadAllTasks(showLoading: true);
      debugPrint(
          '✅ [TaskController] Bulk delete and task list reload completed successfully');
      return response;
    } catch (e) {
      debugPrint('❌ [TaskController] Failed to bulk delete tasks: $e');
      // When bulk delete fails (e.g. 404 because tasks were already deleted on server),
      // reload the task list from server to remove stale tasks from UI!
      _selectedTaskIds.clear();
      _isSelectionMode = false;
      notifyListeners();
      await reloadAllTasks(showLoading: true);
      rethrow;
    } finally {
      _isBulkActionLoading = false;
      notifyListeners();
    }
  }
}
