import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/screens/settings/settings_screen.dart';

import 'profile_section_card.dart';

/// Card containing security actions such as password change and sign out.
class ProfileSecurityCard extends StatelessWidget {
  final VoidCallback onSignOut;

  const ProfileSecurityCard({super.key, required this.onSignOut});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ProfileSectionCard(
      icon: Icons.shield_outlined,
      title: 'Security & Session',
      children: [
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: c.accentSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.lock_reset_rounded, size: 18, color: c.accent),
          ),
          title: const Text(
            'Change Password',
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            'Update your authentication credentials',
            style: TextStyle(fontSize: 11, color: c.textMuted),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: c.textMuted,
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SettingsScreen(initialTabIndex: 2),
              ),
            );
          },
        ),
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: c.danger.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.logout_rounded, size: 18, color: c.danger),
          ),
          title: Text(
            'Sign Out',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: c.danger,
            ),
          ),
          subtitle: Text(
            'Terminate active session on this device',
            style: TextStyle(fontSize: 11, color: c.textMuted),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: c.danger.withAlpha(140),
          ),
          onTap: onSignOut,
        ),
      ],
    );
  }
}
