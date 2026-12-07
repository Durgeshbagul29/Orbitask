import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/auth/models/user_model.dart';

import 'profile_section_card.dart';

/// Card displaying personal and account information with copy-to-clipboard actions.
class ProfileInfoCard extends StatelessWidget {
  final UserModel user;
  final void Function(String text, String label) onCopy;

  const ProfileInfoCard({
    super.key,
    required this.user,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      icon: Icons.badge_outlined,
      title: 'Account Information',
      children: [
        _ProfileInfoTile(
          icon: Icons.email_outlined,
          title: 'Email Address',
          value: user.email.isNotEmpty ? user.email : 'Not specified',
          badge: 'Verified',
          onCopy: () => onCopy(user.email, 'Email address'),
        ),
        _ProfileInfoTile(
          icon: Icons.phone_outlined,
          title: 'Phone Number',
          value: user.phone.isNotEmpty ? user.phone : 'Not provided',
          onCopy: user.phone.isNotEmpty
              ? () => onCopy(user.phone, 'Phone number')
              : null,
        ),
        _ProfileInfoTile(
          icon: Icons.tag_rounded,
          title: 'User ID',
          value: '#${user.id}',
          onCopy: () => onCopy('${user.id}', 'User ID'),
        ),
        _ProfileInfoTile(
          icon: Icons.security_outlined,
          title: 'Security Role',
          value: user.role.toUpperCase(),
        ),
      ],
    );
  }
}

class _ProfileInfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? badge;
  final VoidCallback? onCopy;

  const _ProfileInfoTile({
    required this.icon,
    required this.title,
    required this.value,
    this.badge,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: c.accentSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: c.accent),
      ),
      title: Text(
        title,
        style: TextStyle(fontSize: 12, color: c.textMuted),
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withAlpha(20),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF059669),
                ),
              ),
            ),
          ],
        ],
      ),
      trailing: onCopy != null
          ? IconButton(
              icon: Icon(Icons.copy_rounded, size: 16, color: c.textMuted),
              tooltip: 'Copy',
              onPressed: onCopy,
            )
          : null,
    );
  }
}
