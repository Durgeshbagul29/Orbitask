import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Empty state widget when there are no notifications
class NotificationEmptyState extends StatelessWidget {
  final bool isFilteredUnread;
  final VoidCallback onRefresh;

  const NotificationEmptyState({
    super.key,
    required this.isFilteredUnread,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: c.accentSoft,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                isFilteredUnread
                    ? Icons.done_all_rounded
                    : Icons.notifications_none_rounded,
                size: 38,
                color: c.accent,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isFilteredUnread
                  ? "You're all caught up!"
                  : 'No notifications yet',
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isFilteredUnread
                  ? 'There are no unread notifications waiting for your attention.'
                  : "When you receive messages, mentions, task updates, or announcements, they'll appear here.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 13.5,
                color: c.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: c.accent,
                side: BorderSide(color: c.accent.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text(
                'Refresh Feed',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              onPressed: onRefresh,
            ),
          ],
        ),
      ),
    );
  }
}
