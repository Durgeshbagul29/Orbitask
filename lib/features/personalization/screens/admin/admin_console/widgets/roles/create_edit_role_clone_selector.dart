import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/models/role_model.dart';

/// Dropdown selector to optionally clone permissions from an existing role
class CreateEditRoleCloneSelector extends StatelessWidget {
  final List<RoleModel> roles;
  final RoleModel? selectedClonedRole;
  final ValueChanged<RoleModel?> onCloneSelected;

  const CreateEditRoleCloneSelector({
    super.key,
    required this.roles,
    required this.selectedClonedRole,
    required this.onCloneSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Clone Permissions from Existing Role (Optional)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: c.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<RoleModel?>(
          key: ValueKey(selectedClonedRole?.id),
          initialValue: selectedClonedRole,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: 'Select a role to clone...',
            hintStyle: TextStyle(fontSize: 12.5, color: c.textMuted),
            filled: true,
            fillColor: c.pageBg,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: c.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: c.border),
            ),
          ),
          items: [
            const DropdownMenuItem(
              value: null,
              child: Text('Start from scratch (No clone)'),
            ),
            for (final r in roles)
              DropdownMenuItem(
                value: r,
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: r.badgeColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(r.displayName),
                    const SizedBox(width: 6),
                    Text(
                      '(${r.permissions.length} perms)',
                      style: TextStyle(
                        fontSize: 11,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: onCloneSelected,
        ),
      ],
    );
  }
}
