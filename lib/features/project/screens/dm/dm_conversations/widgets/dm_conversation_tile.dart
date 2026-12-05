import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../../models/dm_conversation_model.dart';

/// Conversation Tile for the Direct Messages List Screen
class DmConversationTile extends StatelessWidget {
  final DmConversationModel conversation;
  final VoidCallback onTap;

  const DmConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  Color _parseHexColor(String? hexString, Color fallback) {
    if (hexString == null || hexString.isEmpty) return fallback;
    var hex = hexString.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    try {
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return fallback;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase().trim()) {
      case 'available':
      case 'online':
        return const Color(0xFF10B981); // Emerald
      case 'busy':
      case 'dnd':
      case 'in_meeting':
        return const Color(0xFFEF4444); // Red
      case 'away':
      case 'idle':
        return const Color(0xFFF59E0B); // Amber
      default:
        return const Color(0xFF9CA3AF); // Grey
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final user = conversation.user;
    final lastMsg = conversation.lastMessage;
    final hasUnread = conversation.unreadCount > 0;
    final avatarBg = _parseHexColor(user.avatarColor, c.accent);
    final statusColor = _getStatusColor(user.status);

    return InkWell(
      onTap: onTap,
      splashColor: c.accentSoft.withValues(alpha: 0.5),
      highlightColor: c.accentSoft.withValues(alpha: 0.2),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Avatar with Online Status Indicator
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: avatarBg,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: avatarBg.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: user.avatarUrl != null && user.avatarUrl!.isNotEmpty
                        ? Image.network(
                            user.avatarUrl!,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Center(
                              child: Text(
                                user.initials,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  fontFamily: 'Sora',
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              user.initials,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                fontFamily: 'Sora',
                              ),
                            ),
                          ),
                  ),
                ),
                // Status Badge Dot
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.surface, width: 2.2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),

            // Content details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                user.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: hasUnread
                                      ? FontWeight.w800
                                      : FontWeight.w700,
                                  fontFamily: 'Sora',
                                  color: c.textPrimary,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                            if (user.role.isNotEmpty &&
                                user.role != 'employee') ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: c.accentSoft,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  user.role.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: c.accent,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Time string
                      if (lastMsg != null && lastMsg.time.isNotEmpty)
                        Text(
                          lastMsg.time,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight:
                                hasUnread ? FontWeight.w700 : FontWeight.w500,
                            color: hasUnread ? c.accent : c.textMuted,
                          ),
                        ),
                    ],
                  ),
                  if (user.title != null && user.title!.isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(
                      user.title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: c.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 3),

                  // Last message preview & unread badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lastMsg != null
                              ? lastMsg.formattedPreview
                              : 'Start a conversation',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontStyle: lastMsg == null
                                ? FontStyle.italic
                                : FontStyle.normal,
                            fontWeight:
                                hasUnread ? FontWeight.w600 : FontWeight.normal,
                            color: hasUnread
                                ? c.textPrimary
                                : (lastMsg == null
                                    ? c.textMuted.withValues(alpha: 0.8)
                                    : c.textMuted),
                          ),
                        ),
                      ),
                      if (hasUnread) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: c.accent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            conversation.unreadCount > 99
                                ? '99+'
                                : '${conversation.unreadCount}',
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
