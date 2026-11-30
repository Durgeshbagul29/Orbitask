import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:projectchat/core/config/api_endpoints.dart';
import 'package:projectchat/core/storage/auth_storage.dart';
import 'package:projectchat/core/storage/session_manager.dart';

/// Payload for typing indicator whisper events
class TypingIndicatorPayload {
  final int userId;
  final String userName;
  final bool isTyping;

  const TypingIndicatorPayload({
    required this.userId,
    required this.userName,
    required this.isTyping,
  });

  factory TypingIndicatorPayload.fromJson(Map<String, dynamic> json) {
    return TypingIndicatorPayload(
      userId: json['user_id'] is int
          ? json['user_id'] as int
          : int.tryParse(json['user_id']?.toString() ?? '') ??
              (json['userId'] is int
                  ? json['userId'] as int
                  : int.tryParse(json['userId']?.toString() ?? '') ?? 0),
      userName: json['name']?.toString() ??
          json['user_name']?.toString() ??
          json['userName']?.toString() ??
          json['user']?['name']?.toString() ??
          'Team member',
      isTyping: json['is_typing'] != false && json['isTyping'] != false,
    );
  }
}

/// Singleton service managing a single, stable Pusher Channels WebSocket connection.
///
/// Follows the strict lifecycle:
/// Initialize Pusher -> Connect -> Wait for actual CONNECTED state ->
/// Capture socket ID -> Subscribe to presence-project.{projectId} ->
/// Register/bind real-time events.
class RealtimeChatService {
  RealtimeChatService._internal();
  static final RealtimeChatService instance = RealtimeChatService._internal();

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();

  bool _isInitialized = false;
  bool _isConnected = false;

  /// Exposed socket ID — used in X-Socket-ID header when sending messages.
  String? socketId;

  bool get isConnected =>
      _isConnected && socketId != null && socketId!.isNotEmpty;

  /// Whether Pusher Channels Client Events are enabled in the Pusher Dashboard.
  /// If the dashboard has Client Events disabled, Pusher emits error 4301.
  /// We handle this gracefully: marking this false and continuing normal server-side chat.
  bool _clientEventsSupported = true;
  bool get clientEventsSupported => _clientEventsSupported;

  Completer<String>? _connectCompleter;
  final Map<String, Completer<void>> _subscribeCompleters = {};
  final Set<String> _subscribedChannels = {};
  final Set<String> _persistentChannels = {};
  final Map<String, Set<int>> _channelOnlineUsers = {};
  Future<void> _subscribeQueue = Future<void>.value();
  String? _activeSubscribingChannel;
  bool _hasConnectedOnce = false;
  bool _handlingUnauthorized = false;

  // Per-channel event callbacks keyed by channelName
  final Map<String, Function(Map<String, dynamic>)> _onNewMessage = {};
  final Map<String, Function(Map<String, dynamic>)> _onReaction = {};
  final Map<String, Function(Map<String, dynamic>)> _onMessageUpdated = {};
  final Map<String, Function(Map<String, dynamic>)> _onMessageDeleted = {};
  final Map<String, Function(TypingIndicatorPayload)> _onTyping = {};
  final Map<String, Function(Map<String, dynamic>)> _onMemberAdded = {};
  final Map<String, Function(Map<String, dynamic>)> _onMemberRemoved = {};
  final Map<String, Function(Set<int>)> _onPresenceChanged = {};

  /// Hook for video call real-time events across project, user, and private-call channels.
  void Function(String channelName, String eventName, Map<String, dynamic> data)?
      onCallEvent;

  /// Connection lifecycle callbacks used by global call listener.
  VoidCallback? onReconnected;
  VoidCallback? onDisconnected;
  void Function(String channelName, int statusCode)? onChannelAuthFailed;

  Set<String> get subscribedChannels => Set.unmodifiable(_subscribedChannels);
  Set<String> get persistentChannels => Set.unmodifiable(_persistentChannels);

  bool isChannelSubscribed(String channelName) =>
      _subscribedChannels.contains(channelName);

  /// Marks a channel as persistent so leaving an individual screen (e.g. ChatScreen)
  /// does not tear down global call signaling on that channel.
  void retainChannel(String channelName) {
    _persistentChannels.add(channelName);
  }

  /// Subscribes to any private or presence channel using the shared Pusher connection.
  /// Serializes subscription calls so native channel authorization/error callbacks
  /// map cleanly to each channel.
  Future<void> subscribeChannel(
    String channelName, {
    bool persistent = false,
  }) async {
    if (persistent) {
      _persistentChannels.add(channelName);
    }
    if (!_isConnected || socketId == null || socketId!.isEmpty) {
      await initAndConnect();
    }
    if (_subscribedChannels.contains(channelName)) return;

    final task = _subscribeQueue.then((_) async {
      if (_subscribedChannels.contains(channelName)) return;

      final completer = Completer<void>();
      _subscribeCompleters[channelName] = completer;
      _activeSubscribingChannel = channelName;

      try {
        await _pusher.subscribe(channelName: channelName);
        await completer.future.timeout(
          const Duration(seconds: 15),
          onTimeout: () =>
              throw TimeoutException('Subscription to $channelName timed out'),
        );
      } catch (e) {
        final msg = e.toString().toLowerCase();
        if (msg.contains('already subscribed')) {
          _subscribedChannels.add(channelName);
          if (!completer.isCompleted) completer.complete();
          return;
        }
        _subscribeCompleters.remove(channelName);
        rethrow;
      } finally {
        if (_activeSubscribingChannel == channelName) {
          _activeSubscribingChannel = null;
        }
      }
    });

    _subscribeQueue = task.catchError((_) {});
    return task;
  }

  /// Unsubscribes from a channel previously subscribed via [subscribeChannel].
  /// Persistent channels are retained unless [force] is true (e.g., logout or
  /// membership removal).
  Future<void> unsubscribeChannel(
    String channelName, {
    bool force = false,
  }) async {
    if (!force && _persistentChannels.contains(channelName)) {
      return;
    }
    _persistentChannels.remove(channelName);
    _subscribeCompleters.remove(channelName);
    if (_subscribedChannels.contains(channelName)) {
      _subscribedChannels.remove(channelName);
      try {
        await _pusher.unsubscribe(channelName: channelName);
      } catch (e) {
        debugPrint(
            '[Pusher] Subscription error: Failed to unsubscribe $channelName - $e');
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Connection Lifecycle
  // ---------------------------------------------------------------------------

  /// Initialize Pusher and wait until the connection is fully CONNECTED
  /// and a valid non-null socket ID is captured.
  Future<String> initAndConnect() async {
    // 1. If already connected with valid socket ID, reuse immediately
    if (_isConnected && socketId != null && socketId!.isNotEmpty) {
      return socketId!;
    }

    // 2. If connection is already in progress, await the existing future
    if (_connectCompleter != null && !_connectCompleter!.isCompleted) {
      return await _connectCompleter!.future;
    }

    _connectCompleter = Completer<String>();

    try {
      // 3. Initialize only once
      if (!_isInitialized) {
        debugPrint('[Pusher] Initializing');

        await _pusher.init(
          apiKey: ApiEndpoints.pusherAppKey,
          cluster: ApiEndpoints.pusherCluster,
          useTLS: true,
          onConnectionStateChange: (currentState, previousState) async {
            final current = currentState.toUpperCase();
            if (current == 'CONNECTING') {
              debugPrint('[Pusher] Connecting');
            } else if (current == 'CONNECTED') {
              final wasPreviouslyConnected = _hasConnectedOnce;
              _isConnected = true;
              _hasConnectedOnce = true;
              debugPrint('[Pusher] Connected');
              try {
                final id = await _pusher.getSocketId();
                if (id.isNotEmpty && id != 'null') {
                  socketId = id;
                  debugPrint('[Pusher] Socket ID: $socketId');
                  if (_connectCompleter != null &&
                      !_connectCompleter!.isCompleted) {
                    _connectCompleter!.complete(socketId);
                  }
                }
              } catch (e) {
                debugPrint(
                    '[Pusher] Connection error: Failed to get socket ID - $e');
              }
              if (wasPreviouslyConnected) {
                onReconnected?.call();
              }
            } else if (current == 'DISCONNECTED') {
              _isConnected = false;
              onDisconnected?.call();
            } else if (current == 'FAILED') {
              _isConnected = false;
              debugPrint('[Pusher] Connection error: State FAILED');
              if (_connectCompleter != null &&
                  !_connectCompleter!.isCompleted) {
                _connectCompleter!.completeError('Pusher connection failed');
              }
            }
          },
          onError: (message, code, error) {
            // Distinguish Client Event rejections (error 4301) from real connection failures.
            final msgLower = message.toLowerCase();
            final isClientEventError = (code == 4301) ||
                msgLower.contains('client event') ||
                msgLower.contains('client events');

            if (isClientEventError) {
              _clientEventsSupported = false;
              debugPrint(
                  '[Pusher] Client event error: client-typing - $message');
              // Graceful fallback: Do NOT treat as connection error or fail connection.
              // Server-side events (message.sent, message.reacted), presence, and REST continue normally.
              return;
            }

            debugPrint(
                '[Pusher] Connection error: $message (code: $code, error: $error)');
            if (_connectCompleter != null && !_connectCompleter!.isCompleted) {
              _connectCompleter!.completeError(message);
            }
          },
          onSubscriptionSucceeded: (channelName, data) {
            debugPrint('[Pusher] Subscribed: $channelName');
            _subscribedChannels.add(channelName);
            _handleInitialPresence(channelName, data);
            final comp = _subscribeCompleters[channelName];
            if (comp != null && !comp.isCompleted) {
              comp.complete();
            }
          },
          onSubscriptionError: (message, error) {
            debugPrint('[Pusher] Subscription error: $message - $error');
            final active = _activeSubscribingChannel;
            if (active != null) {
              final comp = _subscribeCompleters[active];
              if (comp != null && !comp.isCompleted) {
                comp.completeError('$message ($error)');
                return;
              }
            }
            for (final entry in _subscribeCompleters.entries) {
              if (!entry.value.isCompleted) {
                entry.value.completeError('$message ($error)');
              }
            }
          },
          onEvent: (PusherEvent event) {
            _handleEvent(event);
          },
          onMemberAdded: (channelName, member) {
            _handleMemberAdded(channelName, member);
          },
          onMemberRemoved: (channelName, member) {
            _handleMemberRemoved(channelName, member);
          },
          onAuthorizer: (channelName, pusherSocketId, options) async {
            return await _authenticateChannel(channelName, pusherSocketId);
          },
        );

        _isInitialized = true;
      }

      // 4. Connect
      debugPrint('[Pusher] Connecting');
      await _pusher.connect();

      // 5. Wait for CONNECTED state & non-null socket ID
      final id = await _connectCompleter!.future.timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          debugPrint(
              '[Pusher] Connection error: Timeout waiting for CONNECTED state');
          throw TimeoutException('Pusher connection timed out');
        },
      );
      return id;
    } catch (e) {
      _connectCompleter = null;
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Channel Authentication via Laravel broadcasting/auth
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> _authenticateChannel(
    String channelName,
    String pusherSocketId,
  ) async {
    final token = AuthStorage.getToken();
    if (token == null || token.isEmpty) {
      debugPrint('[Pusher] Subscription error: No auth token available');
      return {};
    }

    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.broadcastingAuth),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'socket_id': pusherSocketId,
          'channel_name': channelName,
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
        return {};
      } else {
        debugPrint(
          '[Pusher] Subscription error: Channel auth failed HTTP ${response.statusCode} - ${response.body}',
        );
        if (response.statusCode == 401 && !_handlingUnauthorized) {
          _handlingUnauthorized = true;
          unawaited(SessionManager.instance.handleUnauthorized());
        } else if (response.statusCode == 403) {
          _persistentChannels.remove(channelName);
          onChannelAuthFailed?.call(channelName, response.statusCode);
        }
        return {};
      }
    } catch (e) {
      debugPrint(
          '[Pusher] Subscription error: Channel auth exception for $channelName: $e');
      return {};
    }
  }

  // ---------------------------------------------------------------------------
  // Subscribe to Project Presence Channel
  // ---------------------------------------------------------------------------

  /// Subscribes dynamically to presence-project.{projectId}.
  /// Waits until Pusher is fully CONNECTED and subscription succeeds.
  Future<void> subscribeProjectChat({
    required dynamic projectId,
    required Function(Map<String, dynamic> messageJson) onNewMessage,
    required Function(Map<String, dynamic> reactionJson) onReaction,
    required Function(TypingIndicatorPayload typing) onTyping,
    Function(Map<String, dynamic> messageJson)? onMessageUpdated,
    Function(Map<String, dynamic> deleteJson)? onMessageDeleted,
    Function(Map<String, dynamic> member)? onMemberAdded,
    Function(Map<String, dynamic> member)? onMemberRemoved,
    Function(Set<int> onlineUserIds)? onPresenceChanged,
  }) async {
    final channelName = 'presence-project.$projectId';

    // 1. Ensure connected with valid socket ID before subscribing
    if (!_isConnected || socketId == null || socketId!.isEmpty) {
      await initAndConnect();
    }

    // 2. Register/update listener callbacks
    _onNewMessage[channelName] = onNewMessage;
    _onReaction[channelName] = onReaction;
    _onTyping[channelName] = onTyping;
    if (onMessageUpdated != null)
      _onMessageUpdated[channelName] = onMessageUpdated;
    if (onMessageDeleted != null)
      _onMessageDeleted[channelName] = onMessageDeleted;
    if (onMemberAdded != null) _onMemberAdded[channelName] = onMemberAdded;
    if (onMemberRemoved != null)
      _onMemberRemoved[channelName] = onMemberRemoved;
    if (onPresenceChanged != null) {
      _onPresenceChanged[channelName] = onPresenceChanged;
      if (_channelOnlineUsers.containsKey(channelName)) {
        onPresenceChanged(_channelOnlineUsers[channelName]!);
      }
    }

    // 3. If already subscribed, do not duplicate subscription
    if (_subscribedChannels.contains(channelName)) {
      debugPrint(
          '[Pusher] Already subscribed: $channelName — updated listeners');
      return;
    }

    // 4. Subscribe and wait for confirmation (serialized via subscribeChannel)
    debugPrint('[Pusher] Subscribing: $channelName');
    await subscribeChannel(channelName);
  }

  // ---------------------------------------------------------------------------
  // Unsubscribe
  // ---------------------------------------------------------------------------

  Future<void> unsubscribeProjectChat(dynamic projectId) async {
    final channelName = 'presence-project.$projectId';

    _onNewMessage.remove(channelName);
    _onReaction.remove(channelName);
    _onTyping.remove(channelName);
    _onMessageUpdated.remove(channelName);
    _onMessageDeleted.remove(channelName);
    _onMemberAdded.remove(channelName);
    _onMemberRemoved.remove(channelName);
    _onPresenceChanged.remove(channelName);

    // Keep persistent project channels alive so global incoming calls
    // continue working after the user leaves ChatScreen.
    if (_persistentChannels.contains(channelName)) {
      return;
    }

    _subscribeCompleters.remove(channelName);
    _channelOnlineUsers.remove(channelName);

    if (_subscribedChannels.contains(channelName)) {
      _subscribedChannels.remove(channelName);
      try {
        await _pusher.unsubscribe(channelName: channelName);
      } catch (e) {
        debugPrint(
            '[Pusher] Subscription error: Failed to unsubscribe $channelName - $e');
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Presence Handling
  // ---------------------------------------------------------------------------

  void _handleInitialPresence(String channelName, dynamic data) {
    try {
      final Set<int> ids = {};
      dynamic decoded = data;
      if (data is String && data.isNotEmpty) {
        try {
          decoded = jsonDecode(data);
        } catch (_) {}
      }

      if (decoded is Map) {
        final hash = decoded['presence']?['hash'];
        if (hash is Map) {
          for (final k in hash.keys) {
            final parsed = int.tryParse(k.toString());
            if (parsed != null) ids.add(parsed);
          }
        }
        final idList = decoded['presence']?['ids'];
        if (idList is List) {
          for (final item in idList) {
            final parsed = int.tryParse(item.toString());
            if (parsed != null) ids.add(parsed);
          }
        }
      }

      _channelOnlineUsers[channelName] = ids;
      _onPresenceChanged[channelName]?.call(ids);
    } catch (e) {
      debugPrint('[Pusher] Event error: Initial presence parse failed - $e');
    }
  }

  void _handleMemberAdded(String channelName, PusherMember member) {
    try {
      final userId = int.tryParse(member.userId) ?? 0;
      if (userId > 0) {
        _channelOnlineUsers.putIfAbsent(channelName, () => {}).add(userId);
        _onPresenceChanged[channelName]
            ?.call(_channelOnlineUsers[channelName]!);
      }
      final data = member.userInfo is Map
          ? Map<String, dynamic>.from(member.userInfo as Map)
          : <String, dynamic>{'id': member.userId};
      _onMemberAdded[channelName]?.call(data);
    } catch (e) {
      debugPrint('[Pusher] Event error: Member added parse failed - $e');
    }
  }

  void _handleMemberRemoved(String channelName, PusherMember member) {
    try {
      final userId = int.tryParse(member.userId) ?? 0;
      if (userId > 0) {
        _channelOnlineUsers[channelName]?.remove(userId);
        _onPresenceChanged[channelName]
            ?.call(_channelOnlineUsers[channelName] ?? {});
      }
      final data = member.userInfo is Map
          ? Map<String, dynamic>.from(member.userInfo as Map)
          : <String, dynamic>{'id': member.userId};
      _onMemberRemoved[channelName]?.call(data);
    } catch (e) {
      debugPrint('[Pusher] Event error: Member removed parse failed - $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Event Routing
  // ---------------------------------------------------------------------------

  void _handleEvent(PusherEvent event) {
    final channelName = event.channelName;
    final eventName = event.eventName;

    if (eventName.startsWith('pusher:') ||
        eventName.startsWith('pusher_internal:')) {
      return;
    }

    try {
      final rawData = event.data;
      Map<String, dynamic> data = {};
      if (rawData != null) {
        if (rawData is Map) {
          data = Map<String, dynamic>.from(rawData);
        } else {
          final str = rawData.toString();
          if (str.isNotEmpty) {
            final decoded = jsonDecode(str);
            if (decoded is Map) {
              data = Map<String, dynamic>.from(decoded);
            }
          }
        }
      }

      switch (eventName) {
        case 'message.sent':
        case 'MessageSent':
        case 'App\\Events\\MessageSent':
          _onNewMessage[channelName]?.call(data);
        case 'message.updated':
        case 'message.edited':
        case 'MessageUpdated':
        case 'MessageEdited':
        case 'App\\Events\\MessageUpdated':
        case 'App\\Events\\MessageEdited':
          _onMessageUpdated[channelName]?.call(data);
        case 'message.deleted':
        case 'MessageDeleted':
        case 'App\\Events\\MessageDeleted':
          _onMessageDeleted[channelName]?.call(data);
        case 'message.reacted':
        case 'MessageReacted':
        case 'App\\Events\\MessageReacted':
          _onReaction[channelName]?.call(data);
        case 'client-typing':
        case 'typing':
          _onTyping[channelName]?.call(TypingIndicatorPayload.fromJson(data));
        default:
          if (onCallEvent != null) {
            onCallEvent!(channelName, eventName, data);
          } else {
            debugPrint('[Pusher] Unhandled event: $eventName on $channelName');
          }
      }
    } catch (e) {
      debugPrint(
          '[Pusher] Event error: Failed to parse event "$eventName" - $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Typing Indicator Whispers (Client Events)
  // ---------------------------------------------------------------------------

  /// Sends a client-typing whisper to other peers on the presence channel.
  ///
  /// Note: client-typing requires Pusher Channels Client Events to be enabled
  /// in the Pusher application's Settings dashboard (App Settings -> Enable client events).
  /// If disabled on the dashboard, Pusher returns code 4301 which is safely handled
  /// without disrupting chat or connection state.
  void sendTypingIndicator({
    required dynamic projectId,
    required int userId,
    required String userName,
    required bool isTyping,
  }) {
    // 1. Skip if not fully connected
    if (!_isConnected || socketId == null || socketId!.isEmpty) {
      return;
    }

    // 2. Skip if client events are known to be disabled in Pusher dashboard
    if (!_clientEventsSupported) {
      return;
    }

    // 3. Skip if presence channel is not yet subscribed
    final channelName = 'presence-project.$projectId';
    if (!_subscribedChannels.contains(channelName)) {
      return;
    }

    try {
      _pusher.trigger(PusherEvent(
        channelName: channelName,
        eventName: 'client-typing',
        data: jsonEncode({
          'name': userName,
          'userName': userName,
          'user_name': userName,
          'user_id': userId,
          'userId': userId,
          'is_typing': isTyping,
          'isTyping': isTyping,
        }),
      ));
    } catch (e) {
      debugPrint('[Pusher] Client event error: client-typing - $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Disconnect (on app logout)
  // ---------------------------------------------------------------------------

  Future<void> disconnect() async {
    if (!_isConnected && !_isInitialized && _subscribedChannels.isEmpty) {
      _persistentChannels.clear();
      return;
    }
    try {
      _onNewMessage.clear();
      _onReaction.clear();
      _onTyping.clear();
      _onMessageUpdated.clear();
      _onMessageDeleted.clear();
      _onMemberAdded.clear();
      _onMemberRemoved.clear();
      _onPresenceChanged.clear();
      _subscribeCompleters.clear();
      _subscribedChannels.clear();
      _persistentChannels.clear();
      _channelOnlineUsers.clear();
      await _pusher.disconnect();
    } catch (e) {
      debugPrint('[Pusher] Connection error: Disconnect failed - $e');
    } finally {
      _isConnected = false;
      _isInitialized = false;
      _hasConnectedOnce = false;
      _handlingUnauthorized = false;
      _activeSubscribingChannel = null;
      socketId = null;
      _connectCompleter = null;
    }
  }
}
