import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../controllers/dm_conversations_controller.dart';
import 'widgets/dm_conversation_tile.dart';
import '../widgets/dm_shimmer_loader.dart';
import '../dm_chat/dm_chat_screen.dart';

/// Production-ready Direct Messages (DM) Conversations List Screen
/// Consumes GET {{baseUrl}}/dm/conversations
class DmConversationsScreen extends StatefulWidget {
  const DmConversationsScreen({super.key});

  @override
  State<DmConversationsScreen> createState() => _DmConversationsScreenState();
}

class _DmConversationsScreenState extends State<DmConversationsScreen> {
  late final DmConversationsController _controller;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _controller = DmConversationsController();
    _controller.fetchConversations();
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openChat(int userId, dynamic user) {
    _controller.markConversationAsRead(userId);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DmChatScreen(
          userId: userId,
          initialPartner: user,
        ),
      ),
    ).then((_) {
      if (mounted) {
        _controller.fetchConversations(isRefresh: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final conversations = _controller.filteredConversations;
        final unreadCount = _controller.totalUnreadCount;

        return Scaffold(
          backgroundColor: c.pageBg,
          appBar: AppBar(
            backgroundColor: c.surface,
            elevation: 0,
            leading: Navigator.canPop(context)
                ? IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: c.textPrimary,
                      size: 18,
                    ),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            titleSpacing: Navigator.canPop(context) ? 0 : 16,
            title: _isSearching
                ? TextField(
                    controller: _searchController,
                    autofocus: true,
                    style: TextStyle(color: c.textPrimary, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Search people or direct messages...',
                      hintStyle: TextStyle(color: c.textMuted, fontSize: 14),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    onChanged: (val) => _controller.setSearchQuery(val),
                  )
                : Row(
                    children: [
                      Text(
                        'Direct Messages',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: c.textPrimary,
                        ),
                      ),
                      if (unreadCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: c.accent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
            actions: [
              IconButton(
                icon: Icon(
                  _isSearching ? Icons.close_rounded : Icons.search_rounded,
                  color: c.textPrimary,
                  size: 22,
                ),
                tooltip: _isSearching ? 'Close search' : 'Search conversations',
                onPressed: () {
                  setState(() {
                    _isSearching = !_isSearching;
                    if (!_isSearching) {
                      _searchController.clear();
                      _controller.clearSearch();
                    }
                  });
                },
              ),
              IconButton(
                icon: Icon(Icons.refresh_rounded, color: c.textMuted, size: 22),
                tooltip: 'Refresh',
                onPressed: () =>
                    _controller.fetchConversations(isRefresh: true),
              ),
            ],
          ),
          body: _buildBody(c, conversations),
        );
      },
    );
  }

  Widget _buildBody(AppColors c, List conversations) {
    if (_controller.isLoading) {
      return const DmShimmerLoader(itemCount: 8);
    }

    if (_controller.errorMessage != null && conversations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: c.dangerSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.error_outline_rounded,
                    color: c.danger, size: 30),
              ),
              const SizedBox(height: 16),
              Text(
                'Failed to load messages',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Sora',
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _controller.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textMuted),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => _controller.fetchConversations(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (conversations.isEmpty) {
      final isSearching = _controller.searchQuery.isNotEmpty;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isSearching
                      ? Icons.search_off_rounded
                      : Icons.chat_bubble_outline_rounded,
                  color: c.accent,
                  size: 32,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                isSearching
                    ? 'No matching people found'
                    : 'No direct conversations yet',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Sora',
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isSearching
                    ? 'Try searching with a different name or job title'
                    : 'Start a direct chat with your team members to collaborate on tasks',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: c.accent,
      onRefresh: () => _controller.fetchConversations(isRefresh: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.only(
          top: 6,
          bottom: 24 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: conversations.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          thickness: 1,
          indent: 76,
          endIndent: 16,
          color: c.border.withValues(alpha: 0.5),
        ),
        itemBuilder: (context, index) {
          final conv = conversations[index];
          return DmConversationTile(
            conversation: conv,
            onTap: () => _openChat(conv.user.id, conv.user),
          );
        },
      ),
    );
  }
}
