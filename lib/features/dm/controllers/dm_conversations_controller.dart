import 'package:flutter/material.dart';
import '../../../core/error/app_exception.dart';
import '../models/dm_conversation_model.dart';
import '../services/dm_service.dart';

/// Controller managing the DM Conversations list and local search filtering
class DmConversationsController extends ChangeNotifier {
  final DmService _service;

  DmConversationsController({DmService? service})
      : _service = service ?? const DmService();

  List<DmConversationModel> _conversations = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<DmConversationModel> get conversations => _conversations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  /// Returns filtered list based on search query (name, username, title)
  List<DmConversationModel> get filteredConversations {
    if (_searchQuery.trim().isEmpty) {
      return _conversations;
    }
    final q = _searchQuery.toLowerCase().trim();
    return _conversations.where((conv) {
      final name = conv.user.name.toLowerCase();
      final username = conv.user.username.toLowerCase();
      final title = conv.user.title?.toLowerCase() ?? '';
      return name.contains(q) || username.contains(q) || title.contains(q);
    }).toList();
  }

  /// Total unread message count across all conversations
  int get totalUnreadCount {
    return _conversations.fold<int>(0, (sum, conv) => sum + conv.unreadCount);
  }

  /// Updates local search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Clears search query
  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  /// Fetches conversations from API
  Future<void> fetchConversations({bool isRefresh = false}) async {
    if (!isRefresh && _conversations.isEmpty) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final list = await _service.getConversations();
      _conversations = list;
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } on AppException catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load conversations. Please try again.';
      notifyListeners();
    }
  }

  /// Updates or marks conversation as read locally
  void markConversationAsRead(int partnerId) {
    final index = _conversations.indexWhere((c) => c.user.id == partnerId);
    if (index != -1 && _conversations[index].unreadCount > 0) {
      _conversations[index] = _conversations[index].copyWith(unreadCount: 0);
      notifyListeners();
    }
  }
}
