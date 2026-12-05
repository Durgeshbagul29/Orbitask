import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

class TaskDetailsTabBar extends StatelessWidget {
  final int selectedTab;
  final int commentsCount;
  final int activityLogsCount;
  final ValueChanged<int> onTabChanged;

  const TaskDetailsTabBar({
    super.key,
    required this.selectedTab,
    required this.commentsCount,
    required this.activityLogsCount,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              label: 'Comments ($commentsCount)',
              icon: Icons.chat_bubble_outline_rounded,
              isSelected: selectedTab == 0,
              onTap: () => onTabChanged(0),
            ),
          ),
          Expanded(
            child: _TabButton(
              label: 'Activity Logs ($activityLogsCount)',
              icon: Icons.history_rounded,
              isSelected: selectedTab == 1,
              onTap: () => onTabChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? c.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? c.accentStrong : c.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? c.accentStrong : c.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
