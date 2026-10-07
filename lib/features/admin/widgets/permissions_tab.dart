import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/shared/models/user.dart';
import 'package:sarachat/features/admin/data/models/admin_models.dart';
import 'package:sarachat/features/admin/data/services/admin_store.dart';
import 'package:sarachat/core/utils/app_toast.dart';

class PermissionsTab extends StatefulWidget {
  const PermissionsTab({super.key});

  @override
  State<PermissionsTab> createState() => _PermissionsTabState();
}

class _PermissionsTabState extends State<PermissionsTab> {
  final AdminStore _store = AdminStore.instance;
  final TextEditingController _searchCtrl = TextEditingController();

  String _searchQuery = '';
  String? _selectedModule;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showAddEditPermissionSheet({AdminPermission? permission}) {
    final isEditing = permission != null;
    final nameCtrl = TextEditingController(text: permission?.name ?? '');
    final codeCtrl = TextEditingController(text: permission?.code ?? '');
    final descCtrl = TextEditingController(text: permission?.description ?? '');

    String selectedModule = permission?.module ?? _store.modules.first;
    String selectedAction = permission?.action ?? 'View';
    final List<UserRole> assignedRoles = permission != null
        ? List.from(permission.defaultRoles)
        : [UserRole.admin, UserRole.manager];

    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final c = context.colors;
          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                            child: Container(
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                    color: c.border,
                                    borderRadius: BorderRadius.circular(999)))),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: c.accentSoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.security_rounded,
                                  size: 18, color: c.accentStrong),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              isEditing
                                  ? 'Edit Permission'
                                  : 'Add New Permission',
                              style: const TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Permission Name
                        TextFormField(
                          controller: nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                              labelText: 'Permission Name *',
                              hintText: 'e.g. Export Audit Logs'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Permission name is required'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        // Permission Code
                        TextFormField(
                          controller: codeCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Permission Key / Code *',
                              hintText: 'e.g. audit.export'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Code key is required'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        // Module Dropdown
                        DropdownButtonFormField<String>(
                          initialValue: selectedModule,
                          decoration: const InputDecoration(
                              labelText: 'Category / Module *'),
                          items: _store.modules
                              .map((m) =>
                                  DropdownMenuItem(value: m, child: Text(m)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null)
                              setSheetState(() => selectedModule = val);
                          },
                        ),
                        const SizedBox(height: 12),

                        // Action Type Dropdown
                        DropdownButtonFormField<String>(
                          initialValue: selectedAction,
                          decoration:
                              const InputDecoration(labelText: 'Action Type *'),
                          items: const [
                            'View',
                            'Create',
                            'Edit',
                            'Delete',
                            'Manage'
                          ]
                              .map((a) =>
                                  DropdownMenuItem(value: a, child: Text(a)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null)
                              setSheetState(() => selectedAction = val);
                          },
                        ),
                        const SizedBox(height: 12),

                        // Description
                        TextFormField(
                          controller: descCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            hintText:
                                'Describe what access or operations this permission grants.',
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Default Roles Checkboxes
                        const Text('Default Roles Access',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Row(
                          children: UserRole.values.map((role) {
                            final isAssigned = assignedRoles.contains(role);
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text('${role.emoji} ${role.label}',
                                    style: const TextStyle(fontSize: 11)),
                                selected: isAssigned,
                                selectedColor: c.accentSoft,
                                checkmarkColor: c.accentStrong,
                                onSelected: (selected) {
                                  setSheetState(() {
                                    if (selected) {
                                      assignedRoles.add(role);
                                    } else {
                                      assignedRoles.remove(role);
                                    }
                                  });
                                },
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () {
                              if (!formKey.currentState!.validate()) return;
                              final name = nameCtrl.text.trim();
                              final code = codeCtrl.text.trim();
                              final desc = descCtrl.text.trim();

                              if (isEditing) {
                                final updated = permission.copyWith(
                                  name: name,
                                  code: code,
                                  module: selectedModule,
                                  action: selectedAction,
                                  description: desc,
                                  defaultRoles: assignedRoles,
                                );
                                _store.updatePermission(updated);
                                AppToast.success(
                                    'Permission "$name" updated successfully');
                              } else {
                                final newPerm = AdminPermission(
                                  id: 'p_${DateTime.now().millisecondsSinceEpoch}',
                                  name: name,
                                  code: code,
                                  module: selectedModule,
                                  action: selectedAction,
                                  description: desc,
                                  isSystem: false,
                                  defaultRoles: assignedRoles,
                                );
                                _store.addPermission(newPerm);
                                AppToast.success(
                                    'Permission "$name" created successfully');
                              }

                              Navigator.pop(ctx);
                            },
                            child: Text(isEditing
                                ? 'Save Changes'
                                : 'Create Permission'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDeletePermission(AdminPermission perm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ctx.colors.danger.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.delete_outline_rounded,
                  color: ctx.colors.danger, size: 22),
            ),
            const SizedBox(width: 12),
            const Text('Delete Permission?'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${perm.name}" (${perm.code})? It will be removed from all assigned user accounts.',
          style: const TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: ctx.colors.danger),
            onPressed: () {
              Navigator.pop(ctx);
              _store.deletePermission(perm.id);
              AppToast.error('Permission "${perm.name}" deleted successfully');
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Color _getActionColor(String action, AppColors c) {
    switch (action.toLowerCase()) {
      case 'create':
        return c.accent;
      case 'edit':
        return c.info;
      case 'delete':
        return c.danger;
      case 'manage':
        return c.secondary;
      case 'view':
      default:
        return const Color(0xFF6D5BD0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final allPerms = _store.permissions;

        final filtered = allPerms.where((p) {
          if (_searchQuery.isNotEmpty) {
            final q = _searchQuery.toLowerCase();
            final matches = p.name.toLowerCase().contains(q) ||
                p.code.toLowerCase().contains(q) ||
                p.module.toLowerCase().contains(q) ||
                p.description.toLowerCase().contains(q);
            if (!matches) return false;
          }

          if (_selectedModule != null && p.module != _selectedModule)
            return false;

          return true;
        }).toList();

        final totalCount = allPerms.length;

        return Column(
          children: [
            // Top Search & Category Filter Bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              color: c.surface,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          style: const TextStyle(fontSize: 14),
                          decoration: InputDecoration(
                            hintText:
                                'Search permissions by name, key, module...',
                            hintStyle:
                                TextStyle(fontSize: 13, color: c.textMuted),
                            prefixIcon: Icon(Icons.search_rounded,
                                size: 20, color: c.textMuted),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded,
                                        size: 18),
                                    onPressed: () {
                                      setState(() {
                                        _searchCtrl.clear();
                                        _searchQuery = '';
                                      });
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: c.pageBg,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: c.border)),
                          ),
                          onChanged: (val) =>
                              setState(() => _searchQuery = val.trim()),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton.filled(
                        onPressed: () => _showAddEditPermissionSheet(),
                        icon:
                            const Icon(Icons.add_rounded, color: Colors.white),
                        tooltip: 'Add Permission',
                        style: IconButton.styleFrom(
                            backgroundColor: c.accent,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Category Filters
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _CategoryChip(
                          label: 'All ($totalCount)',
                          isSelected: _selectedModule == null,
                          onTap: () => setState(() => _selectedModule = null),
                        ),
                        ..._store.modules.map((m) {
                          final count =
                              allPerms.where((p) => p.module == m).length;
                          return Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: _CategoryChip(
                              label: '$m ($count)',
                              isSelected: _selectedModule == m,
                              onTap: () => setState(() => _selectedModule =
                                  _selectedModule == m ? null : m),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1),

            // Permissions List
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shield_outlined,
                              size: 54, color: c.textFaint),
                          const SizedBox(height: 12),
                          Text('No permissions found',
                              style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: c.textPrimary)),
                          const SizedBox(height: 4),
                          Text('Try modifying your search or filter keywords.',
                              style:
                                  TextStyle(fontSize: 13, color: c.textMuted)),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => _showAddEditPermissionSheet(),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Add New Permission'),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        final perm = filtered[idx];
                        final actionColor = _getActionColor(perm.action, c);

                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: c.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(6),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top Row: Title, Action Badge, Module, and Menu
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                perm.name,
                                                style: const TextStyle(
                                                    fontFamily: 'Sora',
                                                    fontSize: 14,
                                                    fontWeight:
                                                        FontWeight.w700),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color:
                                                    actionColor.withAlpha(25),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                    color: actionColor
                                                        .withAlpha(70)),
                                              ),
                                              child: Text(
                                                perm.action.toUpperCase(),
                                                style: TextStyle(
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w800,
                                                    color: actionColor),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          perm.code,
                                          style: TextStyle(
                                              fontSize: 11,
                                              fontFamily: 'monospace',
                                              color: c.textFaint),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Three-dot Action Menu
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_vert_rounded,
                                        size: 20),
                                    tooltip: 'Permission actions',
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        side: BorderSide(color: c.border)),
                                    color: Colors.white,
                                    elevation: 6,
                                    onSelected: (val) {
                                      if (val == 'edit') {
                                        _showAddEditPermissionSheet(
                                            permission: perm);
                                      } else if (val == 'delete') {
                                        _confirmDeletePermission(perm);
                                      }
                                    },
                                    itemBuilder: (ctx) => [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(Icons.edit_outlined,
                                                size: 18, color: c.textPrimary),
                                            const SizedBox(width: 10),
                                            const Text('Edit Permission',
                                                style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuDivider(),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(Icons.delete_outline_rounded,
                                                size: 18, color: c.danger),
                                            const SizedBox(width: 10),
                                            Text('Delete Permission',
                                                style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: c.danger)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const SizedBox(height: 6),
                              Text(
                                perm.description,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: c.textMuted,
                                    height: 1.35),
                              ),
                              const SizedBox(height: 10),

                              // Bottom Row: Category Module & Default Roles
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: c.pageBg,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: c.border),
                                    ),
                                    child: Text(
                                      '📦 ${perm.module}',
                                      style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: c.textMuted),
                                    ),
                                  ),
                                  const Spacer(),
                                  // Assigned Roles Preview
                                  Row(
                                    children: perm.defaultRoles
                                        .map((r) => Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 4),
                                              child: Tooltip(
                                                message:
                                                    'Granted to ${r.label}',
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(4),
                                                  decoration: BoxDecoration(
                                                    color: c.pageBg,
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                        color: c.border),
                                                  ),
                                                  child: Text(r.emoji,
                                                      style: const TextStyle(
                                                          fontSize: 10)),
                                                ),
                                              ),
                                            ))
                                        .toList(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? c.accentSoft : c.pageBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? c.accent : c.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? c.accentStrong : c.textMuted,
          ),
        ),
      ),
    );
  }
}
