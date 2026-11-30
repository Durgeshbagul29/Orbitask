import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/models/permission_model.dart';

/// Category-grouped permission checkboxes selector for role creation
class CreateEditRolePermissionsSelector extends StatelessWidget {
  final Map<String, List<PermissionModel>> permissionsByCategory;
  final Set<String> selectedPermissions;
  final ValueChanged<String> onTogglePermission;
  final VoidCallback onSelectAll;
  final VoidCallback onClearAll;

  const CreateEditRolePermissionsSelector({
    super.key,
    required this.permissionsByCategory,
    required this.selectedPermissions,
    required this.onTogglePermission,
    required this.onSelectAll,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Permissions (${selectedPermissions.length} selected)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            Row(
              children: [
                TextButton(
                  onPressed: onSelectAll,
                  child: const Text('Select All', style: TextStyle(fontSize: 11)),
                ),
                TextButton(
                  onPressed: onClearAll,
                  child: const Text('Clear', style: TextStyle(fontSize: 11)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (permissionsByCategory.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.pageBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.border),
            ),
            child: const Center(
              child: Text(
                'No permissions loaded in catalog.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: c.pageBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.border),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: permissionsByCategory.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: c.border),
              itemBuilder: (context, idx) {
                final entry = permissionsByCategory.entries.elementAt(idx);
                final cat = entry.key;
                final perms = entry.value;

                return Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: false,
                    title: Text(
                      cat.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    subtitle: Text(
                      '${perms.where((p) => selectedPermissions.contains(p.name)).length} / ${perms.length} granted',
                      style: TextStyle(fontSize: 11, color: c.textMuted),
                    ),
                    children: perms.map((p) {
                      final isGranted = selectedPermissions.contains(p.name);
                      return CheckboxListTile(
                        dense: true,
                        value: isGranted,
                        title: Text(
                          p.displayName,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          p.name,
                          style: TextStyle(fontSize: 10.5, color: c.textMuted),
                        ),
                        onChanged: (_) => onTogglePermission(p.name),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
