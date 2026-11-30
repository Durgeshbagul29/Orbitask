import 'package:flutter/foundation.dart';
import 'package:projectchat/features/project/models/project_model.dart';
import 'package:projectchat/features/project/services/project_service.dart';
import '../models/calendar_event_model.dart';
import '../services/calendar_service.dart';

/// Controller managing Calendar state, month navigation, filtering, creation, and deletion.
class CalendarController extends ChangeNotifier {
  final CalendarService _calendarService;
  final ProjectService _projectService;

  CalendarController({
    CalendarService? calendarService,
    ProjectService? projectService,
    dynamic initialProjectId,
    DateTime? initialDate,
  })  : _calendarService = calendarService ?? const CalendarService(),
        _projectService = projectService ?? const ProjectService(),
        _selectedProjectId = initialProjectId ?? 'all' {
    final now = initialDate ?? DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  // State
  List<CalendarEventModel> _monthEvents = [];
  List<CalendarEventModel> _upcomingEvents = [];
  List<ProjectModel> _projects = [];

  late DateTime _selectedMonth;
  late DateTime _selectedDate;
  dynamic _selectedProjectId = 'all';
  String _selectedType =
      'all'; // 'all', 'task', 'meeting', 'release', 'milestone', 'other'

  bool _isLoading = false;
  bool _isMonthLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  // Getters
  List<CalendarEventModel> get monthEvents => _monthEvents;
  List<CalendarEventModel> get upcomingEvents => _upcomingEvents;
  List<ProjectModel> get projects => _projects;

  DateTime get selectedMonth => _selectedMonth;
  DateTime get selectedDate => _selectedDate;
  dynamic get selectedProjectId => _selectedProjectId;
  String get selectedType => _selectedType;

  bool get isLoading => _isLoading;
  bool get isMonthLoading => _isMonthLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  /// Returns currently selected project model if one is active
  ProjectModel? get selectedProjectModel {
    if (_selectedProjectId == null || _selectedProjectId.toString() == 'all') {
      return null;
    }
    try {
      return _projects.firstWhere(
        (p) => p.id.toString() == _selectedProjectId.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  /// All unique events (merging month and upcoming events by ID)
  List<CalendarEventModel> get allMergedEvents {
    final map = <String, CalendarEventModel>{};
    for (final e in _monthEvents) {
      map[e.id.toString()] = e;
    }
    for (final e in _upcomingEvents) {
      map[e.id.toString()] = e;
    }
    return map.values.toList();
  }

  /// Events occurring on a specific date (normalized to midnight)
  List<CalendarEventModel> eventsOn(DateTime day) {
    return allMergedEvents.where((e) {
      final ed = e.date;
      final matchesDay =
          ed.year == day.year && ed.month == day.month && ed.day == day.day;
      if (!matchesDay) return false;

      // Project filter
      if (_selectedProjectId != null &&
          _selectedProjectId.toString().toLowerCase() != 'all') {
        if (e.project?.id.toString() != _selectedProjectId.toString()) {
          return false;
        }
      }

      // Type filter
      if (_selectedType != 'all') {
        if (e.type != _selectedType && !(e.isTask && _selectedType == 'task')) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  /// Returns true if any event exists on this date
  bool hasEventsOn(DateTime day) {
    return eventsOn(day).isNotEmpty;
  }

  /// Events matching the currently active selected date
  List<CalendarEventModel> get eventsForSelectedDate {
    return eventsOn(_selectedDate);
  }

  /// Filtered upcoming events respecting current project and type filters
  List<CalendarEventModel> get filteredUpcomingEvents {
    final list = _upcomingEvents.where((e) {
      // Project filter
      if (_selectedProjectId != null &&
          _selectedProjectId.toString().toLowerCase() != 'all') {
        if (e.project?.id.toString() != _selectedProjectId.toString()) {
          return false;
        }
      }

      // Type filter
      if (_selectedType != 'all') {
        if (e.type != _selectedType && !(e.isTask && _selectedType == 'task')) {
          return false;
        }
      }

      return true;
    }).toList();

    // Sort by event date ascending
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  // Summary statistics
  int get totalEventsCount => allMergedEvents.length;
  int get urgentCount => allMergedEvents
      .where((e) => e.priority == 'urgent' || e.priority == 'high')
      .length;
  int get milestonesCount => allMergedEvents
      .where((e) => e.type == 'milestone' || e.type == 'release')
      .length;
  int get meetingsCount =>
      allMergedEvents.where((e) => e.type == 'meeting').length;
  int get tasksCount =>
      allMergedEvents.where((e) => e.isTask || e.type == 'task').length;

  /// Initializes controller by loading projects, month events, and upcoming events
  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await fetchProjects();
      await Future.wait([
        fetchMonthEvents(),
        fetchUpcomingEvents(),
      ]);
    } catch (e) {
      _errorMessage =
          e.toString().replaceFirst(RegExp(r'^[A-Za-z]+Exception:\s*'), '');
      debugPrint('❌ [CalendarController] initialize error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetches accessible projects for filters and form dropdowns
  Future<void> fetchProjects() async {
    try {
      _projects = await _projectService.getProjects();
      notifyListeners();
    } catch (e) {
      debugPrint('⚠️ [CalendarController] fetchProjects error: $e');
    }
  }

  /// Fetches events for the current selected month:
  /// GET /calendar/{{year}}/{{month}}
  Future<void> fetchMonthEvents() async {
    _isMonthLoading = true;
    notifyListeners();

    try {
      final events = await _calendarService.getMonthEvents(
        year: _selectedMonth.year,
        month: _selectedMonth.month,
      );
      _monthEvents = events;
      debugPrint(
          '📅 [CalendarController] Loaded ${_monthEvents.length} events for ${_selectedMonth.year}-${_selectedMonth.month}');
    } catch (e) {
      debugPrint('⚠️ [CalendarController] fetchMonthEvents error: $e');
    } finally {
      _isMonthLoading = false;
      notifyListeners();
    }
  }

  /// Fetches upcoming events list:
  /// GET /calendar?project_id={{projectId}}
  Future<void> fetchUpcomingEvents({bool isRefresh = false}) async {
    if (!isRefresh) _isLoading = true;
    notifyListeners();

    try {
      final events = await _calendarService.getUpcomingEvents(
        projectId: _selectedProjectId,
      );
      _upcomingEvents = events;
      debugPrint(
          '📅 [CalendarController] Loaded ${_upcomingEvents.length} upcoming events');
    } catch (e) {
      debugPrint('⚠️ [CalendarController] fetchUpcomingEvents error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Navigates to previous month
  void previousMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    fetchMonthEvents();
  }

  /// Navigates to next month
  void nextMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    fetchMonthEvents();
  }

  /// Jumps back to current month and today
  void goToToday() {
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
    fetchMonthEvents();
    notifyListeners();
  }

  /// Selects a date on the calendar
  void selectDate(DateTime day) {
    _selectedDate = DateTime(day.year, day.month, day.day);
    if (_selectedMonth.year != day.year || _selectedMonth.month != day.month) {
      _selectedMonth = DateTime(day.year, day.month);
      fetchMonthEvents();
    }
    notifyListeners();
  }

  /// Filters events by project
  void selectProject(dynamic projectId) {
    if (_selectedProjectId == projectId) return;
    _selectedProjectId = projectId;
    notifyListeners();
    fetchUpcomingEvents();
  }

  /// Filters events by type
  void selectType(String type) {
    if (_selectedType == type) return;
    _selectedType = type;
    notifyListeners();
  }

  /// Creates a new calendar event:
  /// POST /calendar
  Future<CalendarEventModel?> createEvent({
    required String title,
    String? description,
    required String eventDate,
    String? eventTime,
    required String type,
    required dynamic projectId,
    String? priority,
  }) async {
    _isSaving = true;
    notifyListeners();

    try {
      final newEvent = await _calendarService.createEvent(
        title: title,
        description: description,
        eventDate: eventDate,
        eventTime: eventTime,
        type: type,
        projectId: projectId,
        priority: priority,
      );

      // Prepend to lists
      _upcomingEvents.insert(0, newEvent);
      _monthEvents.insert(0, newEvent);
      notifyListeners();

      // Refresh to ensure server sync
      fetchMonthEvents();
      fetchUpcomingEvents(isRefresh: true);

      return newEvent;
    } catch (e) {
      debugPrint('❌ [CalendarController] createEvent error: $e');
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Updates an existing calendar event:
  /// PUT /calendar/{{eventId}}
  Future<CalendarEventModel?> updateEvent(
    dynamic eventId, {
    String? title,
    String? description,
    String? eventDate,
    String? eventTime,
    String? type,
    dynamic projectId,
    String? priority,
  }) async {
    _isSaving = true;
    notifyListeners();

    try {
      final updated = await _calendarService.updateEvent(
        eventId,
        title: title,
        description: description,
        eventDate: eventDate,
        eventTime: eventTime,
        type: type,
        projectId: projectId,
        priority: priority,
      );

      // Update in month events
      final mIdx =
          _monthEvents.indexWhere((e) => e.id.toString() == eventId.toString());
      if (mIdx != -1) _monthEvents[mIdx] = updated;

      // Update in upcoming events
      final uIdx = _upcomingEvents
          .indexWhere((e) => e.id.toString() == eventId.toString());
      if (uIdx != -1) _upcomingEvents[uIdx] = updated;

      notifyListeners();
      return updated;
    } catch (e) {
      debugPrint('❌ [CalendarController] updateEvent error: $e');
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Deletes a calendar event:
  /// DELETE /calendar/{{eventId}}
  Future<bool> deleteEvent(dynamic eventId) async {
    _isSaving = true;
    notifyListeners();

    try {
      final success = await _calendarService.deleteEvent(eventId);
      if (success) {
        _monthEvents.removeWhere((e) => e.id.toString() == eventId.toString());
        _upcomingEvents
            .removeWhere((e) => e.id.toString() == eventId.toString());
        notifyListeners();
      }
      return success;
    } catch (e) {
      debugPrint('❌ [CalendarController] deleteEvent error: $e');
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
