import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/storage/session_manager.dart';
import 'package:sarachat/core/utils/app_toast.dart';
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

  @override
  void dispose() {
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
  Future<bool> sendAttachment(String filePath, String type,
      {String? body}) async {
    isSending = true;
    notifyListeners();

    try {
      final newMsg = await _service.sendAttachment(
        partnerId,
        filePath: filePath,
        type: type,
        body: body,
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
      AppToast.error(e.message);
    } catch (_) {
      AppToast.error('Failed to register vote');
    }
  }

  /// Deletes a direct message
  Future<bool> deleteMessage(int messageId) async {
    try {
      await _service.deleteMessage(messageId);
      // Remove locally or mark as deleted
      final index = messages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        messages.removeAt(index);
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
