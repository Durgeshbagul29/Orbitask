import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/section_card.dart';
import 'package:projectchat/features/personalization/models/dashboard_model.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_user_avatar.dart';
import 'package:projectchat/features/personalization/screens/dashboard/widgets/dashboard_utils.dart';
import 'package:projectchat/features/project/screens/dm/dm_chat/dm_chat_screen.dart';
import 'package:projectchat/features/project/screens/dm/dm_conversations/dm_conversations_screen.dart';

/// Recent direct messages preview list with navigation to DM conversations and chats.
class DashboardRecentDmsSection extends StatelessWidget {
  final List<DashboardRecentDm> dms;

  const DashboardRecentDmsSection({
    super.key,
    required this.dms,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SectionCard(
      title: 'Recent Direct Messages',
      trailing: TextButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DmConversationsScreen()),
          );
        },
        icon: const Icon(Icons.arrow_forward_rounded, size: 14),
        label: const Text('Open Chat',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        ),
      ),
      child: Column(
        children: dms.take(3).map((dm) {
          final u = dm.otherUser;
          final avatarColor =
              parseDashboardHexColor(u.avatarColor ?? '#00B8A9', c.accent);

          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DmChatScreen(userId: u.id),
                ),
              );
            },
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
              child: Row(
                children: [
                  DashboardUserAvatar(
                    name: u.name,
                    initials: u.initials,
                    avatarUrl: u.avatarUrl,
                    bgColor: avatarColor,
                    radius: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          u.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dm.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12,
                              color: dm.unread ? c.textPrimary : c.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dm.time,
                    style: TextStyle(fontSize: 10.5, color: c.textMuted),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
