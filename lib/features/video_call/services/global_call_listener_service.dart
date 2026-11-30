import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/data/services/connectivity_service.dart';
import 'package:projectchat/data/services/realtime_chat_service.dart';
import 'package:projectchat/features/project/controllers/project_controller.dart';
import 'package:projectchat/features/project/services/project_service.dart';

import '../controllers/global_call_controller.dart';
import 'call_realtime_service.dart';

/// Application-level service that owns global Pusher initialization, project
/// channel subscriptions for incoming calls, reconnection restoration, and
/// logout/account-switch cleanup.
class GlobalCallListenerService {
  GlobalCallListenerService._();

  static final GlobalCallListenerService instance = GlobalCallListenerService._();

  final RealtimeChatService _realtime = RealtimeChatService.instance;
  final CallRealtimeService _callRealtime = CallRealtimeService.instance;
  final GlobalCallController _callController = GlobalCallController.instance;
  final ProjectService _projectService = const ProjectService();

  bool _isInitialized = false;
  bool _listenersBound = false;
  bool _isSyncing = false;
  bool _resyncRequested = false;
  int? _activeUserId;

  final Set<int> _subscribedProjectIds = {};
  final Map<int, String> _projectNames = {};

  StreamSubscription<IncomingCallEvent>? _incomingSub;
  StreamSubscription<int>? _callEndedSub;

  bool get isInitialized => _isInitialized;
  Set<int> get subscribedProjectIds => Set.unmodifiable(_subscribedProjectIds);

  /// Initializes the global incoming-call listener once for the authenticated user.
  Future<void> initialize() async {
    final session = SessionManager.instance;
    if (!session.isLoggedIn) return;
    final token = session.token;
    if (token == null || token.trim().isEmpty) return;

    final userId = session.userId;
    if (_isInitialized && _activeUserId == userId) {
      if (!_realtime.isConnected && ConnectivityService.instance.isConnected) {
        unawaited(_connectAndSync());
      }
      return;
    }

    // Account switched on the same device: tear down previous subscriptions first
    if (_isInitialized && _activeUserId != userId) {
      await disposeAndReset();
    }

    _activeUserId = userId;
    _isInitialized = true;
    _bindListeners();

    await _connectAndSync(forceFetch: true);
  }

  void _bindListeners() {
    if (_listenersBound) return;
    _listenersBound = true;

    SessionManager.instance.addListener(_onSessionChanged);
    ProjectController.instance.addListener(_onProjectsUpdated);
    ConnectivityService.instance.addListener(_onConnectivityChanged);

    _realtime.onReconnected = _handlePusherReconnected;
    _realtime.onChannelAuthFailed = _handleChannelAuthFailed;
    _callController.onInvalidProjectMembership = (projectId) {
      _subscribedProjectIds.remove(projectId);
      _projectNames.remove(projectId);
      unawaited(syncProjectSubscriptions(forceFetch: true));
    };

    _incomingSub = _callRealtime.incomingCalls.listen(_onIncomingCall);
    _callEndedSub = _callRealtime.callEndedIds.listen(_onCallEnded);
  }

  void _unbindListeners() {
    if (!_listenersBound) return;
    _listenersBound = false;

    SessionManager.instance.removeListener(_onSessionChanged);
    ProjectController.instance.removeListener(_onProjectsUpdated);
    ConnectivityService.instance.removeListener(_onConnectivityChanged);

    _realtime.onReconnected = null;
    _realtime.onChannelAuthFailed = null;
    _callController.onInvalidProjectMembership = null;

    _incomingSub?.cancel();
    _incomingSub = null;
    _callEndedSub?.cancel();
    _callEndedSub = null;
  }

  Future<void> _connectAndSync({bool forceFetch = false}) async {
    if (!_isInitialized || !SessionManager.instance.isLoggedIn) return;
    if (!ConnectivityService.instance.isConnected) return;

    try {
      await _realtime.initAndConnect();
      await syncProjectSubscriptions(forceFetch: forceFetch);
    } catch (e) {
      debugPrint('[GlobalCallListenerService] Connect & sync deferred: $e');
    }
  }

  /// Synchronizes `presence-project.{projectId}` subscriptions for every project
  /// the authenticated user belongs to.
  Future<void> syncProjectSubscriptions({bool forceFetch = false}) async {
    if (!_isInitialized || !SessionManager.instance.isLoggedIn) return;
    if (!ConnectivityService.instance.isConnected) return;

    if (_isSyncing) {
      _resyncRequested = true;
      return;
    }

    _isSyncing = true;
    try {
      final targetProjects = <int, String>{};

      if (forceFetch || ProjectController.instance.projects.isEmpty) {
        try {
          final fetched = await _projectService.getProjects();
          for (final project in fetched) {
            if (project.id > 0) {
              targetProjects[project.id] = project.name;
            }
          }
        } catch (e) {
          debugPrint('[GlobalCallListenerService] Project fetch failed: $e');
          // Keep previously known project IDs on transient API failure
          targetProjects.addAll(_projectNames);
        }
      }

      // Merge live in-memory projects (e.g. newly created or updated projects)
      final controllerProjects = ProjectController.instance.projects;
      if (ProjectController.instance.selectedStatus.isEmpty &&
          controllerProjects.isNotEmpty) {
        if (!forceFetch) {
          for (final p in controllerProjects) {
            if (p.id > 0) targetProjects[p.id] = p.name;
          }
        } else {
          for (final p in controllerProjects) {
            if (p.id > 0) targetProjects.putIfAbsent(p.id, () => p.name);
          }
        }
      } else {
        for (final p in controllerProjects) {
          if (p.id > 0) targetProjects.putIfAbsent(p.id, () => p.name);
        }
      }

      if (targetProjects.isEmpty && _projectNames.isNotEmpty && !forceFetch) {
        targetProjects.addAll(_projectNames);
      }

      _projectNames
        ..clear()
        ..addAll(targetProjects);

      if (!_isInitialized || !SessionManager.instance.isLoggedIn) return;

      if (!_realtime.isConnected) {
        await _realtime.initAndConnect();
      }

      // Unsubscribe from projects the user is no longer part of
      final removedIds = _subscribedProjectIds
          .where((id) => !targetProjects.containsKey(id))
          .toList();
      for (final projectId in removedIds) {
        await _callRealtime.removeProjectCallSubscription(projectId);
        _subscribedProjectIds.remove(projectId);
      }

      // Subscribe to all authorized project channels persistently
      for (final projectId in targetProjects.keys) {
        if (!_isInitialized || !SessionManager.instance.isLoggedIn) return;
        final channelName = 'presence-project.$projectId';
        if (_subscribedProjectIds.contains(projectId) &&
            _realtime.isChannelSubscribed(channelName)) {
          _realtime.retainChannel(channelName);
          continue;
        }
        final ok = await _callRealtime.ensureProjectCallSubscription(
          projectId,
          persistent: true,
        );
        if (ok) {
          _subscribedProjectIds.add(projectId);
        }
      }
    } finally {
      _isSyncing = false;
      if (_resyncRequested) {
        _resyncRequested = false;
        if (_isInitialized && SessionManager.instance.isLoggedIn) {
          unawaited(syncProjectSubscriptions());
        }
      }
    }
  }

  /// Refreshes project subscriptions after membership changes (e.g. member added,
  /// removed, project created, or project deleted).
  Future<void> refreshProjectSubscriptions() async {
    if (!_isInitialized || !SessionManager.instance.isLoggedIn) return;
    await syncProjectSubscriptions(forceFetch: true);
  }

  void _onIncomingCall(IncomingCallEvent event) {
    if (!_isInitialized || !SessionManager.instance.isLoggedIn) return;
    final knownName = _projectNames[event.projectId];
    _callController.handleIncomingCall(
      event,
      resolvedProjectName: knownName,
    );
  }

  void _onCallEnded(int callId) {
    if (!_isInitialized) return;
    _callController.handleCallEnded(callId);
  }

  void _handlePusherReconnected() {
    if (!_isInitialized || !SessionManager.instance.isLoggedIn) return;
    unawaited(syncProjectSubscriptions(forceFetch: _projectNames.isEmpty));
  }

  void _handleChannelAuthFailed(String channelName, int statusCode) {
    if (channelName.startsWith('presence-project.')) {
      final pid = int.tryParse(channelName.replaceFirst('presence-project.', ''));
      if (pid != null) {
        _subscribedProjectIds.remove(pid);
        _projectNames.remove(pid);
      }
    }
  }

  void _onProjectsUpdated() {
    if (!_isInitialized || !SessionManager.instance.isLoggedIn) return;
    if (ProjectController.instance.selectedStatus.isEmpty) {
      unawaited(syncProjectSubscriptions());
    }
  }

  void _onConnectivityChanged() {
    if (!_isInitialized || !SessionManager.instance.isLoggedIn) return;
    if (ConnectivityService.instance.isConnected) {
      unawaited(_connectAndSync(forceFetch: _projectNames.isEmpty));
    }
  }

  void _onSessionChanged() {
    final session = SessionManager.instance;
    if (!session.isLoggedIn) {
      unawaited(disposeAndReset());
      return;
    }
    if (session.userId != _activeUserId) {
      unawaited(initialize());
    }
  }

  /// Tears down all global subscriptions, active incoming call state, and the
  /// shared Pusher connection on logout or account switch.
  Future<void> disposeAndReset() async {
    _isInitialized = false;
    _resyncRequested = false;
    _activeUserId = null;

    _unbindListeners();

    final projectIds = List<int>.from(_subscribedProjectIds);
    _subscribedProjectIds.clear();
    _projectNames.clear();

    for (final pid in projectIds) {
      await _callRealtime.removeProjectCallSubscription(pid);
    }

    _callController.reset();
    _callRealtime.reset();
    await _realtime.disconnect();
  }
}
