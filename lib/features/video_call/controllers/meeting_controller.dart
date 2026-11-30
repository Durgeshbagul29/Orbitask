import 'package:flutter/foundation.dart';
import 'package:projectchat/core/error/api_error_handler.dart';

import '../models/meeting_model.dart';
import '../models/video_call_model.dart';
import '../services/video_call_api_service.dart';

/// Manages project-level video meetings: active, upcoming, history, instant start, and scheduling.
class MeetingController extends ChangeNotifier {
  final dynamic projectId;
  final VideoCallApiService _api;

  MeetingController({
    required this.projectId,
    VideoCallApiService? api,
  }) : _api = api ?? const VideoCallApiService();

  bool _disposed = false;
  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<MeetingModel> _activeMeetings = [];
  List<MeetingModel> _upcomingMeetings = [];
  List<MeetingModel> _historyMeetings = [];

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<MeetingModel> get activeMeetings => _activeMeetings;
  List<MeetingModel> get upcomingMeetings => _upcomingMeetings;
  List<MeetingModel> get historyMeetings => _historyMeetings;
  bool get isEmpty =>
      _activeMeetings.isEmpty &&
      _upcomingMeetings.isEmpty &&
      _historyMeetings.isEmpty;

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  /// Fetches active, upcoming, and past meetings for the project.
  Future<void> fetchMeetings({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
    } else if (isEmpty) {
      _isLoading = true;
    }
    _errorMessage = null;
    _safeNotify();

    try {
      final result = await _api.listProjectCalls(projectId);
      _activeMeetings = result.active;
      _upcomingMeetings = result.upcoming;
      _historyMeetings = result.history;
      _errorMessage = null;
    } catch (e) {
      final err = ApiErrorHandler.handle(e);
      _errorMessage = err.message;
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      _safeNotify();
    }
  }

  /// Starts an instant meeting and returns the session with LiveKit credentials.
  Future<VideoCallSessionModel> startInstantMeeting({
    required String title,
  }) async {
    if (_isSubmitting) {
      throw Exception('A meeting request is already in progress.');
    }
    _isSubmitting = true;
    _safeNotify();

    try {
      final session = await _api.startInstantCall(
        projectId: projectId,
        title: title,
      );
      // Refresh list in background
      fetchMeetings(isRefresh: true);
      return session;
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  /// Schedules a future meeting and refreshes the list.
  Future<MeetingModel> scheduleMeeting({
    required String title,
    required String scheduledAt,
    required int durationMinutes,
    String? description,
    bool createCalendarEvent = true,
  }) async {
    if (_isSubmitting) {
      throw Exception('A meeting request is already in progress.');
    }
    _isSubmitting = true;
    _safeNotify();

    try {
      final meeting = await _api.scheduleMeeting(
        projectId: projectId,
        title: title,
        scheduledAt: scheduledAt,
        durationMinutes: durationMinutes,
        description: description,
        createCalendarEvent: createCalendarEvent,
      );
      await fetchMeetings(isRefresh: true);
      return meeting;
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
