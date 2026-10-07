import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/error_messages.dart';
import '../models/issue_model.dart';
import '../models/issue_details_model.dart';
import '../services/issue_service.dart';

/// Controller managing issues state, live fetching from API, filter management, and search
class IssueController extends ChangeNotifier {
  final IssueService _service;

  static final IssueController instance = IssueController();

  IssueController({IssueService? service})
      : _service = service ?? const IssueService();

  List<IssueModel> _issues = [];
  IssuePipeline _pipeline = const IssuePipeline();
  IssueKpis _kpis = const IssueKpis();

  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;

  // Active filters (Simplified strictly to Quick Filter, Project ID, and Sort By)
  dynamic _selectedProjectId; // null means all projects
  String _selectedQuickFilter =
      ''; // '', 'critical', 'mine', 'triage', 'resolved'
  String _sortOrder = 'desc'; // 'desc' (newest first) or 'asc' (oldest first)
  String _searchQuery = '';

  // Bulk selection states
  final Set<String> _selectedIssueIds = <String>{};
  bool _isSelectionMode = false;
  bool _isBulkActionLoading = false;

  List<IssueModel> get issues => _issues;
  IssuePipeline get pipeline => _pipeline;
  IssueKpis get kpis => _kpis;

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;

  dynamic get selectedProjectId => _selectedProjectId;
  String get selectedQuickFilter => _selectedQuickFilter;
  String get sortOrder => _sortOrder;
  String get searchQuery => _searchQuery;
  bool get isSearching => _searchQuery.trim().isNotEmpty;

  bool get isSelectionMode => _isSelectionMode;
  Set<String> get selectedIssueIds => _selectedIssueIds;
  int get selectedCount => _selectedIssueIds.length;
  bool isIssueSelected(dynamic issueId) =>
      _selectedIssueIds.contains(issueId.toString());
  bool get isBulkActionLoading => _isBulkActionLoading;

  bool get hasActiveFilters =>
      (_selectedProjectId != null &&
          _selectedProjectId.toString().isNotEmpty &&
          _selectedProjectId.toString() != 'all') ||
      (_selectedQuickFilter.isNotEmpty && _selectedQuickFilter != 'all') ||
      _sortOrder != 'desc';

  /// Filtered & sorted issues based on current search query and sort order
  List<IssueModel> get filteredIssues {
    List<IssueModel> list = _issues;

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase().trim();
      list = list.where((issue) {
        final matchesTitle = issue.title.toLowerCase().contains(q);
        final matchesDesc = issue.description.toLowerCase().contains(q);
        final matchesProject =
            (issue.project?.name ?? '').toLowerCase().contains(q);
        final matchesAssignee =
            (issue.assignee?.name ?? '').toLowerCase().contains(q);
        final matchesReporter =
            (issue.reporter?.name ?? '').toLowerCase().contains(q);
        return matchesTitle ||
            matchesDesc ||
            matchesProject ||
            matchesAssignee ||
            matchesReporter;
      }).toList();
    } else {
      list = List.from(list);
    }

    // Apply sorting: ascending (oldest first) vs descending (newest first)
    list.sort((a, b) {
      final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      if (_sortOrder == 'asc') {
        return aDate.compareTo(bDate);
      } else {
        return bDate.compareTo(aDate);
      }
    });

    return list;
  }

  /// Sets the client-side search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Clears the search query
  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  /// Sets quick filter ('', 'critical', 'mine', 'triage', 'resolved')
  void setQuickFilter(String filter) {
    final clean = (filter == 'all') ? '' : filter.trim().toLowerCase();
    if (_selectedQuickFilter != clean) {
      _selectedQuickFilter = clean;
      notifyListeners();
      fetchIssues();
    }
  }

  /// Sets project filter (null, '' or 'all' for all projects)
  void setProjectFilter(dynamic projectId) {
    dynamic cleanId = projectId;
    if (cleanId == 'all' || cleanId == '' || cleanId == 0) {
      cleanId = null;
    }
    if (_selectedProjectId?.toString() != cleanId?.toString()) {
      _selectedProjectId = cleanId;
      notifyListeners();
      fetchIssues();
    }
  }

  /// Sets sort order ('desc' or 'asc')
  void setSortOrder(String order) {
    final clean = order.toLowerCase().trim() == 'asc' ? 'asc' : 'desc';
    if (_sortOrder != clean) {
      _sortOrder = clean;
      notifyListeners();
    }
  }

  /// Clears all filters and resets search and sort
  void clearAllFilters() {
    _selectedProjectId = null;
    _selectedQuickFilter = '';
    _sortOrder = 'desc';
    _searchQuery = '';
    exitSelectionMode();
    notifyListeners();
    fetchIssues();
  }

  /// Multi-select Mode Helpers
  void enterSelectionMode([dynamic initialIssueId]) {
    _isSelectionMode = true;
    if (initialIssueId != null) {
      _selectedIssueIds.add(initialIssueId.toString());
    }
    notifyListeners();
  }

  void exitSelectionMode() {
    if (_isSelectionMode || _selectedIssueIds.isNotEmpty) {
      _isSelectionMode = false;
      _selectedIssueIds.clear();
      notifyListeners();
    }
  }

  void toggleIssueSelection(dynamic issueId) {
    final key = issueId.toString();
    if (_selectedIssueIds.contains(key)) {
      _selectedIssueIds.remove(key);
      if (_selectedIssueIds.isEmpty) {
        _isSelectionMode = false;
      }
    } else {
      _isSelectionMode = true;
      _selectedIssueIds.add(key);
    }
    notifyListeners();
  }

  void selectAllVisibleIssues() {
    final currentList = filteredIssues;
    for (final issue in currentList) {
      _selectedIssueIds.add(issue.id.toString());
    }
    _isSelectionMode = true;
    notifyListeners();
  }

  void toggleSelectAll() {
    final currentList = filteredIssues;
    if (currentList.isEmpty) return;
    final allSelected = currentList
        .every((issue) => _selectedIssueIds.contains(issue.id.toString()));
    if (allSelected) {
      _selectedIssueIds.clear();
      _isSelectionMode = false;
    } else {
      _isSelectionMode = true;
      for (final issue in currentList) {
        _selectedIssueIds.add(issue.id.toString());
      }
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedIssueIds.clear();
    notifyListeners();
  }

  /// Fetches issues from the API
  Future<void> fetchIssues({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
      _errorMessage = null;
    }
    notifyListeners();

    try {
      final responseData = await _service.getIssues(
        projectId: _selectedProjectId,
        quickFilter: _selectedQuickFilter,
      );

      _issues = responseData.issues;
      _pipeline = responseData.pipeline;
      _kpis = responseData.kpis;
      _errorMessage = null;
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = ErrorMessages.unknown;
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// Fetches details for a single issue from GET /issues/{issueId}
  Future<IssueDetailsData> fetchIssueDetails(dynamic issueId) async {
    return await _service.getIssueDetails(issueId);
  }

  /// Reports a new issue to the backend and reloads
  Future<Map<String, dynamic>> reportIssue({
    required dynamic projectId,
    required String title,
    String description = '',
    String status = 'open',
    String priority = 'medium',
    dynamic assignedTo,
    String? stepsToReproduce,
    String? environment,
    List<dynamic>? labels,
  }) async {
    try {
      final result = await _service.reportIssue(
        projectId: projectId,
        title: title,
        description: description,
        status: status,
        priority: priority,
        assignedTo: assignedTo,
        stepsToReproduce: stepsToReproduce,
        environment: environment,
        labels: labels,
      );

      final created = result['issue'] as IssueModel;
      _issues.insert(0, created);
      notifyListeners();

      fetchIssues(isRefresh: true);
      return {'success': true, 'message': result['message']};
    } on AppException catch (e) {
      debugPrint('❌ [IssueController] Error creating issue: ${e.message}');
      return {'success': false, 'message': e.message};
    } catch (e) {
      debugPrint('❌ [IssueController] Error creating issue: $e');
      return {'success': false, 'message': 'Failed to report issue'};
    }
  }

  /// Posts a comment on an issue and returns the new comment
  Future<IssueComment?> postComment({
    required dynamic issueId,
    required String body,
  }) async {
    try {
      final comment = await _service.postComment(
        issueId: issueId,
        body: body,
      );
      return comment;
    } catch (e) {
      debugPrint('❌ [IssueController] Error posting comment: $e');
      return null;
    }
  }

  /// Bulk updates issues via PUT /issues/bulk-update
  Future<Map<String, dynamic>> bulkUpdateIssues({
    List<dynamic>? ids,
    String? status,
    String? priority,
  }) async {
    final targetIds = (ids != null && ids.isNotEmpty)
        ? ids.map((id) => id.toString()).toList()
        : _selectedIssueIds.toList();

    if (targetIds.isEmpty) {
      debugPrint(
          '⚠️ [IssueController] bulkUpdateIssues aborted: No issues selected.');
      return {'success': false, 'message': 'No issues selected'};
    }

    _isBulkActionLoading = true;
    notifyListeners();

    final selectedIds = Set<String>.from(targetIds);
    debugPrint(
        '⚡ [IssueController] Starting bulkUpdateIssues for ${targetIds.length} issues: $targetIds (status: $status, priority: $priority)');

    try {
      final response = await _service.bulkUpdateIssues(
        ids: targetIds,
        status: status,
        priority: priority,
      );

      final apiStatus = IssueService.mapStatusToApi(status);
      final apiPriority = IssueService.mapPriorityToApi(priority);

      // Optimistic in-memory update for instant feedback
      for (int i = 0; i < _issues.length; i++) {
        if (selectedIds.contains(_issues[i].id.toString())) {
          final cur = _issues[i];
          _issues[i] = cur.copyWith(
            status: apiStatus.isNotEmpty ? apiStatus : cur.status,
            priority: apiPriority.isNotEmpty ? apiPriority : cur.priority,
          );
        }
      }

      _selectedIssueIds.clear();
      _isSelectionMode = false;
      notifyListeners();

      // Refresh from server
      await fetchIssues(isRefresh: true);
      return response;
    } catch (e) {
      debugPrint('❌ [IssueController] Failed to bulk update issues: $e');
      _selectedIssueIds.clear();
      _isSelectionMode = false;
      notifyListeners();
      await fetchIssues(isRefresh: true);
      rethrow;
    } finally {
      _isBulkActionLoading = false;
      notifyListeners();
    }
  }

  /// Bulk deletes issues via DELETE /issues/bulk-delete
  Future<Map<String, dynamic>> bulkDeleteIssues({
    List<dynamic>? ids,
  }) async {
    final targetIds = (ids != null && ids.isNotEmpty)
        ? ids.map((id) => id.toString()).toList()
        : _selectedIssueIds.toList();

    if (targetIds.isEmpty) {
      debugPrint(
          '⚠️ [IssueController] bulkDeleteIssues aborted: No issues selected.');
      return {'success': false, 'message': 'No issues selected'};
    }

    _isBulkActionLoading = true;
    notifyListeners();

    final idsToDelete = Set<String>.from(targetIds);
    debugPrint(
        '🗑️ [IssueController] Starting bulkDeleteIssues for ${targetIds.length} issues: $targetIds');

    try {
      final response = await _service.bulkDeleteIssues(
        ids: targetIds,
      );

      // Optimistic local cleanup
      _issues.removeWhere((i) => idsToDelete.contains(i.id.toString()));

      _selectedIssueIds.clear();
      _isSelectionMode = false;
      notifyListeners();

      // Refresh from server
      await fetchIssues(isRefresh: true);
      return response;
    } catch (e) {
      debugPrint('❌ [IssueController] Failed to bulk delete issues: $e');
      _selectedIssueIds.clear();
      _isSelectionMode = false;
      notifyListeners();
      await fetchIssues(isRefresh: true);
      rethrow;
    } finally {
      _isBulkActionLoading = false;
      notifyListeners();
    }
  }
}
