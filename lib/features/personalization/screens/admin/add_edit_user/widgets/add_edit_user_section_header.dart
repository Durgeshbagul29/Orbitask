import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Section header with icon and title for Add/Edit User screen
class AddEditUserSectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const AddEditUserSectionHeader({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.accentStrong),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
