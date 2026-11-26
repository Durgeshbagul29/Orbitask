import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/error_messages.dart';
import '../models/issue_model.dart';
import '../models/issue_details_model.dart';
import '../services/issue_service.dart';
import 'issue_controller.dart';

/// Controller managing state, editing, comments, history, and deletion for Issue Details
class IssueDetailsController extends ChangeNotifier {
  final dynamic issueId;
  final IssueService _service;

  IssueModel? _issue;
  List<IssueComment> _comments = [];
  List<IssueActivityLog> _activityLogs = [];

  bool _isLoading = false;
  bool _isUpdatingStatus = false;
  bool _isUpdatingPriority = false;
  bool _isDeleting = false;
  bool _isSubmittingComment = false;
  bool _isLoadingComments = false;
  bool _isLoadingHistory = false;
  String? _errorMessage;
  bool _isNotFound = false;

  IssueDetailsController({
    required this.issueId,
    IssueService? service,
    IssueModel? initialIssue,
  })  : _service = service ?? const IssueService(),
        _issue = initialIssue,
        _isLoading = initialIssue == null,
        _isLoadingComments = true,
        _isLoadingHistory = true;

  // Getters
  IssueModel? get issue => _issue;
  List<IssueComment> get comments => _comments;
  List<IssueActivityLog> get activityLogs => _activityLogs;

  bool get isLoading => _isLoading;
  bool get isUpdatingStatus => _isUpdatingStatus;
  bool get isUpdatingPriority => _isUpdatingPriority;
  bool get isUpdatingIssue => _isUpdatingStatus || _isUpdatingPriority;
  bool get isDeleting => _isDeleting;
  bool get isSubmittingComment => _isSubmittingComment;
  bool get isLoadingComments => _isLoadingComments;
  bool get isLoadingHistory => _isLoadingHistory;
  String? get errorMessage => _errorMessage;
  bool get isNotFound => _isNotFound;

  /// Fetches complete issue details, comments, and audit history concurrently
  Future<void> fetchIssueDetails({bool isRefresh = false}) async {
    debugPrint(
        '🔄 [IssueDetailsController] Fetching details for Issue #$issueId (isRefresh: $isRefresh)');

    if (!isRefresh && _issue == null) {
      _isLoading = true;
    }
    if (!isRefresh && _comments.isEmpty) {
      _isLoadingComments = true;
    }
    if (!isRefresh && _activityLogs.isEmpty) {
      _isLoadingHistory = true;
    }
    _errorMessage = null;
    _isNotFound = false;
    notifyListeners();

    try {
      // Concurrently fetch issue details, comments, and history in parallel
      final detailsFuture = _service.getIssueDetails(issueId);
      final commentsFuture = _service.getIssueComments(issueId).catchError((e) {
        debugPrint('⚠️ [IssueDetailsController] getIssueComments error: $e');
        return <IssueComment>[];
      });
      final historyFuture = _service.getIssueHistory(issueId).catchError((e) {
        debugPrint('⚠️ [IssueDetailsController] getIssueHistory error: $e');
        return <IssueActivityLog>[];
      });

      final results = await Future.wait([
        detailsFuture,
        commentsFuture,
        historyFuture,
      ]);

      final detailsData = results[0] as IssueDetailsData;
      final commentsList = results[1] as List<IssueComment>;
      final historyList = results[2] as List<IssueActivityLog>;

      _issue = detailsData.issue;

      // Prioritize live comments list from /comments endpoint, fallback to detailsData comments
      if (commentsList.isNotEmpty) {
        _comments = commentsList;
      } else if (detailsData.comments.isNotEmpty) {
        _comments = detailsData.comments;
      } else {
        _comments = [];
      }

      // Prioritize live history list from /history endpoint, fallback to detailsData logs
      if (historyList.isNotEmpty) {
        _activityLogs = historyList;
      } else if (detailsData.activityLogs.isNotEmpty) {
        _activityLogs = detailsData.activityLogs;
      } else {
        _activityLogs = [];
      }

      _isLoading = false;
      _isLoadingComments = false;
      _isLoadingHistory = false;
      _errorMessage = null;
      _isNotFound = false;
      notifyListeners();
    } on AppException catch (e) {
      debugPrint('⚠️ [IssueDetailsController] AppException: ${e.message}');
      _isLoading = false;
      _isLoadingComments = false;
      _isLoadingHistory = false;
      if (e.statusCode == 404 ||
          e.message.toLowerCase().contains('not found')) {
        _isNotFound = true;
        _errorMessage =
            'Issue details not found. It may have been resolved or deleted.';
      } else {
        _errorMessage = e.message;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('⚠️ [IssueDetailsController] Unknown error: $e');
      _isLoading = false;
      _isLoadingComments = false;
      _isLoadingHistory = false;
      _errorMessage = ErrorMessages.unknown;
      notifyListeners();
    }
  }

  /// Fetches comments from GET /issues/{id}/comments
  Future<void> fetchComments() async {
    _isLoadingComments = true;
    notifyListeners();

    try {
      final commentsList = await _service.getIssueComments(issueId);
      _comments = commentsList;
    } catch (e) {
      debugPrint('⚠️ [IssueDetailsController] Could not fetch comments: $e');
    } finally {
      _isLoadingComments = false;
      notifyListeners();
    }
  }

  /// Fetches audit history from GET /issues/{id}/history
  Future<void> fetchHistory() async {
    _isLoadingHistory = true;
    notifyListeners();

    try {
      final historyList = await _service.getIssueHistory(issueId);
      _activityLogs = historyList;
    } catch (e) {
      debugPrint('⚠️ [IssueDetailsController] Could not fetch history: $e');
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  /// Updates status: PUT /issues/{id}
  Future<bool> updateStatus(String newStatus) async {
    if (_isUpdatingStatus) return false;
    _isUpdatingStatus = true;
    notifyListeners();

    try {
      final updated = await _service.updateIssue(
        issueId: issueId,
        status: newStatus,
      );
      _issue = updated;
      _isUpdatingStatus = false;
      notifyListeners();

      // Refresh activity timeline and parent list
      fetchHistory();
      IssueController.instance.fetchIssues(isRefresh: true);
      return true;
    } catch (e) {
      debugPrint('❌ [IssueDetailsController] Error updating status: $e');
      _isUpdatingStatus = false;
      notifyListeners();
      return false;
    }
  }

  /// Updates priority: PUT /issues/{id}
  Future<bool> updatePriority(String newPriority) async {
    if (_isUpdatingPriority) return false;
    _isUpdatingPriority = true;
    notifyListeners();

    try {
      final updated = await _service.updateIssue(
        issueId: issueId,
        priority: newPriority,
      );
      _issue = updated;
      _isUpdatingPriority = false;
      notifyListeners();

      // Refresh activity timeline and parent list
      fetchHistory();
      IssueController.instance.fetchIssues(isRefresh: true);
      return true;
    } catch (e) {
      debugPrint('❌ [IssueDetailsController] Error updating priority: $e');
      _isUpdatingPriority = false;
      notifyListeners();
      return false;
    }
  }

  /// Posts a comment: POST /issues/{id}/comments
  Future<IssueComment?> postComment(String body) async {
    if (body.trim().isEmpty || _isSubmittingComment) return null;

    _isSubmittingComment = true;
    notifyListeners();

    try {
      final comment = await _service.postComment(
        issueId: issueId,
        body: body.trim(),
      );

      _comments.insert(0, comment);
      _isSubmittingComment = false;
      notifyListeners();

      // Refresh audit history
      fetchHistory();
      return comment;
    } catch (e) {
      debugPrint('❌ [IssueDetailsController] Error posting comment: $e');
      _isSubmittingComment = false;
      notifyListeners();
      return null;
    }
  }

  /// Deletes issue: DELETE /issues/{id}
  Future<bool> deleteIssue() async {
    if (_isDeleting) return false;
    _isDeleting = true;
    notifyListeners();

    try {
      final success = await _service.deleteIssue(issueId);
      _isDeleting = false;
      notifyListeners();

      if (success) {
        IssueController.instance.fetchIssues(isRefresh: true);
      }
      return success;
    } catch (e) {
      debugPrint('❌ [IssueDetailsController] Error deleting issue: $e');
      _isDeleting = false;
      notifyListeners();
      return false;
    }
  }
}
