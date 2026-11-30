import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/models/role_model.dart';
import 'package:projectchat/features/personalization/models/permission_model.dart';

/// Capability Matrix section showing category cards and permission toggles for a role
class AdminConsoleRoleCapabilityMatrix extends StatefulWidget {
  final RoleModel role;
  final Map<String, List<PermissionModel>> groupedPermissions;
  final Future<void> Function(RoleModel role, PermissionModel perm, bool granted) onTogglePermission;

  const AdminConsoleRoleCapabilityMatrix({
    super.key,
    required this.role,
    required this.groupedPermissions,
    required this.onTogglePermission,
  });

  @override
  State<AdminConsoleRoleCapabilityMatrix> createState() => _AdminConsoleRoleCapabilityMatrixState();
}

class _AdminConsoleRoleCapabilityMatrixState extends State<AdminConsoleRoleCapabilityMatrix> {
  final Map<String, bool> _categoryExpanded = {};

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final role = widget.role;
    final groupedPerms = widget.groupedPermissions;

    if (groupedPerms.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.border),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.vpn_key_off_outlined, size: 36, color: c.textMuted),
              const SizedBox(height: 8),
              const Text(
                'No permissions available in catalog.',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'Check backend API connection to GET /admin/permissions.',
                style: TextStyle(fontSize: 11.5, color: c.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    final isSuperAdmin = role.name.toLowerCase() == 'admin' || role.name.toLowerCase() == 'administrator';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Capability Matrix for "${role.displayName}"',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                Text(
                  isSuperAdmin
                      ? 'Administrator possesses immutable full-system authorization'
                      : 'Toggle capability switches to grant or revoke rights dynamically',
                  style: TextStyle(fontSize: 11, color: c.textMuted),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Categories List
        for (final entry in groupedPerms.entries) ...[
          _buildCategoryMatrixCard(
            context,
            role: role,
            category: entry.key,
            permissions: entry.value,
            isSuperAdmin: isSuperAdmin,
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildCategoryMatrixCard(
    BuildContext context, {
    required RoleModel role,
    required String category,
    required List<PermissionModel> permissions,
    required bool isSuperAdmin,
  }) {
    final c = context.colors;
    final isExpanded = _categoryExpanded[category] ?? true;
    final grantedCount = permissions.where((p) => role.hasPermission(p.name)).length;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Column(
        children: [
          // Category Header
          InkWell(
            onTap: () {
              setState(() {
                _categoryExpanded[category] = !isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    _getCategoryIcon(category),
                    size: 18,
                    color: c.accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      category.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: grantedCount > 0 ? c.accent.withAlpha(25) : c.pageBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$grantedCount / ${permissions.length} granted',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: grantedCount > 0 ? c.accent : c.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: c.textMuted,
                  ),
                ],
              ),
            ),
          ),

          if (isExpanded) ...[
            const Divider(height: 1),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: permissions.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: c.border.withAlpha(120)),
              itemBuilder: (context, idx) {
                final perm = permissions[idx];
                final isGranted = isSuperAdmin || role.hasPermission(perm.name);

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    perm.displayName,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: c.pageBg,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: c.border, width: 0.7),
                                  ),
                                  child: Text(
                                    perm.scope.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                      color: c.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              perm.name,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10.5,
                                color: c.accent,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (perm.description.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                perm.description,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Switch(
                        value: isGranted,
                        activeThumbColor: role.badgeColor,
                        onChanged: isSuperAdmin
                            ? null
                            : (val) => widget.onTogglePermission(role, perm, val),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'communication':
        return Icons.chat_bubble_outline_rounded;
      case 'governance':
        return Icons.verified_user_outlined;
      case 'issues':
        return Icons.bug_report_outlined;
      case 'projects':
        return Icons.folder_outlined;
      case 'tasks':
        return Icons.task_alt_outlined;
      case 'wiki':
        return Icons.menu_book_outlined;
      default:
        return Icons.category_outlined;
    }
  }
}
