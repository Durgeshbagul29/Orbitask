import 'package:flutter/material.dart';
import 'package:projectchat/features/personalization/models/admin_activity_log.dart';
import 'package:projectchat/features/personalization/models/admin_analytics.dart';
import 'package:projectchat/features/personalization/models/admin_user.dart';
import 'package:projectchat/features/personalization/services/admin_service.dart';

import '../../../data/models/user.dart';

class AdminStore extends ChangeNotifier {
  AdminStore._() {
    refreshAll();
  }

  static final AdminStore instance = AdminStore._();
  final AdminService _service = const AdminService();

  final List<AdminUser> _users = [];
  final List<AdminActivityLog> _activityLogs = [];
  AdminAnalytics _analytics = const AdminAnalytics();
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  List<AdminUser> get users => List.unmodifiable(_users);
  List<AdminActivityLog> get activityLogs => List.unmodifiable(_activityLogs);
  AdminAnalytics get analytics => _analytics;

  final List<String> modules = const [
    'Dashboard',
    'Users',
    'Roles',
    'Projects & Tasks',
    'Files & Storage',
    'Reports & Analytics',
    'System Settings',
  ];

  /// Refreshes all live admin datasets in parallel
  Future<void> refreshAll() async {
    _isLoading = true;
    notifyListeners();
    try {
      await Future.wait([
        fetchUsers(silent: true),
        fetchActivityLogs(silent: true),
        fetchAnalytics(silent: true),
      ]);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 1. Fetches live users directly from GET /admin/users?paginate=1
  Future<void> fetchUsers({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }
    try {
      final fetched = await _service.getUsers(paginate: true);
      if (fetched.isNotEmpty) {
        _users.clear();
        _users.addAll(fetched);
      }
    } catch (e) {
      debugPrint('AdminStore.fetchUsers error: $e');
    } finally {
      if (!silent) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// 2. Fetches live activity logs from GET /admin/activity-logs?per_page=25
  Future<void> fetchActivityLogs({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }
    try {
      final logs = await _service.getActivityLogs(perPage: 25);
      _activityLogs.clear();
      _activityLogs.addAll(logs);
    } catch (e) {
      debugPrint('AdminStore.fetchActivityLogs error: $e');
    } finally {
      if (!silent) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// 3. Fetches live system analytics from GET /admin/analytics
  Future<void> fetchAnalytics({bool silent = false}) async {
    try {
      _analytics = await _service.getAnalytics();
      if (!silent) notifyListeners();
    } catch (e) {
      debugPrint('AdminStore.fetchAnalytics error: $e');
    }
  }

  // User Actions
  Future<void> addUser(
    AdminUser user, {
    String? password,
    List<int>? projectIds,
  }) async {
    _users.insert(0, user);
    notifyListeners();

    try {
      final created = await _service.createUser(
        name: user.name,
        email: user.email,
        password: password ?? 'Password123!',
        role: user.customRole ?? user.role.label.toLowerCase(),
        title: user.title,
        projectIds: projectIds,
      );
      if (created != null) {
        final idx = _users.indexWhere((u) => u.id == user.id);
        if (idx != -1) _users[idx] = created;
      }
    } catch (e) {
      debugPrint('AdminStore.addUser API error: $e');
    }

    _logAction(
      action: 'Created new user "${user.name}" (${user.role.label})',
      module: 'Users',
      status: ActivityStatus.success,
      details: 'Registered ${user.email} (${user.title}).',
    );
    notifyListeners();
  }

  Future<void> updateUser(
    AdminUser updatedUser, {
    List<int>? projectIds,
  }) async {
    final idx = _users.indexWhere((u) => u.id == updatedUser.id);
    if (idx != -1) {
      _users[idx] = updatedUser;
      notifyListeners();

      try {
        await _service.updateUser(
          userId: updatedUser.id,
          name: updatedUser.name,
          role: updatedUser.customRole ?? updatedUser.role.label.toLowerCase(),
          title: updatedUser.title,
          projectIds: projectIds,
        );
      } catch (e) {
        debugPrint('AdminStore.updateUser API error: $e');
      }

      _logAction(
        action: 'Updated profile for "${updatedUser.name}"',
        module: 'Users',
        status: ActivityStatus.info,
        details:
            'Role: ${updatedUser.role.label} | Title: ${updatedUser.title}.',
      );
      notifyListeners();
    }
  }

  bool toggleUserStatus(String userId) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      final current = _users[idx];
      final newStatus = !current.isActive;
      _users[idx] = current.copyWith(isActive: newStatus);
      _logAction(
        action: newStatus
            ? 'Activated user account for "${current.name}"'
            : 'Deactivated user account for "${current.name}"',
        module: 'Users',
        status: newStatus ? ActivityStatus.success : ActivityStatus.warning,
        details: 'Status changed to ${newStatus ? "Active" : "Inactive"}.',
      );
      notifyListeners();
      return newStatus;
    }
    return false;
  }

  Future<void> deleteUser(String userId) async {
    final user =
        _users.firstWhere((u) => u.id == userId, orElse: () => _users.first);
    _users.removeWhere((u) => u.id == userId);
    notifyListeners();

    try {
      await _service.deleteUser(userId);
    } catch (e) {
      debugPrint('AdminStore.deleteUser API error: $e');
    }

    _logAction(
      action: 'Deleted user "${user.name}" from workspace',
      module: 'Users',
      status: ActivityStatus.warning,
      details: 'Removed ${user.email} and all associated access privileges.',
    );
    notifyListeners();
  }

  void _logAction({
    required String action,
    required String module,
    required ActivityStatus status,
    required String details,
  }) {
    _activityLogs.insert(
      0,
      AdminActivityLog(
        id: 'act_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'u1',
        userName: 'Admin User',
        userRole: UserRole.admin,
        action: action,
        module: module,
        timestamp: DateTime.now(),
        timeFormatted: 'Just now',
        status: status,
        details: details,
        ipAddress: '127.0.0.1',
      ),
    );
  }
}
