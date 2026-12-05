import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

class TaskDetailsQuickActionsBar extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onLogTime;
  final VoidCallback onChangeStatus;
  final VoidCallback onDelete;

  const TaskDetailsQuickActionsBar({
    super.key,
    required this.onEdit,
    required this.onLogTime,
    required this.onChangeStatus,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _QuickActionButton(
            icon: Icons.edit_outlined,
            label: 'Edit',
            color: c.accent,
            onTap: onEdit,
          ),
          Container(width: 1, height: 26, color: c.border),
          _QuickActionButton(
            icon: Icons.timer_outlined,
            label: 'Log Time',
            color: const Color(0xFF3B82F6),
            onTap: onLogTime,
          ),
          Container(width: 1, height: 26, color: c.border),
          _QuickActionButton(
            icon: Icons.published_with_changes_rounded,
            label: 'Status',
            color: const Color(0xFF10B981),
            onTap: onChangeStatus,
          ),
          Container(width: 1, height: 26, color: c.border),
          _QuickActionButton(
            icon: Icons.delete_outline_rounded,
            label: 'Delete',
            color: const Color(0xFFEF4444),
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
