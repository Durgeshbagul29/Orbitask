import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/error_messages.dart';
import '../../../core/storage/session_manager.dart';
import 'package:sarachat/core/realtime/realtime_chat_service.dart';
import '../models/message_model.dart';
import '../services/chat_service.dart';

/// Controller managing live project chat messages, reverse pagination, sending,
/// reactions, pins, polls, and now full Pusher WebSocket real-time integration.
class ChatController extends ChangeNotifier {
  final dynamic projectId;
  final ChatService _service;
  final RealtimeChatService _realtime;

  ChatController({
    required this.projectId,
    ChatService? service,
    RealtimeChatService? realtimeService,
  })  : _service = service ?? const ChatService(),
        _realtime = realtimeService ?? RealtimeChatService.instance;

  // -------------------------------------------------------------------------
  // State
  // -------------------------------------------------------------------------

  /// Messages stored newest-first (index 0 = newest).
  /// Aligns with ListView(reverse: true) for WhatsApp-style scrolling.
  List<ProjectMessage> _messages = [];
  bool _isLoadingInitial = false;
  bool _isLoadingOlder = false;
  bool _isSending = false;
  String? _errorMessage;
  int _currentPage = 1;
  int _lastPage = 1;
  bool _hasMore = true;

  ProjectMessage? _replyingTo;
  ProjectMessage? _editingMessage;
  bool _isUpdatingMessage = false;
  bool _isDeletingMessage = false;
  dynamic _deletingMessageId;

  /// Typing indicator — name(s) of users currently typing
  final List<String> _typingUsers = [];
  final Map<String, Timer> _typingUserTimers = {};
  Timer? _typingDebounceTimer;
  bool _isCurrentUserTyping = false;

  /// Real-time presence — set of active user IDs currently connected to this project
  Set<int> _onlineUserIds = {};

  /// In-flight action tracking to prevent duplicate requests and provide loading state per message
  final Set<dynamic> _reactingMessageIds = {};
  final Set<dynamic> _convertingMessageIds = {};
  final Set<int> _convertedMessageIds = {};

  bool _isDisposed = false;
  bool get isDisposed => _isDisposed;

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Getters
  // -------------------------------------------------------------------------

  List<ProjectMessage> get messages => _messages;
  bool get isLoadingInitial => _isLoadingInitial;
  bool get isLoadingOlder => _isLoadingOlder;
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  ProjectMessage? get replyingTo => _replyingTo;
  ProjectMessage? get editingMessage => _editingMessage;
  bool get isEditingMessage => _editingMessage != null;
  bool get isUpdatingMessage => _isUpdatingMessage;
  bool get isDeletingMessage => _isDeletingMessage;
  dynamic get deletingMessageId => _deletingMessageId;
  List<String> get typingUsers => List.unmodifiable(_typingUsers);
  bool get someoneTyping => _typingUsers.isNotEmpty;
  Set<int> get onlineUserIds => Set.unmodifiable(_onlineUserIds);
  int get onlineCount => _onlineUserIds.length;
  bool isUserOnline(int userId) => _onlineUserIds.contains(userId);

  bool isReacting(dynamic messageId) => _reactingMessageIds.contains(messageId);
  bool isConvertingToTask(dynamic messageId) =>
      _convertingMessageIds.contains(messageId);

  /// Pinned messages in this conversation
  List<ProjectMessage> get pinnedMessages =>
      _messages.where((m) => m.isPinned).toList();

  void setReplyingTo(ProjectMessage? message) {
    _replyingTo = message;
    if (message != null) _editingMessage = null;
    notifyListeners();
  }

  void startEditingMessage(ProjectMessage message) {
    _editingMessage = message;
    _replyingTo = null;
    notifyListeners();
  }

  void cancelEditingMessage() {
    _editingMessage = null;
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Realtime — connect and subscribe
  // -------------------------------------------------------------------------

  /// Connect Pusher and join this project's presence channel.
  /// Strictly follows: Init -> Connect -> Wait CONNECTED -> Socket ID -> Subscribe.
  Future<void> connectRealtime() async {
    try {
      await _realtime.initAndConnect();
      await _realtime.subscribeProjectChat(
        projectId: projectId,
        onNewMessage: _handleRealtimeMessage,
        onReaction: _handleRealtimeReaction,
        onTyping: _handleRealtimeTyping,
        onMessageUpdated: _handleRealtimeMessageUpdated,
        onMessageDeleted: _handleRealtimeMessageDeleted,
        onPresenceChanged: (onlineIds) {
          _onlineUserIds = Set<int>.from(onlineIds);
          notifyListeners();
        },
        onMemberAdded: (member) {
          final id = int.tryParse(
              member['id']?.toString() ?? member['user_id']?.toString() ?? '');
          if (id != null && id > 0) {
            _onlineUserIds.add(id);
            notifyListeners();
          }
        },
        onMemberRemoved: (member) {
          final id = int.tryParse(
              member['id']?.toString() ?? member['user_id']?.toString() ?? '');
          if (id != null && id > 0) {
            _onlineUserIds.remove(id);
            notifyListeners();
          }
        },
      );
      // Only report connected once Pusher is connected AND channel is subscribed
      debugPrint('[ChatController] Realtime connected for project $projectId');
    } catch (e) {
      debugPrint('[ChatController] Realtime connect failed: $e');
    }
  }

  // -------------------------------------------------------------------------
  // Realtime event handlers
  // -------------------------------------------------------------------------

  /// Handles an incoming real-time message.sent event.
  /// Deduplication: skip if message ID already exists in list.
  void _handleRealtimeMessage(Map<String, dynamic> json) {
    try {
      // The backend may wrap the message in a 'message' or 'data' key
      final raw = json['message'] is Map<String, dynamic>
          ? json['message'] as Map<String, dynamic>
          : json['data'] is Map<String, dynamic>
              ? json['data'] as Map<String, dynamic>
              : json;

      final incoming = ProjectMessage.fromJson(raw);

      // Deduplication: skip if already present
      final exists = _messages.any((m) => m.id == incoming.id);
      if (exists) {
        debugPrint(
            '[ChatController] Duplicate message ignored: ${incoming.id}');
        return;
      }

      // Insert at top (newest first)
      _messages.insert(0, incoming);
      debugPrint('[ChatController] Real-time message inserted: ${incoming.id}');
      notifyListeners();
    } catch (e) {
      debugPrint('[ChatController] message.sent parse error: $e');
    }
  }

  /// Handles an incoming real-time message.reacted event.
  /// Finds the target message and rebuilds its reactions list in place.
  void _handleRealtimeReaction(Map<String, dynamic> json) {
    try {
      // Expected shape: { message_id: int, reactions: [...] }
      final rawId = json['message_id'];
      final messageId =
          rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '') ?? -1;

      if (messageId == -1) return;

      final idx = _messages.indexWhere((m) => m.id == messageId);
      if (idx == -1) return;

      final rawReactions = json['reactions'];
      List<MessageReaction> updatedReactions = [];
      if (rawReactions is List) {
        updatedReactions = rawReactions
            .whereType<Map<String, dynamic>>()
            .map((r) => MessageReaction.fromJson(r))
            .toList();
      }

      // Rebuild the message with updated reactions — ProjectMessage is immutable,
      // so re-parse the existing message with new reactions
      final old = _messages[idx];
      _messages[idx] = old.copyWith(reactions: updatedReactions);
      debugPrint('[ChatController] Reactions updated for message $messageId');
      notifyListeners();
    } catch (e) {
      debugPrint('[ChatController] message.reacted parse error: $e');
    }
  }

  /// Handles an incoming real-time message.updated / message.edited event.
  void _handleRealtimeMessageUpdated(Map<String, dynamic> json) {
    try {
      final raw = json['message'] is Map<String, dynamic>
          ? json['message'] as Map<String, dynamic>
          : json['data'] is Map<String, dynamic>
              ? json['data'] as Map<String, dynamic>
              : json;

      final updated = ProjectMessage.fromJson(raw);
      final idx = _messages.indexWhere((m) => m.id == updated.id);
      if (idx != -1) {
        _messages[idx] = _messages[idx].copyWith(
          body: updated.body,
          editedAt: updated.editedAt ?? DateTime.now().toIso8601String(),
          isEdited: true,
          updatedAt: updated.updatedAt,
          isConvertedToTask: updated.isConvertedToTask ||
              _messages[idx].isConvertedToTask ||
              _convertedMessageIds.contains(updated.id),
          taskId: updated.taskId ?? _messages[idx].taskId,
        );
        debugPrint('[ChatController] Realtime message updated: ${updated.id}');
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[ChatController] message.updated parse error: $e');
    }
  }

  /// Handles an incoming real-time message.deleted event.
  void _handleRealtimeMessageDeleted(Map<String, dynamic> json) {
    try {
      final rawId = json['message_id'] ?? json['id'] ?? json['message']?['id'];
      final messageId =
          rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '') ?? -1;

      if (messageId == -1) return;

      final idx = _messages.indexWhere((m) => m.id == messageId);
      if (idx != -1) {
        _messages[idx] = _messages[idx].copyWith(
          deletedAt: DateTime.now().toIso8601String(),
          body: 'This message was deleted',
        );
        if (_replyingTo?.id == messageId) _replyingTo = null;
        if (_editingMessage?.id == messageId) _editingMessage = null;
        debugPrint('[ChatController] Realtime message deleted: $messageId');
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[ChatController] message.deleted parse error: $e');
    }
  }

  /// Handles typing indicator whispers from other users with an auto-clear timeout.
  void _handleRealtimeTyping(TypingIndicatorPayload typing) {
    final currentUserId = SessionManager.instance.userId;
    if (typing.userId == currentUserId) return; // ignore own whispers

    if (typing.isTyping) {
      if (!_typingUsers.contains(typing.userName)) {
        _typingUsers.add(typing.userName);
      }
      // Reset/start auto-clear timer (4 seconds)
      _typingUserTimers[typing.userName]?.cancel();
      _typingUserTimers[typing.userName] =
          Timer(const Duration(seconds: 4), () {
        _typingUsers.remove(typing.userName);
        _typingUserTimers.remove(typing.userName);
        notifyListeners();
      });
      notifyListeners();
    } else {
      _typingUserTimers[typing.userName]?.cancel();
      _typingUserTimers.remove(typing.userName);
      if (_typingUsers.remove(typing.userName)) {
        notifyListeners();
      }
    }
  }

  // -------------------------------------------------------------------------
  // Typing whisper — outgoing
  // -------------------------------------------------------------------------

  /// Call when the text field changes to send a typing whisper.
  /// Call when the text field changes to send a debounced typing whisper.
  /// Skips when text is empty, and automatically stops typing after 2.5s of inactivity.
  void onTextChanged(String text) {
    final currentUser = SessionManager.instance.currentUser;
    if (currentUser == null) return;

    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      if (_isCurrentUserTyping) {
        _isCurrentUserTyping = false;
        _typingDebounceTimer?.cancel();
        _realtime.sendTypingIndicator(
          projectId: projectId,
          userId: currentUser.id,
          userName: currentUser.name,
          isTyping: false,
        );
      }
      return;
    }

    if (!_isCurrentUserTyping) {
      _isCurrentUserTyping = true;
      _realtime.sendTypingIndicator(
        projectId: projectId,
        userId: currentUser.id,
        userName: currentUser.name,
        isTyping: true,
      );
    }

    // Debounce: stop typing after 2.5 seconds of no changes
    _typingDebounceTimer?.cancel();
    _typingDebounceTimer = Timer(const Duration(milliseconds: 2500), () {
      if (_isCurrentUserTyping) {
        _isCurrentUserTyping = false;
        _realtime.sendTypingIndicator(
          projectId: projectId,
          userId: currentUser.id,
          userName: currentUser.name,
          isTyping: false,
        );
      }
    });
  }

  // -------------------------------------------------------------------------
  // REST — Initial fetch
  // -------------------------------------------------------------------------

  /// Fetches the first page of messages from the REST API.
  Future<void> fetchInitialMessages() async {
    _isLoadingInitial = true;
    _errorMessage = null;
    _currentPage = 1;
    notifyListeners();

    try {
      final response = await _service.getProjectMessages(
        projectId,
        perPage: 30,
        page: 1,
      );

      _messages = _reconcileMessages(response.data);
      _currentPage = response.currentPage;
      _lastPage = response.lastPage;
      _hasMore = _currentPage < _lastPage;
      _errorMessage = null;
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = ErrorMessages.serverError;
    } finally {
      _isLoadingInitial = false;
      notifyListeners();
    }
  }

  List<ProjectMessage> _reconcileMessages(List<ProjectMessage> list) {
    if (_convertedMessageIds.isEmpty) return List<ProjectMessage>.from(list);
    return list.map((m) {
      if (_convertedMessageIds.contains(m.id)) {
        return m.copyWith(isConvertedToTask: true);
      }
      return m;
    }).toList();
  }

  // -------------------------------------------------------------------------
  // REST — Pagination
  // -------------------------------------------------------------------------

  /// Loads the next page of older messages when scrolling up.
  Future<void> loadOlderMessages() async {
    if (_isLoadingOlder || !_hasMore || _isLoadingInitial) return;

    _isLoadingOlder = true;
    notifyListeners();

    final nextPage = _currentPage + 1;
    try {
      final response = await _service.getProjectMessages(
        projectId,
        perPage: 30,
        page: nextPage,
      );

      final olderMessages = _reconcileMessages(response.data);
      if (olderMessages.isNotEmpty) {
        // Append older messages at the end of the reverse list
        // but avoid duplicates
        final existingIds = _messages.map((m) => m.id).toSet();
        final unique = olderMessages.where((m) => !existingIds.contains(m.id));
        _messages.addAll(unique);
      }
      _currentPage = response.currentPage;
      _lastPage = response.lastPage;
      _hasMore = _currentPage < _lastPage;
    } catch (_) {
      // Silently fail older pagination
    } finally {
      _isLoadingOlder = false;
      notifyListeners();
    }
  }

  // -------------------------------------------------------------------------
  // REST — Send Message
  // -------------------------------------------------------------------------

  /// Sends a message via REST. Includes X-Socket-ID header so the backend
  /// does NOT broadcast back to the sender's own Pusher channel.
  Future<bool> sendMessage(String text) async {
    final clean = text.trim();
    if (clean.isEmpty || _isSending) return false;

    _isSending = true;
    final parentId = _replyingTo?.id;
    _replyingTo = null;

    // Stop typing indicator immediately when sending
    _typingDebounceTimer?.cancel();
    if (_isCurrentUserTyping) {
      _isCurrentUserTyping = false;
      final currentUser = SessionManager.instance.currentUser;
      if (currentUser != null) {
        _realtime.sendTypingIndicator(
          projectId: projectId,
          userId: currentUser.id,
          userName: currentUser.name,
          isTyping: false,
        );
      }
    }

    notifyListeners();

    try {
      // Pass X-Socket-ID so backend excludes this client from its own broadcast
      final socketId = _realtime.socketId;
      final sentMessage = await _service.sendMessage(
        projectId,
        body: clean,
        type: 'text',
        parentId: parentId,
        socketId: socketId,
      );

      // Add sent message locally (REST confirms it, WebSocket delivers to others)
      final exists = _messages.any((m) => m.id == sentMessage.id);
      if (!exists) {
        _messages.insert(0, sentMessage);
      }
      debugPrint(
          '[ChatController] Message sent successfully (ID: ${sentMessage.id})');
      _isSending = false;
      notifyListeners();
      return true;
    } on AppException catch (e) {
      debugPrint(
          '[ChatController] sendMessage error (AppException): ${e.message}');
      _errorMessage = e.message;
      _isSending = false;
      notifyListeners();
      return false;
    } catch (e, stack) {
      debugPrint('[ChatController] sendMessage unexpected error: $e\n$stack');
      _errorMessage = ErrorMessages.serverError;
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  // -------------------------------------------------------------------------
  // REST — Polls, Reactions, Pin
  // -------------------------------------------------------------------------

  Future<void> votePoll(dynamic messageId, int optionIndex) async {
    try {
      await _service.votePoll(messageId, optionIndex);
      final response =
          await _service.getProjectMessages(projectId, perPage: 30, page: 1);
      _messages = response.data;
      notifyListeners();
    } catch (e) {
      debugPrint('[ChatController] votePoll error: $e');
    }
  }

  /// Sends a quick poll message via REST.
  /// Returns true on success, false on failure.
  /// Keeps [_isSending] state so the UI can disable the Send button.
  Future<bool> sendPoll(String question, List<String> options) async {
    if (_isSending) return false;

    _isSending = true;
    notifyListeners();

    try {
      final socketId = _realtime.socketId;
      final sentMessage = await _service.sendPoll(
        projectId,
        question: question,
        options: options,
        socketId: socketId,
      );

      // Deduplication + insert newest-first
      final exists = _messages.any((m) => m.id == sentMessage.id);
      if (!exists) {
        _messages.insert(0, sentMessage);
      }
      debugPrint('[ChatController] Poll sent (ID: ${sentMessage.id})');
      _isSending = false;
      notifyListeners();
      return true;
    } on AppException catch (e) {
      debugPrint('[ChatController] sendPoll AppException: ${e.message}');
      _errorMessage = e.message;
      _isSending = false;
      notifyListeners();
      return false;
    } catch (e, stack) {
      debugPrint('[ChatController] sendPoll error: $e\n$stack');
      _errorMessage = ErrorMessages.serverError;
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  /// Sends a voice note via multipart. Returns true on success.
  Future<bool> sendVoiceNote(String filePath, String duration) async {
    if (_isSending) return false;
    _isSending = true;
    notifyListeners();

    try {
      final socketId = _realtime.socketId;
      final sentMessage = await _service.sendVoiceNote(
        projectId,
        filePath: filePath,
        duration: duration,
        socketId: socketId,
      );
      final exists = _messages.any((m) => m.id == sentMessage.id);
      if (!exists) _messages.insert(0, sentMessage);
      debugPrint('[ChatController] Voice note sent (ID: ${sentMessage.id})');
      _isSending = false;
      notifyListeners();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isSending = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('[ChatController] sendVoiceNote error: $e');
      _errorMessage = ErrorMessages.serverError;
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> sendFileAttachment(
    String filePath, {
    String? mimeType,
    String? body,
    String? type,
  }) async {
    if (_isSending) return false;
    _isSending = true;
    notifyListeners();

    try {
      final socketId = _realtime.socketId;
      final sentMessage = await _service.sendFileAttachment(
        projectId,
        filePath: filePath,
        mimeType: mimeType,
        socketId: socketId,
        body: body,
        type: type,
      );
      final exists = _messages.any((m) => m.id == sentMessage.id);
      if (!exists) _messages.insert(0, sentMessage);
      debugPrint('[ChatController] File sent (ID: ${sentMessage.id})');
      _isSending = false;
      notifyListeners();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isSending = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('[ChatController] sendFileAttachment error: $e');
      _errorMessage = ErrorMessages.serverError;
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  /// Sends multiple images, first attempting single multi-file upload,
  /// with graceful sequential fallback if needed.
  Future<bool> sendMultipleImages(List<String> filePaths, {String? body}) async {
    if (filePaths.isEmpty) return false;
    if (filePaths.length == 1) {
      return sendFileAttachment(
        filePaths.first,
        body: body,
        type: 'image',
      );
    }

    if (_isSending) return false;
    _isSending = true;
    notifyListeners();

    try {
      final socketId = _realtime.socketId;
      try {
        final sentMessage = await _service.sendMultipleImages(
          projectId,
          filePaths: filePaths,
          socketId: socketId,
          body: body,
        );
        final exists = _messages.any((m) => m.id == sentMessage.id);
        if (!exists) _messages.insert(0, sentMessage);
        _isSending = false;
        notifyListeners();
        return true;
      } catch (multiError) {
        debugPrint(
            '[ChatController] sendMultipleImages single request failed ($multiError). Falling back to sequential send...');
        bool anySuccess = false;
        for (final path in filePaths) {
          final singleMsg = await _service.sendFileAttachment(
            projectId,
            filePath: path,
            socketId: socketId,
            type: 'image',
          );
          final exists = _messages.any((m) => m.id == singleMsg.id);
          if (!exists) _messages.insert(0, singleMsg);
          anySuccess = true;
        }
        _isSending = false;
        notifyListeners();
        return anySuccess;
      }
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isSending = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('[ChatController] sendMultipleImages error: $e');
      _errorMessage = ErrorMessages.serverError;
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  /// Sends a reaction or toggles reaction with the selected emoji.
  /// Prevents duplicate requests and maintains per-message in-flight status.
  Future<bool> reactMessage(dynamic messageId, String emoji) async {
    if (_reactingMessageIds.contains(messageId)) return false;
    _reactingMessageIds.add(messageId);
    notifyListeners();

    final idx = _messages.indexWhere((m) => m.id == messageId);
    final oldMessage = idx != -1 ? _messages[idx] : null;

    // 1. Optimistic reaction toggle
    if (oldMessage != null) {
      _messages[idx] = _toggleReactionLocally(oldMessage, emoji);
      notifyListeners();
    }

    try {
      final res = await _service.reactMessage(messageId, emoji);

      // Handle success: false as a real API error
      if (res['success'] == false) {
        final errorMsg =
            res['message']?.toString() ?? 'Failed to update reaction';
        throw AppException(message: errorMsg);
      }

      // Check if response contains updated reactions
      if (res['data'] is Map<String, dynamic>) {
        final data = res['data'] as Map<String, dynamic>;
        if (data.containsKey('reactions') && idx != -1) {
          final rawReactions = data['reactions'];
          if (rawReactions is List) {
            final updatedReactions = rawReactions
                .whereType<Map<String, dynamic>>()
                .map((r) => MessageReaction.fromJson(r))
                .toList();
            _messages[idx] =
                _messages[idx].copyWith(reactions: updatedReactions);
            notifyListeners();
          }
        }
      } else if (res['reactions'] is List && idx != -1) {
        final updatedReactions = (res['reactions'] as List)
            .whereType<Map<String, dynamic>>()
            .map((r) => MessageReaction.fromJson(r))
            .toList();
        _messages[idx] = _messages[idx].copyWith(reactions: updatedReactions);
        notifyListeners();
      } else {
        // Silently fetch single message details to reconcile authoritative state
        final fresh = await _service.getMessageDetails(messageId);
        if (fresh != null && idx != -1) {
          _messages[idx] = _messages[idx].copyWith(
            reactions: fresh.reactions,
            isConvertedToTask: fresh.isConvertedToTask ||
                _convertedMessageIds.contains(fresh.id),
          );
          notifyListeners();
        }
      }
      return true;
    } catch (e) {
      // Revert optimistic update on error
      if (oldMessage != null && idx != -1) {
        _messages[idx] = oldMessage;
        notifyListeners();
      }
      rethrow;
    } finally {
      _reactingMessageIds.remove(messageId);
      notifyListeners();
    }
  }

  /// Converts a chat message to a project task: POST /messages/{messageId}/convert-task
  /// Prevents duplicate requests and tracks loading state per message.
  Future<bool> convertMessageToTask(
    dynamic messageId, {
    required String title,
    required String priority,
    String? deadline,
  }) async {
    if (_convertingMessageIds.contains(messageId)) return false;
    _convertingMessageIds.add(messageId);
    notifyListeners();

    try {
      final res = await _service.convertMessageToTask(
        messageId,
        title: title,
        priority: priority,
        deadline: deadline,
      );

      if (res['success'] == false) {
        final errorMsg =
            res['message']?.toString() ?? 'Failed to convert message to task';
        throw AppException(message: errorMsg);
      }

      final rawTaskId = res['data']?['id'] ?? res['task']?['id'] ?? res['id'];
      final int? taskId = rawTaskId is int
          ? rawTaskId
          : int.tryParse(rawTaskId?.toString() ?? '');

      final int parsedMsgId = messageId is int
          ? messageId
          : int.tryParse(messageId.toString()) ?? 0;
      if (parsedMsgId != 0) {
        _convertedMessageIds.add(parsedMsgId);
      }

      final idx = _messages.indexWhere((m) => m.id == messageId);
      if (idx != -1) {
        _messages[idx] = _messages[idx].copyWith(
          isConvertedToTask: true,
          taskId: taskId ?? _messages[idx].taskId,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      rethrow;
    } finally {
      _convertingMessageIds.remove(messageId);
      notifyListeners();
    }
  }

  ProjectMessage _toggleReactionLocally(ProjectMessage message, String emoji) {
    final existingReactions = List<MessageReaction>.from(message.reactions);
    final reactionIndex = existingReactions.indexWhere((r) => r.emoji == emoji);

    if (reactionIndex != -1) {
      final current = existingReactions[reactionIndex];
      if (current.reactedByMe) {
        // Toggling off (unreact)
        if (current.count <= 1) {
          existingReactions.removeAt(reactionIndex);
        } else {
          existingReactions[reactionIndex] = current.copyWith(
            count: current.count - 1,
            reactedByMe: false,
          );
        }
      } else {
        // User is adding their reaction to an existing reaction badge
        existingReactions[reactionIndex] = current.copyWith(
          count: current.count + 1,
          reactedByMe: true,
        );
      }
    } else {
      // Adding new reaction
      existingReactions.add(MessageReaction(
        emoji: emoji,
        count: 1,
        reactedByMe: true,
      ));
    }

    return message.copyWith(reactions: existingReactions);
  }

  Future<void> togglePinMessage(dynamic messageId) async {
    try {
      await _service.togglePinMessage(messageId);
      final response =
          await _service.getProjectMessages(projectId, perPage: 30, page: 1);
      _messages = response.data;
      notifyListeners();
    } catch (_) {}
  }

  /// Updates an existing message body via PUT /messages/{messageId}.
  /// Returns true on success, false on failure.
  Future<bool> updateMessage(dynamic messageId, String newBody) async {
    final trimmed = newBody.trim();
    if (trimmed.isEmpty) return false;
    if (_isUpdatingMessage) return false;

    _isUpdatingMessage = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final socketId = _realtime.socketId;
      final updatedMsg = await _service.updateMessage(
        messageId,
        body: trimmed,
        socketId: socketId,
      );

      final idx = _messages.indexWhere((m) => m.id == messageId);
      if (idx != -1) {
        _messages[idx] = _messages[idx].copyWith(
          body: updatedMsg.body.isNotEmpty ? updatedMsg.body : trimmed,
          editedAt: updatedMsg.editedAt ?? DateTime.now().toIso8601String(),
          isEdited: true,
          updatedAt: updatedMsg.updatedAt,
        );
      }

      _editingMessage = null;
      _isUpdatingMessage = false;
      notifyListeners();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isUpdatingMessage = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('[ChatController] updateMessage error: $e');
      _errorMessage = ErrorMessages.serverError;
      _isUpdatingMessage = false;
      notifyListeners();
      return false;
    }
  }

  /// Deletes a message via DELETE /messages/{messageId}.
  /// Returns true on success, false on failure.
  Future<bool> deleteMessage(dynamic messageId) async {
    if (_isDeletingMessage) return false;

    _isDeletingMessage = true;
    _deletingMessageId = messageId;
    _errorMessage = null;
    notifyListeners();

    try {
      final socketId = _realtime.socketId;
      final success = await _service.deleteMessage(
        messageId,
        socketId: socketId,
      );

      if (success) {
        final idx = _messages.indexWhere((m) => m.id == messageId);
        if (idx != -1) {
          _messages[idx] = _messages[idx].copyWith(
            deletedAt: DateTime.now().toIso8601String(),
            body: 'This message was deleted',
          );
        }
        if (_replyingTo?.id == messageId) _replyingTo = null;
        if (_editingMessage?.id == messageId) _editingMessage = null;
      }

      _isDeletingMessage = false;
      _deletingMessageId = null;
      notifyListeners();
      return success;
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isDeletingMessage = false;
      _deletingMessageId = null;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('[ChatController] deleteMessage error: $e');
      _errorMessage = ErrorMessages.serverError;
      _isDeletingMessage = false;
      _deletingMessageId = null;
      notifyListeners();
      return false;
    }
  }

  // -------------------------------------------------------------------------
  // Dispose
  // -------------------------------------------------------------------------

  @override
  void dispose() {
    _isDisposed = true;
    for (final timer in _typingUserTimers.values) {
      timer.cancel();
    }
    _typingUserTimers.clear();
    _typingDebounceTimer?.cancel();
    _realtime.unsubscribeProjectChat(projectId);
    super.dispose();
  }
}
