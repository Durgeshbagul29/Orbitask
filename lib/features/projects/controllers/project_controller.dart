import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/error_messages.dart';
import '../models/project_model.dart';
import '../services/project_service.dart';

/// Controller managing projects state, live fetching, search filtering, and error handling
class ProjectController extends ChangeNotifier {
  final ProjectService _service;

  static final ProjectController instance = ProjectController();

  ProjectController({ProjectService? service})
      : _service = service ?? const ProjectService();

  List<ProjectModel> _projects = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedStatus = '';

  List<ProjectModel> get projects => _projects;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedStatus => _selectedStatus;

  /// Filtered projects based on current search query
  List<ProjectModel> get filteredProjects {
    if (_searchQuery.trim().isEmpty) return _projects;
    final q = _searchQuery.toLowerCase().trim();
    return _projects.where((p) {
      final matchesName = p.name.toLowerCase().contains(q);
      final matchesDesc = p.description.toLowerCase().contains(q);
      final matchesRole = p.role.toLowerCase().contains(q);
      return matchesName || matchesDesc || matchesRole;
    }).toList();
  }

  /// Sets the search filter query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Updates status filter ('planning', 'active', 'in_progress', 'testing', 'delayed', 'on_hold', 'completed', or '' for all)
  void setStatusFilter(String status) {
    final clean = (status == 'all') ? '' : status.trim();
    if (_selectedStatus != clean) {
      _selectedStatus = clean;
      _projects = [];
      fetchProjects();
    }
  }

  /// Fetches live projects from GET /projects?status=<status> (or GET /projects if blank)
  Future<void> fetchProjects({bool isRefresh = false}) async {
    if (!isRefresh) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final statusParam =
          _selectedStatus.trim().isEmpty ? null : _selectedStatus.trim();
      final result = await _service.getProjects(status: statusParam);
      _projects = result;
      _errorMessage = null;
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = ErrorMessages.serverError;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Immediately removes a project from the in-memory list
  void removeProject(dynamic projectId) {
    _projects.removeWhere((p) => p.id.toString() == projectId.toString());
    notifyListeners();
  }

  /// Deletes a project via API: DELETE /projects/{projectId}
  /// Available only for Admin users.
  /// Removes project from local list on success and notifies listeners.
  Future<String> deleteProject(dynamic projectId) async {
    final message = await _service.deleteProject(projectId);
    removeProject(projectId);
    return message;
  }

  /// Updates progress for a specific project locally
  void updateLocalProjectProgress(dynamic projectId, int progress) {
    final index =
        _projects.indexWhere((p) => p.id.toString() == projectId.toString());
    if (index != -1) {
      _projects[index] = _projects[index].copyWith(progress: progress);
      notifyListeners();
    }
  }

  /// Updates project progress via API: PUT /projects/{projectId}/progress
  /// Synchronizes local state and returns the server response map.
  Future<Map<String, dynamic>> updateProjectProgress(
    dynamic projectId,
    int progress,
  ) async {
    final responseMap =
        await _service.updateProjectProgress(projectId, progress);
    final data = responseMap['data'];
    int newProgress = progress;
    if (data is Map && data['progress'] != null) {
      newProgress = int.tryParse(data['progress'].toString()) ?? progress;
    }
    updateLocalProjectProgress(projectId, newProgress);
    return responseMap;
  }
}
