import 'package:flutter/foundation.dart';
import 'package:projectchat/features/task/models/task_details_model.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/error_messages.dart';
import '../services/task_service.dart';
import 'task_controller.dart';

/// Controller managing state, editing, time logging, status changes, and deletion for Task Details
class TaskDetailsController extends ChangeNotifier {
  final dynamic taskId;
  final TaskService _service;

  TaskDetailsData? _data;
  bool _isLoading = false;
  bool _isUpdatingTask = false;
  bool _isUpdatingStatus = false;
  bool _isLoggingTime = false;
  bool _isDeleting = false;
  bool _isSubmittingComment = false;
  bool _isAddingSubtask = false;
  final Set<String> _loadingSubtaskIds = <String>{};
  String? _errorMessage;
  bool _isNotFound = false;

  // Comments state
  List<TaskCommentItem> _comments = [];
  bool _isLoadingComments = false;
  String? _commentsError;

  TaskDetailsController({
    required this.taskId,
    TaskService? service,
  })  : _service = service ?? const TaskService(),
        _isLoading = true,
        _isLoadingComments = true;

  TaskDetailsData? get data => _data;
  TaskDetailsItem? get task => _data?.task;
  List<TaskLinkedIssueItem> get linkedIssues => _data?.linkedIssues ?? const [];
  List<TaskActivityLogItem> get activityLogs => _data?.activityLogs ?? const [];
  bool get isLoading => _isLoading;
  bool get isUpdatingTask => _isUpdatingTask;
  bool get isUpdatingStatus => _isUpdatingStatus;
  bool get isLoggingTime => _isLoggingTime;
  bool get isDeleting => _isDeleting;
  bool get isSubmittingComment => _isSubmittingComment;
  bool get isAddingSubtask => _isAddingSubtask;
  Set<String> get loadingSubtaskIds => _loadingSubtaskIds;
  bool isSubtaskLoading(dynamic id) =>
      _loadingSubtaskIds.contains(id.toString());
  String? get errorMessage => _errorMessage;
  bool get isNotFound => _isNotFound;

  // Comments getters
  List<TaskCommentItem> get comments =>
      _comments.isNotEmpty ? _comments : (_data?.task.comments ?? const []);
  bool get isLoadingComments => _isLoadingComments;
  String? get commentsError => _commentsError;

  /// Fetches complete task details from GET /tasks/{id} and comments from GET /tasks/{id}/comments concurrently
  Future<void> fetchTaskDetails({bool isRefresh = false}) async {
    debugPrint(
        '🔄 [TaskDetailsController] Fetching details for Task #$taskId (isRefresh: $isRefresh)');

    if (!isRefresh) {
      _isLoading = true;
      if (_comments.isEmpty) _isLoadingComments = true;
      _errorMessage = null;
      _isNotFound = false;
      notifyListeners();
    }

    try {
      // Concurrently fetch task details and dedicated comments endpoint in parallel
      final detailsFuture = _service.getTaskDetails(taskId);
      final commentsFuture = _service.getTaskComments(taskId).catchError((e) {
        debugPrint('⚠️ [TaskDetailsController] getTaskComments error: $e');
        return <TaskCommentItem>[];
      });

      final results = await Future.wait([detailsFuture, commentsFuture]);
      final result = results[0] as TaskDetailsData;
      final commentsList = results[1] as List<TaskCommentItem>;

      _data = result;
      if (commentsList.isNotEmpty) {
        _comments = commentsList;
      } else if (result.task.comments.isNotEmpty) {
        _comments = List<TaskCommentItem>.from(result.task.comments);
      } else {
        _comments = [];
      }
      _commentsError = null;
      _errorMessage = null;
      _isNotFound = false;
      debugPrint(
          '✅ [TaskDetailsController] Task details loaded successfully for "${result.task.title}" with ${_comments.length} comments');
    } on AppException catch (e) {
      if (e is NotFoundException ||
          e.statusCode == 404 ||
          e.message.toLowerCase().contains('not found')) {
        _isNotFound = true;
        _errorMessage =
            'Task details not found. This task may have been removed or does not exist.';
      } else {
        _errorMessage = e.message;
      }
      debugPrint('❌ [TaskDetailsController] AppException: ${e.message}');
    } catch (e) {
      _errorMessage = ErrorMessages.serverError;
      debugPrint('❌ [TaskDetailsController] Unexpected error: $e');
    } finally {
      _isLoading = false;
      _isLoadingComments = false;
      notifyListeners();
    }
  }

  /// Fetches all comments for the task via GET /tasks/{taskId}/comments
  Future<void> fetchComments({bool isRefresh = false}) async {
    debugPrint(
        '💬 [TaskDetailsController] Fetching comments for Task #$taskId (isRefresh: $isRefresh)');

    if (!isRefresh && _comments.isEmpty) {
      _isLoadingComments = true;
      _commentsError = null;
      notifyListeners();
    }

    try {
      final commentsList = await _service.getTaskComments(taskId);
      _comments = commentsList;
      _commentsError = null;
      if (_data != null) {
        _data = _data!.copyWith(
          task: _data!.task.copyWith(comments: commentsList),
        );
      }
      debugPrint(
          '✅ [TaskDetailsController] Fetched ${commentsList.length} comments');
    } on AppException catch (e) {
      _commentsError = e.message;
      debugPrint(
          '❌ [TaskDetailsController] Error fetching comments: ${e.message}');
    } catch (e) {
      _commentsError = ErrorMessages.serverError;
      debugPrint(
          '❌ [TaskDetailsController] Unexpected error fetching comments: $e');
    } finally {
      _isLoadingComments = false;
      notifyListeners();
    }
  }

  /// Updates task details via PUT /tasks/{id}
  /// Payload: { "title": "...", "priority": "...", "estimated_hours": 10 }
  Future<bool> updateTask({
    required String title,
    required String priority,
    double? estimatedHours,
  }) async {
    if (_data == null) return false;

    _isUpdatingTask = true;
    notifyListeners();

    try {
      final responseMap = await _service.updateTask(
        taskId: taskId,
        title: title,
        priority: priority,
        estimatedHours: estimatedHours,
      );

      // Check if data returned a task object
      if (responseMap.containsKey('data') &&
          responseMap['data'] is Map<String, dynamic>) {
        final dataMap = responseMap['data'] as Map<String, dynamic>;
        final updatedTitle = dataMap['title']?.toString() ?? title;
        final updatedPriority = dataMap['priority']?.toString() ?? priority;
        final updatedEst = dataMap['estimated_hours'] != null
            ? double.tryParse(dataMap['estimated_hours'].toString())
            : estimatedHours;

        _data = _data!.copyWith(
          task: _data!.task.copyWith(
            title: updatedTitle,
            priority: updatedPriority,
            estimatedHours: updatedEst,
          ),
        );
      } else {
        _data = _data!.copyWith(
          task: _data!.task.copyWith(
            title: title.trim(),
            priority: priority.toLowerCase().trim(),
            estimatedHours: estimatedHours,
          ),
        );
      }

      notifyListeners();
      // Invalidate tasks list in TaskController so list reflects updated task
      TaskController.instance.fetchCurrentTab(isRefresh: true);
      return true;
    } catch (e) {
      debugPrint('❌ [TaskDetailsController] Error in updateTask: $e');
      return false;
    } finally {
      _isUpdatingTask = false;
      notifyListeners();
    }
  }

  /// Updates status of the task via PUT /tasks/{id}/status
  /// Payload: { "status": "completed", "position": 1 }
  Future<bool> updateStatus(String newStatus) async {
    if (_data == null) return false;
    debugPrint(
        '🚀 [TaskDetailsController] Updating status for Task #$taskId to "$newStatus"');

    final previousStatus = _data!.task.status;
    final mappedStatus = TaskService.mapStatusToApi(newStatus);
    final position = _data!.task.position;

    _isUpdatingStatus = true;

    // Optimistic UI update
    _data = _data!.copyWith(
      task: _data!.task.copyWith(
        status: mappedStatus,
        completedAt: newStatus.toLowerCase() == 'completed'
            ? DateTime.now().toIso8601String()
            : null,
      ),
    );
    notifyListeners();

    try {
      await _service.updateTaskStatus(
        taskId: taskId,
        status: mappedStatus,
        position: position,
      );
      debugPrint(
          '✅ [TaskDetailsController] Status updated successfully to "$mappedStatus"');

      // Refresh tasks list in TaskController
      TaskController.instance.fetchCurrentTab(isRefresh: true);
      _syncTaskDetailsSilently();
      return true;
    } catch (e) {
      debugPrint('❌ [TaskDetailsController] Failed to update status: $e');
      // Revert optimistic update
      _data = _data!.copyWith(
        task: _data!.task.copyWith(status: previousStatus),
      );
      return false;
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }

  /// Logs time spent on task via POST /tasks/{id}/time
  /// Payload: { "hours": 2.5 }
  Future<bool> logTime(double hours) async {
    if (_data == null || hours <= 0) return false;

    _isLoggingTime = true;
    notifyListeners();

    try {
      final responseMap = await _service.logTaskTime(
        taskId: taskId,
        hours: hours,
      );

      // Extract new logged hours from API response if present
      if (responseMap.containsKey('data') &&
          responseMap['data'] is Map<String, dynamic>) {
        final dataMap = responseMap['data'] as Map<String, dynamic>;
        final newLogged =
            double.tryParse(dataMap['logged_hours']?.toString() ?? '');
        if (newLogged != null) {
          _data = _data!.copyWith(
            task: _data!.task.copyWith(loggedHours: newLogged),
          );
        } else {
          _data = _data!.copyWith(
            task: _data!.task
                .copyWith(loggedHours: _data!.task.loggedHours + hours),
          );
        }
      } else {
        _data = _data!.copyWith(
          task: _data!.task
              .copyWith(loggedHours: _data!.task.loggedHours + hours),
        );
      }

      notifyListeners();
      TaskController.instance.fetchCurrentTab(isRefresh: true);
      _syncTaskDetailsSilently();
      return true;
    } catch (e) {
      debugPrint('❌ [TaskDetailsController] Failed to log time: $e');
      return false;
    } finally {
      _isLoggingTime = false;
      notifyListeners();
    }
  }

  /// Deletes task via DELETE /tasks/{id}
  Future<bool> deleteTask() async {
    _isDeleting = true;
    notifyListeners();

    try {
      await _service.deleteTask(taskId);
      debugPrint(
          '✅ [TaskDetailsController] Task #$taskId deleted from backend');

      // Invalidate list in TaskController
      TaskController.instance.fetchCurrentTab(isRefresh: true);
      return true;
    } catch (e) {
      debugPrint('❌ [TaskDetailsController] Failed to delete task: $e');
      return false;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  /// Adds a new subtask via POST /tasks/{taskId}/subtasks
  Future<bool> addSubtask(String title) async {
    if (title.trim().isEmpty || _data == null) return false;

    _isAddingSubtask = true;
    notifyListeners();

    try {
      final newSubtask = await _service.addSubtask(taskId, title.trim());
      final updatedSubtasks = List<TaskSubtaskItem>.from(_data!.task.subtasks)
        ..add(newSubtask);

      _data = _data!.copyWith(
        task: _data!.task.copyWith(subtasks: updatedSubtasks),
      );
      debugPrint(
          '✅ [TaskDetailsController] Subtask "${newSubtask.title}" added to Task #$taskId');
      TaskController.instance.fetchCurrentTab(isRefresh: true);
      _syncTaskDetailsSilently();
      return true;
    } catch (e) {
      debugPrint('❌ [TaskDetailsController] Failed to add subtask: $e');
      return false;
    } finally {
      _isAddingSubtask = false;
      notifyListeners();
    }
  }

  /// Updates subtask title via PUT /subtasks/{subtaskId}
  Future<bool> updateSubtaskTitle(dynamic subtaskId, String title) async {
    if (title.trim().isEmpty || _data == null) return false;

    _loadingSubtaskIds.add(subtaskId.toString());
    notifyListeners();

    try {
      final updatedSubtask =
          await _service.updateSubtask(subtaskId, title: title.trim());
      final subtasks = List<TaskSubtaskItem>.from(_data!.task.subtasks);
      final index =
          subtasks.indexWhere((s) => s.id.toString() == subtaskId.toString());
      if (index != -1) {
        subtasks[index] = updatedSubtask;
        _data = _data!.copyWith(
          task: _data!.task.copyWith(subtasks: subtasks),
        );
      }
      debugPrint(
          '✅ [TaskDetailsController] Subtask #$subtaskId title updated to "$title"');
      return true;
    } catch (e) {
      debugPrint(
          '❌ [TaskDetailsController] Failed to update subtask #$subtaskId title: $e');
      return false;
    } finally {
      _loadingSubtaskIds.remove(subtaskId.toString());
      notifyListeners();
    }
  }

  /// Deletes a subtask via DELETE /subtasks/{subtaskId}
  Future<bool> deleteSubtask(dynamic subtaskId) async {
    if (_data == null) return false;

    _loadingSubtaskIds.add(subtaskId.toString());
    notifyListeners();

    try {
      await _service.deleteSubtask(subtaskId);
      final subtasks = List<TaskSubtaskItem>.from(_data!.task.subtasks)
        ..removeWhere((s) => s.id.toString() == subtaskId.toString());

      _data = _data!.copyWith(
        task: _data!.task.copyWith(subtasks: subtasks),
      );
      debugPrint('✅ [TaskDetailsController] Subtask #$subtaskId deleted');
      TaskController.instance.fetchCurrentTab(isRefresh: true);
      return true;
    } catch (e) {
      debugPrint(
          '❌ [TaskDetailsController] Failed to delete subtask #$subtaskId: $e');
      return false;
    } finally {
      _loadingSubtaskIds.remove(subtaskId.toString());
      notifyListeners();
    }
  }

  /// Toggles subtask completion status via PUT /subtasks/{subtaskId}
  Future<bool> toggleSubtask(dynamic subtaskId) async {
    if (_data == null) return false;

    final subtasks = List<TaskSubtaskItem>.from(_data!.task.subtasks);
    final index =
        subtasks.indexWhere((s) => s.id.toString() == subtaskId.toString());
    if (index == -1) return false;

    final currentSubtask = subtasks[index];
    final newIsCompleted = !currentSubtask.isCompleted;

    // Track loading & optimistic UI update
    _loadingSubtaskIds.add(subtaskId.toString());
    subtasks[index] = currentSubtask.copyWith(isCompleted: newIsCompleted);
    _data = _data!.copyWith(
      task: _data!.task.copyWith(subtasks: subtasks),
    );
    notifyListeners();

    try {
      await _service.toggleSubtask(subtaskId, newIsCompleted);
      debugPrint(
          '✅ [TaskDetailsController] Subtask #$subtaskId toggled to $newIsCompleted');
      TaskController.instance.fetchCurrentTab(isRefresh: true);
      _syncTaskDetailsSilently();
      return true;
    } catch (e) {
      debugPrint(
          '❌ [TaskDetailsController] Failed to toggle subtask #$subtaskId: $e');
      // Revert optimistic update
      subtasks[index] = currentSubtask;
      _data = _data!.copyWith(
        task: _data!.task.copyWith(subtasks: subtasks),
      );
      notifyListeners();
      return false;
    } finally {
      _loadingSubtaskIds.remove(subtaskId.toString());
      notifyListeners();
    }
  }

  /// Posts a comment to the task via POST /tasks/{id}/comments
  Future<Map<String, dynamic>> addComment(String body) async {
    final text = body.trim();
    if (text.isEmpty) {
      return {'success': false, 'message': 'Comment cannot be empty'};
    }

    if (_isSubmittingComment) {
      return {
        'success': false,
        'message': 'Please wait, comment submission in progress'
      };
    }

    _isSubmittingComment = true;
    notifyListeners();

    try {
      final responseMap = await _service.postTaskComment(
        taskId: taskId,
        body: text,
      );

      TaskCommentItem? newComment;
      final rawData = responseMap['data'];
      if (rawData is Map<String, dynamic>) {
        newComment = TaskCommentItem.fromJson(rawData);
      }

      if (newComment != null) {
        _comments.insert(0, newComment);

        // Optimistically create and prepend activity log item
        final newLog = TaskActivityLogItem(
          id: 'activity_comment_${newComment.id ?? DateTime.now().millisecondsSinceEpoch}',
          userId: newComment.userId,
          projectId: _data?.task.projectId,
          action: 'commented_task',
          subjectType: 'App\\Models\\Task',
          subjectId: taskId,
          description:
              'Added a comment: "${text.length > 50 ? '${text.substring(0, 50)}...' : text}"',
          createdAt: newComment.createdAt ?? DateTime.now().toIso8601String(),
          user: newComment.user,
        );

        if (_data != null) {
          final updatedComments =
              List<TaskCommentItem>.from(_data!.task.comments)
                ..insert(0, newComment);
          final updatedLogs =
              List<TaskActivityLogItem>.from(_data!.activityLogs)
                ..insert(0, newLog);
          _data = _data!.copyWith(
            task: _data!.task.copyWith(comments: updatedComments),
            activityLogs: updatedLogs,
          );
        }
        notifyListeners();

        // Silently sync activity logs from backend to match exact server logs
        _syncTaskDetailsSilently();
      } else {
        // Fallback: refresh comments and activity logs
        await Future.wait([
          fetchComments(isRefresh: true),
          _syncTaskDetailsSilently(),
        ]);
      }

      final successMsg =
          responseMap['message']?.toString() ?? 'Comment posted successfully';
      debugPrint('✅ [TaskDetailsController] Comment added: $successMsg');
      return {
        'success': true,
        'message': successMsg,
        'comment': newComment,
      };
    } on AppException catch (e) {
      debugPrint(
          '❌ [TaskDetailsController] Failed to add comment: ${e.message}');
      return {'success': false, 'message': e.message};
    } catch (e) {
      debugPrint(
          '❌ [TaskDetailsController] Unexpected error adding comment: $e');
      return {'success': false, 'message': ErrorMessages.serverError};
    } finally {
      _isSubmittingComment = false;
      notifyListeners();
    }
  }

  /// Silently synchronizes task details and activity logs from the backend without showing full-screen loading
  Future<void> _syncTaskDetailsSilently() async {
    try {
      final fresh = await _service.getTaskDetails(taskId);
      if (_data != null) {
        _data = _data!.copyWith(
          activityLogs: fresh.activityLogs,
          task: _data!.task.copyWith(
            comments: _comments.isNotEmpty ? _comments : fresh.task.comments,
          ),
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('ℹ️ [TaskDetailsController] Silent activity logs sync: $e');
    }
  }
}
