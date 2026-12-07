import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/screens/admin/admin_console/admin_console_screen.dart';
import 'package:projectchat/features/personalization/screens/notifications/notifications_screen.dart';
import 'package:projectchat/features/personalization/screens/settings/settings_screen.dart';
import 'package:projectchat/features/project/screens/dm/dm_conversations/dm_conversations_screen.dart';
import 'package:projectchat/features/wiki/screens/wiki_hub/wiki_hub_screen.dart';

import 'profile_section_card.dart';

/// Quick navigation hub card for workspace features and admin console.
class ProfileWorkspaceCard extends StatelessWidget {
  final bool isAdmin;

  const ProfileWorkspaceCard({super.key, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      icon: Icons.hub_outlined,
      title: 'Workspace Hub',
      children: [
        _ProfileNavigationTile(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'Direct Messages',
          subtitle: 'Chat with team members one-on-one',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DmConversationsScreen(),
              ),
            );
          },
        ),
        _ProfileNavigationTile(
          icon: Icons.notifications_none_rounded,
          title: 'Notifications Center',
          subtitle: 'Live alerts, task assignments & system events',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationsScreen(),
              ),
            );
          },
        ),
        _ProfileNavigationTile(
          icon: Icons.auto_stories_outlined,
          title: 'Knowledge Base & Wiki',
          subtitle: 'Explore documentation, architecture & guides',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WikiHubScreen()),
            );
          },
        ),
        _ProfileNavigationTile(
          icon: Icons.tune_rounded,
          title: 'Preferences & Display',
          subtitle: 'Theme modes, task boards, and notification channels',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SettingsScreen(initialTabIndex: 1),
              ),
            );
          },
        ),
        if (isAdmin)
          _ProfileNavigationTile(
            icon: Icons.admin_panel_settings_outlined,
            title: 'Admin Console',
            subtitle: 'Manage organization users, roles & system audit logs',
            highlight: true,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminConsoleScreen(),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _ProfileNavigationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlight;

  const _ProfileNavigationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: highlight ? c.accent : c.accentSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: highlight ? Colors.white : c.accent,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: highlight ? c.accentStrong : null,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 11, color: c.textMuted),
      ),
      trailing:
          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: c.textMuted),
      onTap: onTap,
    );
  }
}
