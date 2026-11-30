import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:projectchat/core/error/api_error_handler.dart';
import 'package:projectchat/features/video_call/services/global_call_listener_service.dart';

import 'project_controller.dart';
import '../models/project_details_model.dart';
import '../models/project_member_model.dart';
import '../services/project_service.dart';

/// Controller managing live state, API calls, and business logic for the Project Details screen.
class ProjectDetailsController extends ChangeNotifier {
  final dynamic projectId;
  final ProjectService _service;

  ProjectDetailsController({
    required this.projectId,
    ProjectService? service,
  }) : _service = service ?? const ProjectService();

  ProjectDetailsData? _data;
  bool _isLoading = true;
  bool _isUpdatingProgress = false;
  bool _isAddingMember = false;
  bool _isDeletingProject = false;
  String? _errorMessage;

  ProjectDetailsData? get data => _data;
  ProjectDetailModel? get project => _data?.project;
  ProjectMetricsModel get metrics =>
      _data?.metrics ?? const ProjectMetricsModel();
  List<ProjectMemberModel> get members => _data?.project.members ?? const [];
  List<ProjectTaskDetailModel> get tasks => _data?.project.tasks ?? const [];

  bool get isLoading => _isLoading;
  bool get isUpdatingProgress => _isUpdatingProgress;
  bool get isAddingMember => _isAddingMember;
  bool get isDeletingProject => _isDeletingProject;
  String? get errorMessage => _errorMessage;

  /// Fetches the complete project details: GET /projects/{projectId}
  Future<void> fetchProjectDetails({bool isRefresh = false}) async {
    if (!isRefresh) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final response = await _service.getProjectDetails(projectId);
      if (response.success && response.data != null) {
        final sortedData = response.data!;
        final sortedMembers =
            List<ProjectMemberModel>.from(sortedData.project.members);
        sortedMembers.sort((a, b) {
          final roleComp = a.rolePriority.compareTo(b.rolePriority);
          if (roleComp != 0) return roleComp;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });

        _data = sortedData.copyWith(
          project: sortedData.project.copyWith(members: sortedMembers),
        );
        _errorMessage = null;
      } else {
        _errorMessage = response.message.isNotEmpty
            ? response.message
            : 'Unable to retrieve project details.';
      }
    } catch (e) {
      _errorMessage = ApiErrorHandler.handle(e).message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates project progress: PUT /projects/{projectId}/progress
  Future<Map<String, dynamic>> updateProgress(int progress) async {
    _isUpdatingProgress = true;
    notifyListeners();

    try {
      final res = await _service.updateProjectProgress(projectId, progress);
      int newProgress = progress;
      final resData = res['data'];
      if (resData is Map && resData['progress'] != null) {
        newProgress = int.tryParse(resData['progress'].toString()) ?? progress;
      }

      // Update local state immediately
      if (_data != null) {
        _data = _data!.copyWith(
          project: _data!.project.copyWith(progress: newProgress),
        );
      }

      // Synchronize with global ProjectController
      ProjectController.instance
          .updateLocalProjectProgress(projectId, newProgress);
      unawaited(ProjectController.instance.fetchProjects(isRefresh: true));

      notifyListeners();
      return res;
    } catch (e) {
      rethrow;
    } finally {
      _isUpdatingProgress = false;
      notifyListeners();
    }
  }

  /// Fetches available users to add to this project
  Future<List<ProjectMemberModel>> fetchAvailableUsers() async {
    return await _service.getAllUsers(projectId: projectId);
  }

  /// Adds a single member: POST /projects/{projectId}/members
  Future<String> addMember(dynamic userId, {String role = 'member'}) async {
    _isAddingMember = true;
    notifyListeners();

    try {
      final message =
          await _service.addMemberToProject(projectId, userId, role: role);
      await fetchProjectDetails(isRefresh: true);
      unawaited(GlobalCallListenerService.instance.refreshProjectSubscriptions());
      return message;
    } finally {
      _isAddingMember = false;
      notifyListeners();
    }
  }

  /// Adds multiple selected members
  Future<int> addMembers(List<int> userIds, {String role = 'member'}) async {
    _isAddingMember = true;
    notifyListeners();

    int successCount = 0;
    try {
      for (final id in userIds) {
        try {
          await _service.addMemberToProject(projectId, id, role: role);
          successCount++;
        } catch (_) {}
      }
      await fetchProjectDetails(isRefresh: true);
      unawaited(GlobalCallListenerService.instance.refreshProjectSubscriptions());
      return successCount;
    } finally {
      _isAddingMember = false;
      notifyListeners();
    }
  }

  /// Removes a member from the project: DELETE /projects/{projectId}/members/{userId}
  Future<String> removeMember(dynamic userId) async {
    final message = await _service.removeMemberFromProject(projectId, userId);
    if (_data != null) {
      final updatedMembers = _data!.project.members
          .where((m) => m.id.toString() != userId.toString())
          .toList();
      _data = _data!.copyWith(
        project: _data!.project.copyWith(members: updatedMembers),
      );
      notifyListeners();
    }
    unawaited(GlobalCallListenerService.instance.refreshProjectSubscriptions());
    return message;
  }

  /// Deletes the project: DELETE /projects/{projectId}
  Future<String> deleteProject() async {
    _isDeletingProject = true;
    notifyListeners();

    try {
      final message = await _service.deleteProject(projectId);
      ProjectController.instance.removeProject(projectId);
      unawaited(ProjectController.instance.fetchProjects(isRefresh: true));
      unawaited(GlobalCallListenerService.instance.refreshProjectSubscriptions());
      return message;
    } finally {
      _isDeletingProject = false;
      notifyListeners();
    }
  }
}
