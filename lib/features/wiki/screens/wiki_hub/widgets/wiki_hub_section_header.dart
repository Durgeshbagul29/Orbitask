import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Section header with leading icon and title used across the Wiki Hub.
class WikiHubSectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const WikiHubSectionHeader({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Row(
      children: [
        Icon(icon, size: 16, color: c.accent),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
