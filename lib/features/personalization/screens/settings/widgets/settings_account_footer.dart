import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Session sign-out action tile and application version footer
class SettingsAccountFooter extends StatelessWidget {
  final VoidCallback onSignOut;

  const SettingsAccountFooter({
    super.key,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      children: [
        // Sign Out Tile
        Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border.withValues(alpha: 0.7)),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.dangerSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.logout_rounded, color: c.danger, size: 18),
            ),
            title: Text(
              'Sign Out of ProjectChat',
              style: TextStyle(
                color: c.danger,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
            subtitle: Text(
              'Safely end active session on this device',
              style: TextStyle(color: c.textMuted, fontSize: 11.5),
            ),
            trailing: Icon(Icons.chevron_right_rounded,
                color: c.danger.withValues(alpha: 0.6), size: 20),
            onTap: onSignOut,
          ),
        ),
        const SizedBox(height: 18),

        // App Version
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: c.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'ProjectChat v1.0.0 • Production Build',
              style: TextStyle(
                fontSize: 11.5,
                color: c.textMuted.withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
