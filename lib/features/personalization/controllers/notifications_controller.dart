import 'package:flutter/widgets.dart';
import 'package:flutter/scheduler.dart';

import '../models/notification_model.dart';
import '../services/notifications_service.dart';

/// Controller managing notification state, pagination, filtering, unread counts, and read state.
class NotificationsController extends ChangeNotifier {
  static final NotificationsController instance = NotificationsController();

  final NotificationsService _service;

  NotificationsController({NotificationsService? service})
      : _service = service ?? const NotificationsService();

  @override
  void notifyListeners() {
    final binding = WidgetsBinding.instance;
    if (binding.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      binding.addPostFrameCallback((_) {
        super.notifyListeners();
      });
    } else {
      super.notifyListeners();
    }
  }

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  int _unreadCount = 0;
  int _currentPage = 1;
  bool _hasMore = false;
  bool _filterUnreadOnly = false;

  // Getters
  List<NotificationModel> get notifications => _filterUnreadOnly
      ? _notifications.where((n) => n.isUnread).toList()
      : _notifications;

  List<NotificationModel> get allNotifications => _notifications;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  int get unreadCount => _unreadCount;
  int get currentPage => _currentPage;
  bool get hasMore => _hasMore;
  bool get filterUnreadOnly => _filterUnreadOnly;

  void setFilterUnreadOnly(bool value) {
    if (_filterUnreadOnly == value) return;
    _filterUnreadOnly = value;
    notifyListeners();
  }

  /// Initial load or pull-to-refresh
  Future<void> fetchNotifications({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
      notifyListeners();
    } else if (_notifications.isEmpty) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final response = await _service.getNotifications(
        unreadOnly: false,
        page: 1,
      );

      _notifications = response.data;
      _unreadCount = response.unreadCount;
      _currentPage = response.pagination.currentPage;
      _hasMore = response.pagination.hasMore;
      _errorMessage = null;
    } catch (e) {
      debugPrint('[NotificationsController] fetchNotifications error: $e');
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// Pagination: load next page
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || _isLoading) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final response = await _service.getNotifications(
        unreadOnly: false,
        page: nextPage,
      );

      // Append items avoiding duplicates
      final existingIds = _notifications.map((e) => e.id).toSet();
      final newItems =
          response.data.where((e) => !existingIds.contains(e.id)).toList();
      _notifications.addAll(newItems);

      _currentPage = response.pagination.currentPage;
      _hasMore = response.pagination.hasMore;
      _unreadCount = response.unreadCount;
    } catch (e) {
      debugPrint('[NotificationsController] loadMore error: $e');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Optimistic mark as read
  Future<void> markAsRead(NotificationModel notification) async {
    if (notification.isRead) return;

    final index = _notifications.indexWhere((n) => n.id == notification.id);
    if (index != -1) {
      _notifications[index] =
          _notifications[index].copyWith(readAt: DateTime.now());
      if (_unreadCount > 0) {
        _unreadCount--;
      }
      notifyListeners();
    }

    try {
      await _service.markAsRead(notification.id);
    } catch (e) {
      debugPrint('[NotificationsController] markAsRead error: $e');
      // Sync actual count if call failed
      refreshUnreadCount();
    }
  }

  /// Optimistic mark all as read
  Future<void> markAllAsRead() async {
    if (_unreadCount == 0 && _notifications.every((n) => n.isRead)) return;

    final now = DateTime.now();
    _notifications =
        _notifications.map((n) => n.copyWith(readAt: now)).toList();
    _unreadCount = 0;
    notifyListeners();

    try {
      await _service.markAllAsRead();
    } catch (e) {
      debugPrint('[NotificationsController] markAllAsRead error: $e');
      refreshUnreadCount();
    }
  }

  /// Syncs current unread count with backend
  Future<void> refreshUnreadCount() async {
    try {
      final count = await _service.getUnreadCount();
      _unreadCount = count;
      notifyListeners();
    } catch (e) {
      debugPrint('[NotificationsController] refreshUnreadCount error: $e');
    }
  }
}
