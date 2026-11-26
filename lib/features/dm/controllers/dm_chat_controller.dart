import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/storage/session_manager.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import '../../chat/models/message_model.dart';
import '../models/dm_conversation_model.dart';
import '../models/dm_message_model.dart';
import '../services/dm_service.dart';

/// Controller managing a single Direct Message chat thread with a partner
class DmChatController extends ChangeNotifier {
  final dynamic partnerId;
  final DmService _service;
  final ScrollController scrollController = ScrollController();

  DmUser? partner;
  String channelName = '';
  List<DmMessageModel> messages = [];

  bool isLoading = true;
  bool isSending = false;
  String? errorMessage;
  Timer? _pollingTimer;

  // Editing state
  DmMessageModel? editingMessage;
  bool get isEditingMessage => editingMessage != null;
  bool isUpdatingMessage = false;

  // Reacting in-flight message IDs
  final Set<int> _reactingMessageIds = {};

  List<DmMessageModel> searchResults = [];
  bool isSearchingHistory = false;
  String searchHistoryQuery = '';

  DmChatController({
    required this.partnerId,
    DmUser? initialPartner,
    DmService? service,
  })  : partner = initialPartner,
        _service = service ?? const DmService();

  int get currentUserId => SessionManager.instance.currentUser?.id ?? 0;

  bool _isDisposed = false;
  bool get isDisposed => _isDisposed;

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _pollingTimer?.cancel();
    scrollController.dispose();
    super.dispose();
  }

  /// Initial load of message history
  Future<void> fetchHistory(
      {bool isRefresh = false, bool shouldScroll = true}) async {
    if (!isRefresh && messages.isEmpty) {
      isLoading = true;
      errorMessage = null;
      notifyListeners();
    }

    try {
      final res = await _service.getDmHistory(partnerId, limit: 40);
      partner = res.partner;
      channelName = res.channelName;

      // Ensure chronological ordering: oldest at top (index 0), newest at bottom
      final sorted = List<DmMessageModel>.from(res.messages);
      sorted.sort((a, b) {
        final aTime = DateTime.tryParse(a.createdAt) ?? DateTime(1970);
        final bTime = DateTime.tryParse(b.createdAt) ?? DateTime(1970);
        return aTime.compareTo(bTime);
      });

      messages = sorted;
      isLoading = false;
      errorMessage = null;
      notifyListeners();

      // Mark unread messages as read
      _service.markAsRead(partnerId);

      if (shouldScroll) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          scrollToBottom(animated: false);
        });
      }
    } on AppException catch (e) {
      isLoading = false;
      errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = 'Failed to load message history. Please try again.';
      notifyListeners();
    }
  }

  /// Starts background polling for new incoming messages
  void startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) async {
      try {
        final res = await _service.getDmHistory(partnerId, limit: 40);
        if (res.messages.length != messages.length) {
          final sorted = List<DmMessageModel>.from(res.messages);
          sorted.sort((a, b) {
            final aTime = DateTime.tryParse(a.createdAt) ?? DateTime(1970);
            final bTime = DateTime.tryParse(b.createdAt) ?? DateTime(1970);
            return aTime.compareTo(bTime);
          });
          messages = sorted;
          notifyListeners();
          _service.markAsRead(partnerId);
        }
      } catch (_) {}
    });
  }

  void stopPolling() {
    _pollingTimer?.cancel();
  }

  /// Smoothly scrolls to bottom of chat
  void scrollToBottom({bool animated = true}) {
    if (!scrollController.hasClients) return;
    final target = scrollController.position.maxScrollExtent;
    if (animated) {
      scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutQuad,
      );
    } else {
      scrollController.jumpTo(target);
    }
  }

  /// Sends a text message
  Future<bool> sendTextMessage(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return false;

    isSending = true;
    notifyListeners();

    try {
      final newMsg = await _service.sendTextMessage(partnerId, body: clean);
      messages.add(newMsg);
      isSending = false;
      notifyListeners();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        scrollToBottom(animated: true);
      });
      return true;
    } on AppException catch (e) {
      isSending = false;
      notifyListeners();
      AppToast.error(e.message);
      return false;
    } catch (e) {
      isSending = false;
      notifyListeners();
      AppToast.error('Failed to send message');
      return false;
    }
  }

  /// Sends a file or image attachment
  Future<bool> sendAttachment(
    String filePath,
    String type, {
    String? body,
    String? mimeType,
  }) async {
    isSending = true;
    notifyListeners();

    try {
      final newMsg = await _service.sendAttachment(
        partnerId,
        filePath: filePath,
        type: type,
        body: body,
        mimeType: mimeType,
      );
      messages.add(newMsg);
      isSending = false;
      notifyListeners();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        scrollToBottom(animated: true);
      });
      return true;
    } on AppException catch (e) {
      isSending = false;
      notifyListeners();
      AppToast.error(e.message);
      return false;
    } catch (e) {
      isSending = false;
      notifyListeners();
      AppToast.error('Failed to upload file');
      return false;
    }
  }

  /// Sends a recorded voice note
  Future<bool> sendVoiceNote(String filePath, String duration) async {
    isSending = true;
    notifyListeners();

    try {
      final newMsg = await _service.sendVoiceNote(
        partnerId,
        filePath: filePath,
        duration: duration,
      );
      messages.add(newMsg);
      isSending = false;
      notifyListeners();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        scrollToBottom(animated: true);
      });
      return true;
    } on AppException catch (e) {
      isSending = false;
      notifyListeners();
      AppToast.error(e.message);
      return false;
    } catch (e) {
      isSending = false;
      notifyListeners();
      AppToast.error('Failed to send voice note');
      return false;
    }
  }

  /// Sends a poll question with options
  Future<bool> sendPoll(String question, List<String> options) async {
    if (question.trim().isEmpty ||
        options.where((o) => o.trim().isNotEmpty).length < 2) {
      AppToast.error('Poll must have a question and at least 2 options');
      return false;
    }

    isSending = true;
    notifyListeners();

    try {
      final newMsg = await _service.sendPoll(
        partnerId,
        question: question.trim(),
        options: options.where((o) => o.trim().isNotEmpty).toList(),
      );
      messages.add(newMsg);
      isSending = false;
      notifyListeners();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        scrollToBottom(animated: true);
      });
      return true;
    } on AppException catch (e) {
      isSending = false;
      notifyListeners();
      AppToast.error(e.message);
      return false;
    } catch (e) {
      isSending = false;
      notifyListeners();
      AppToast.error('Failed to create poll');
      return false;
    }
  }

  /// Votes on a poll option
  Future<void> votePoll(int messageId, int optionIndex) async {
    try {
      await _service.votePoll(messageId, optionIndex);
      // Refresh conversation to update vote counts
      await fetchHistory(isRefresh: true, shouldScroll: false);
    } on AppException catch (e) {
      if (e.message.toLowerCase().contains('not a poll') ||
          e.statusCode == 422) {
        _recordLocalVote(messageId, optionIndex);
      } else {
        AppToast.error(e.message);
      }
    } catch (_) {
      _recordLocalVote(messageId, optionIndex);
    }
  }

  void _recordLocalVote(int messageId, int optionIndex) {
    final idx = messages.indexWhere((m) => m.id == messageId);
    if (idx == -1) return;
    final msg = messages[idx];
    if (msg.metadata == null) return;

    final meta = Map<String, dynamic>.from(msg.metadata!);
    final rawOptions = meta['options'];
    if (rawOptions is List) {
      final opts = <Map<String, dynamic>>[];
      for (int i = 0; i < rawOptions.length; i++) {
        final optMap = rawOptions[i] is Map
            ? Map<String, dynamic>.from(rawOptions[i] as Map)
            : {'text': rawOptions[i].toString(), 'votes': <dynamic>[]};
        final votes = List<dynamic>.from(optMap['votes'] as List? ?? []);
        if (i == optionIndex) {
          if (!votes.contains(currentUserId)) votes.add(currentUserId);
        } else {
          votes.remove(currentUserId);
        }
        optMap['votes'] = votes;
        opts.add(optMap);
      }
      meta['options'] = opts;
      messages[idx] = DmMessageModel(
        id: msg.id,
        senderId: msg.senderId,
        receiverId: msg.receiverId,
        body: msg.body,
        type: 'poll',
        metadata: meta,
        editedAt: msg.editedAt,
        readAt: msg.readAt,
        createdAt: msg.createdAt,
        updatedAt: msg.updatedAt,
        deletedAt: msg.deletedAt,
        fileUrl: msg.fileUrl,
        filePath: msg.filePath,
        sender: msg.sender,
        receiver: msg.receiver,
      );
      notifyListeners();
    }
  }

  /// Starts editing an existing text message
  void startEditing(DmMessageModel msg) {
    editingMessage = msg;
    notifyListeners();
  }

  /// Cancels editing state
  void cancelEditing() {
    editingMessage = null;
    notifyListeners();
  }

  /// Updates an existing direct message body
  Future<bool> updateMessage(int messageId, String newBody) async {
    final trimmed = newBody.trim();
    if (trimmed.isEmpty) return false;
    if (isUpdatingMessage) return false;

    isUpdatingMessage = true;
    errorMessage = null;
    notifyListeners();

    try {
      final updatedMsg = await _service.updateMessage(messageId, body: trimmed);
      final idx = messages.indexWhere((m) => m.id == messageId);
      if (idx != -1) {
        messages[idx] = messages[idx].copyWith(
          body: updatedMsg.body.isNotEmpty ? updatedMsg.body : trimmed,
          editedAt: updatedMsg.editedAt ?? DateTime.now().toIso8601String(),
          updatedAt: updatedMsg.updatedAt,
        );
      }
      editingMessage = null;
      isUpdatingMessage = false;
      notifyListeners();
      return true;
    } on AppException catch (e) {
      errorMessage = e.message;
      isUpdatingMessage = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('[DmChatController] updateMessage error: $e');
      errorMessage = 'Failed to update message';
      isUpdatingMessage = false;
      notifyListeners();
      return false;
    }
  }

  /// Sends or toggles reaction with the selected emoji
  Future<bool> reactMessage(int messageId, String emoji) async {
    if (_reactingMessageIds.contains(messageId)) return false;
    _reactingMessageIds.add(messageId);
    notifyListeners();

    final idx = messages.indexWhere((m) => m.id == messageId);
    final oldMessage = idx != -1 ? messages[idx] : null;

    // 1. Optimistic reaction toggle
    if (oldMessage != null) {
      messages[idx] = _toggleReactionLocally(oldMessage, emoji);
      notifyListeners();
    }

    try {
      final res = await _service.reactMessage(messageId, emoji);
      if (res['success'] == false) {
        final errorMsg =
            res['message']?.toString() ?? 'Failed to update reaction';
        throw AppException(message: errorMsg);
      }

      if (res['data'] is Map<String, dynamic> && idx != -1) {
        final data = res['data'] as Map<String, dynamic>;
        final rawReactions = data['reactions'] ?? data['reactions_summary'];
        if (rawReactions is List) {
          final currentUserName = SessionManager.instance.currentUser?.name;
          final updatedReactions =
              rawReactions.whereType<Map<String, dynamic>>().map((r) {
            final isReactedByMe = r['reacted'] == true ||
                r['reacted_by_me'] == true ||
                r['is_reacted'] == true ||
                (currentUserName != null &&
                    r['users'] is List &&
                    (r['users'] as List).contains(currentUserName));
            return MessageReaction(
              emoji: r['emoji']?.toString() ?? '👍',
              count: r['count'] is int
                  ? r['count']
                  : int.tryParse(r['count']?.toString() ?? '1') ?? 1,
              reactedByMe: isReactedByMe,
            );
          }).toList();
          messages[idx] = messages[idx].copyWith(reactions: updatedReactions);
          notifyListeners();
        }
      }
      return true;
    } catch (e) {
      // Revert optimistic update on error
      if (oldMessage != null && idx != -1) {
        messages[idx] = oldMessage;
        notifyListeners();
      }
      rethrow;
    } finally {
      _reactingMessageIds.remove(messageId);
      notifyListeners();
    }
  }

  DmMessageModel _toggleReactionLocally(
      DmMessageModel message, String emoji) {
    final existingReactions = List<MessageReaction>.from(message.reactions);
    final reactionIndex =
        existingReactions.indexWhere((r) => r.emoji == emoji);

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
        // User adding reaction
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

  /// Deletes a direct message
  Future<bool> deleteMessage(int messageId) async {
    try {
      await _service.deleteMessage(messageId);
      // Remove locally or mark as deleted
      final index = messages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        messages.removeAt(index);
        if (editingMessage?.id == messageId) {
          editingMessage = null;
        }
        notifyListeners();
      }
      AppToast.success('Message deleted');
      return true;
    } on AppException catch (e) {
      AppToast.error(e.message);
      return false;
    } catch (_) {
      AppToast.error('Failed to delete message');
      return false;
    }
  }

  /// Searches conversation history via backend API
  /// GET {{baseUrl}}/dm/{{userId}}/search?q={{query}}
  Future<void> searchHistory(String query) async {
    final clean = query.trim();
    searchHistoryQuery = clean;
    if (clean.isEmpty) {
      searchResults = [];
      isSearchingHistory = false;
      notifyListeners();
      return;
    }

    isSearchingHistory = true;
    notifyListeners();

    try {
      final results =
          await _service.searchConversationHistory(partnerId, query: clean);
      searchResults = results;
      isSearchingHistory = false;
      notifyListeners();
    } catch (e) {
      isSearchingHistory = false;
      notifyListeners();
    }
  }

  /// Clears in-chat search query and results
  void clearHistorySearch() {
    searchHistoryQuery = '';
    searchResults = [];
    isSearchingHistory = false;
    notifyListeners();
  }
}
