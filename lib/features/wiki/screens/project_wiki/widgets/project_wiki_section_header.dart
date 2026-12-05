import 'package:flutter/material.dart';

/// Reusable colored section header with leading icon, used in Project Wiki.
class ProjectWikiSectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const ProjectWikiSectionHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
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
