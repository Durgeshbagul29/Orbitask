import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// User account status switch for Add/Edit User screen
class AddEditUserStatusSwitch extends StatelessWidget {
  final bool isActive;
  final ValueChanged<bool> onChanged;

  const AddEditUserStatusSwitch({
    super.key,
    required this.isActive,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      activeTrackColor: c.accent,
      value: isActive,
      onChanged: onChanged,
      title: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? c.accent : c.textFaint,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isActive
                ? 'User Status: Active'
                : 'User Status: Inactive / Suspended',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isActive ? c.accentStrong : c.textPrimary,
            ),
          ),
        ],
      ),
      subtitle: Text(
        isActive
            ? 'User can log in and access workspace'
            : 'Account access is temporarily suspended',
        style: TextStyle(fontSize: 12, color: c.textMuted),
      ),
    );
  }
}
