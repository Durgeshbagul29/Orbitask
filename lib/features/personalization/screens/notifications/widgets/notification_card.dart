import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/project/screens/dm/dm_chat/dm_chat_screen.dart';
import '../../../../project/models/dm_conversation_model.dart';
import '../../../../project/screens/project_details/project_details_screen.dart';
import '../../../models/notification_model.dart';
import 'notification_icon.dart';

/// Interactive notification list item with read/unread visual styling and smart internal link navigation
class NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  String _formatRelativeTime(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return '$mins min${mins > 1 ? 's' : ''} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours hour${hours > 1 ? 's' : ''} ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      final monthName = months[date.month - 1];
      return '$monthName ${date.day}';
    }
  }

  Color _parseHex(String? hex, Color fallback) {
    if (hex == null || hex.isEmpty) return fallback;
    try {
      final clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) {
        return Color(int.parse('FF$clean', radix: 16));
      } else if (clean.length == 8) {
        return Color(int.parse(clean, radix: 16));
      }
    } catch (_) {}
    return fallback;
  }

  void _handleLinkNavigation(BuildContext context) {
    final link = notification.link;
    if (link == null || link.trim().isEmpty) return;

    try {
      final uri = Uri.tryParse(link);
      final path = uri?.path ?? link;

      // 1. Matches /dm/{userId}
      final dmMatch = RegExp(r'/dm/(\d+)').firstMatch(path);
      if (dmMatch != null) {
        final userId = int.tryParse(dmMatch.group(1) ?? '');
        if (userId != null) {
          // Extract sender name from title if available (e.g. "New DM from Arjun Mehta")
          String name = 'Direct Message';
          if (notification.title.toLowerCase().contains('from ')) {
            name = notification.title
                .split(RegExp('from ', caseSensitive: false))
                .last
                .trim();
          }

          final initials = name.isNotEmpty ? name[0].toUpperCase() : 'U';
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DmChatScreen(
                userId: userId,
                initialPartner: DmUser(
                  id: userId,
                  name: name,
                  username: name.toLowerCase().replaceAll(' ', ''),
                  initials: initials,
                  avatarColor: '#6D5BD0',
                  status: 'online',
                  role: 'member',
                ),
              ),
            ),
          );
          return;
        }
      }

      // 2. Matches /projects/{projectId}
      final projectMatch = RegExp(r'/projects/(\d+)').firstMatch(path);
      if (projectMatch != null) {
        final projId = int.tryParse(projectMatch.group(1) ?? '');
        if (projId != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProjectDetailsScreen(
                projectId: projId,
                projectName: notification.project?.name,
              ),
            ),
          );
          return;
        }
      }
    } catch (e) {
      debugPrint('[NotificationCard] navigation error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isUnread = notification.isUnread;
    final project = notification.project;
    final projectColor = _parseHex(project?.color, c.accent);

    return InkWell(
      onTap: () {
        onTap();
        _handleLinkNavigation(context);
      },
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isUnread ? c.accentSoft.withValues(alpha: 0.3) : c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isUnread
                ? c.accent.withValues(alpha: 0.3)
                : c.border.withValues(alpha: 0.5),
            width: isUnread ? 1.2 : 0.8,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            NotificationIcon(type: notification.type, size: 40),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Unread indicator dot
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 13.5,
                            fontWeight:
                                isUnread ? FontWeight.w700 : FontWeight.w600,
                            color: c.textPrimary,
                            height: 1.3,
                          ),
                        ),
                      ),
                      if (isUnread) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(top: 4),
                          decoration: BoxDecoration(
                            color: c.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),

                  // Body
                  if (notification.body.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      notification.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 13,
                        color: c.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],

                  const SizedBox(height: 8),

                  // Footer: Project pill (if available) + Relative Time
                  Row(
                    children: [
                      if (project != null && project.name.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: projectColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: projectColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 130),
                                child: Text(
                                  project.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: projectColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        _formatRelativeTime(notification.createdAt),
                        style: TextStyle(
                          fontSize: 11,
                          color: c.textFaint,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
