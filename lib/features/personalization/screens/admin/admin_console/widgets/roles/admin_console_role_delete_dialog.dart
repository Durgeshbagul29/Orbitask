import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/models/role_model.dart';

/// Confirmation dialog for safely deleting a custom role
class AdminConsoleRoleDeleteDialog extends StatelessWidget {
  final RoleModel role;

  const AdminConsoleRoleDeleteDialog({super.key, required this.role});

  static Future<bool?> show(BuildContext context, RoleModel role) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AdminConsoleRoleDeleteDialog(role: role),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AlertDialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      title: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: c.danger, size: 24),
          const SizedBox(width: 8),
          const Text(
            'Delete Role',
            style: TextStyle(fontFamily: 'Sora', fontSize: 16),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Are you sure you want to delete "${role.displayName}"?',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            'All users currently assigned to this role (${role.usersCount} members) will be automatically reassigned back to Employee.',
            style: TextStyle(fontSize: 12.5, color: c.textMuted),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: c.danger,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete Role'),
        ),
      ],
    );
  }
}
