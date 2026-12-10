import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/models/role_model.dart';

import '../../../../../../data/models/user.dart';

/// Role selector segmented button & dynamic system-scoped RBAC role picker for Add/Edit User screen
class AddEditUserRoleSelector extends StatelessWidget {
  final UserRole selectedRole;
  final String? customRole;
  final List<RoleModel> systemRoles;
  final bool isLoadingRoles;
  final ValueChanged<UserRole> onRoleChanged;
  final ValueChanged<String?> onCustomRoleChanged;

  const AddEditUserRoleSelector({
    super.key,
    required this.selectedRole,
    this.customRole,
    this.systemRoles = const [],
    this.isLoadingRoles = false,
    required this.onRoleChanged,
    required this.onCustomRoleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Only system-scoped custom roles can be assigned as a user's system role.
    final customRoles = systemRoles
        .where((r) => r.scope.toLowerCase() == 'system' && !r.isSystem)
        .toList();

    final isUsingCustomRole = customRole != null && customRole!.isNotEmpty;
    final hasMatchingCustomRole =
        isUsingCustomRole && customRoles.any((cr) => cr.name == customRole);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Account Role *',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.textMuted,
              ),
            ),
            if (isUsingCustomRole)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: c.accent.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Custom RBAC Role Active',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: c.accent,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SegmentedButton<UserRole>(
          segments: [
            ButtonSegment(
              value: UserRole.admin,
              icon: const Icon(Icons.admin_panel_settings_outlined, size: 16),
              label: Text(UserRole.admin.label),
            ),
            ButtonSegment(
              value: UserRole.manager,
              icon: const Icon(Icons.manage_accounts_outlined, size: 16),
              label: Text(UserRole.manager.label),
            ),
            ButtonSegment(
              value: UserRole.employee,
              icon: const Icon(Icons.person_outline_rounded, size: 16),
              label: Text(UserRole.employee.label),
            ),
          ],
          selected: isUsingCustomRole ? {} : {selectedRole},
          emptySelectionAllowed: true,
          onSelectionChanged: (set) {
            if (set.isNotEmpty) {
              onCustomRoleChanged(null);
              onRoleChanged(set.first);
            }
          },
        ),

        if (isLoadingRoles && customRoles.isEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 8),
              Text(
                'Loading system roles...',
                style: TextStyle(fontSize: 12, color: c.textMuted),
              ),
            ],
          ),
        ] else if (customRoles.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            'Or Assign Dynamic Custom Role:',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: c.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String?>(
            key: ValueKey(hasMatchingCustomRole ? customRole : 'standard'),
            initialValue: hasMatchingCustomRole ? customRole : null,
            isExpanded: true,
            decoration: InputDecoration(
              hintText: 'Select custom RBAC role...',
              hintStyle: TextStyle(fontSize: 12, color: c.textMuted),
              filled: true,
              fillColor: c.pageBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                child: Text('Standard Role (Admin / Manager / Employee)'),
              ),
              for (final cr in customRoles)
                DropdownMenuItem(
                  value: cr.name,
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: cr.badgeColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(cr.displayName),
                      const SizedBox(width: 6),
                      Text(
                        '(${cr.permissions.length} perms)',
                        style: TextStyle(fontSize: 11, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
            ],
            onChanged: (val) {
              onCustomRoleChanged(val);
              if (val != null) {
                onRoleChanged(UserRole.employee);
              }
            },
          ),
        ],
      ],
    );
  }
}
