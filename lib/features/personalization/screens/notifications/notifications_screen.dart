import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../controllers/notifications_controller.dart';
import 'widgets/notification_card.dart';
import 'widgets/notification_empty_state.dart';
import 'widgets/notification_shimmer.dart';

/// Full-screen Notifications Screen consuming live GET {{baseUrl}}/notifications?unread_only=0
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationsController _controller = NotificationsController.instance;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerUpdate);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.fetchNotifications();
      }
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    // Load next page when reaching within 200px of bottom
    if (currentScroll >= (maxScroll - 200)) {
      if (_controller.hasMore && !_controller.isLoadingMore) {
        _controller.loadMore();
      }
    }
  }

  Future<void> _handleMarkAllRead() async {
    if (_controller.unreadCount == 0) return;
    await _controller.markAllAsRead();
    AppToast.success('All notifications marked as read');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final unreadCount = _controller.unreadCount;

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            const Text(
              'Notifications',
              style: TextStyle(
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            if (unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                decoration: BoxDecoration(
                  color: c.accent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$unreadCount',
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (unreadCount > 0)
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: c.accent,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              icon: const Icon(Icons.done_all_rounded, size: 18),
              label: const Text(
                'Mark all read',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              onPressed: _handleMarkAllRead,
            ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded, size: 20),
            onPressed: () => _controller.fetchNotifications(isRefresh: true),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs (All / Unread)
          Container(
            color: c.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip(
                  label: 'All (${_controller.allNotifications.length})',
                  isSelected: !_controller.filterUnreadOnly,
                  onTap: () => _controller.setFilterUnreadOnly(false),
                  c: c,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Unread ($unreadCount)',
                  isSelected: _controller.filterUnreadOnly,
                  onTap: () => _controller.setFilterUnreadOnly(true),
                  c: c,
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Main Content
          Expanded(
            child: _buildContent(c),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required AppColors c,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? c.accent : c.pageBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? c.accent : c.border.withValues(alpha: 0.6),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : c.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(AppColors c) {
    if (_controller.isLoading && _controller.allNotifications.isEmpty) {
      return const NotificationShimmer();
    }

    if (_controller.hasError && _controller.allNotifications.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off_rounded, size: 48, color: c.danger),
              const SizedBox(height: 14),
              const Text(
                'Unable to load notifications',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _controller.errorMessage ??
                    'Please check your connection and try again.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textMuted),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try Again'),
                onPressed: () => _controller.fetchNotifications(),
              ),
            ],
          ),
        ),
      );
    }

    final notifications = _controller.notifications;

    if (notifications.isEmpty) {
      return NotificationEmptyState(
        isFilteredUnread: _controller.filterUnreadOnly,
        onRefresh: () => _controller.fetchNotifications(isRefresh: true),
      );
    }

    return RefreshIndicator(
      color: c.accent,
      onRefresh: () => _controller.fetchNotifications(isRefresh: true),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: notifications.length + (_controller.hasMore ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          if (index == notifications.length) {
            // Loading more spinner at bottom
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: c.accent,
                  ),
                ),
              ),
            );
          }

          final notification = notifications[index];
          return NotificationCard(
            notification: notification,
            onTap: () => _controller.markAsRead(notification),
          );
        },
      ),
    );
  }
}
