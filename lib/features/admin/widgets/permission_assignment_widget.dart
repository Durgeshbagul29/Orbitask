import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/shared/models/user.dart';
import 'package:sarachat/features/admin/data/models/admin_models.dart';
import 'package:sarachat/features/admin/data/services/admin_store.dart';

class PermissionAssignmentWidget extends StatefulWidget {
  final Set<String> selectedPermissions;
  final ValueChanged<Set<String>> onChanged;
  final UserRole initialRole;

  const PermissionAssignmentWidget({
    super.key,
    required this.selectedPermissions,
    required this.onChanged,
    this.initialRole = UserRole.employee,
  });

  @override
  State<PermissionAssignmentWidget> createState() =>
      _PermissionAssignmentWidgetState();
}

class _PermissionAssignmentWidgetState
    extends State<PermissionAssignmentWidget> {
  final AdminStore _store = AdminStore.instance;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  final Set<String> _expandedModules = {};

  @override
  void initState() {
    super.initState();
    final modules = _store.modules;
    if (modules.isNotEmpty) _expandedModules.add(modules[0]);
    if (modules.length > 1) _expandedModules.add(modules[1]);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(UserRole role) {
    final perms = _store.getPresetPermissions(role);
    widget.onChanged(perms);
  }

  void _selectAll() {
    final allIds = _store.permissions.map((p) => p.id).toSet();
    widget.onChanged(allIds);
  }

  void _clearAll() {
    widget.onChanged({});
  }

  void _togglePermission(String permId) {
    final updated = Set<String>.from(widget.selectedPermissions);
    if (updated.contains(permId)) {
      updated.remove(permId);
    } else {
      updated.add(permId);
    }
    widget.onChanged(updated);
  }

  void _toggleModule(String module, bool selectAllInModule) {
    final updated = Set<String>.from(widget.selectedPermissions);
    final modulePerms = _store.permissions
        .where((p) => p.module == module)
        .map((p) => p.id)
        .toList();

    if (selectAllInModule) {
      updated.addAll(modulePerms);
    } else {
      updated.removeAll(modulePerms);
    }
    widget.onChanged(updated);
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
    final allPermissions = _store.permissions;

    final filtered = allPermissions.where((p) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.code.toLowerCase().contains(q) ||
          p.module.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);
    }).toList();

    final Map<String, List<AdminPermission>> grouped = {};
    for (final p in filtered) {
      grouped.putIfAbsent(p.module, () => []).add(p);
    }

    final totalPermCount = allPermissions.length;
    final selectedCount = widget.selectedPermissions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.shield_outlined, size: 20, color: c.accentStrong),
                const SizedBox(width: 8),
                const Text(
                  'Assign Permissions',
                  style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 15,
                      fontWeight: FontWeight.w700),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: selectedCount > 0 ? c.accentSoft : c.pageBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color:
                        selectedCount > 0 ? c.accent.withAlpha(80) : c.border),
              ),
              child: Text(
                '$selectedCount / $totalPermCount Assigned',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selectedCount > 0 ? c.accentStrong : c.textMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Select permissions per workspace module or apply a preset.',
          style: TextStyle(fontSize: 12, color: c.textMuted),
        ),
        const SizedBox(height: 12),

        // Presets Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ActionChip(
                avatar: Icon(Icons.admin_panel_settings_rounded,
                    size: 16, color: c.secondary),
                label:
                    const Text('Admin Preset', style: TextStyle(fontSize: 12)),
                onPressed: () => _applyPreset(UserRole.admin),
                backgroundColor: c.pageBg,
                side: BorderSide(color: c.border),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: Icon(Icons.supervisor_account_rounded,
                    size: 16, color: c.info),
                label: const Text('Manager Preset',
                    style: TextStyle(fontSize: 12)),
                onPressed: () => _applyPreset(UserRole.manager),
                backgroundColor: c.pageBg,
                side: BorderSide(color: c.border),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: Icon(Icons.person_rounded, size: 16, color: c.accent),
                label:
                    const Text('Staff Preset', style: TextStyle(fontSize: 12)),
                onPressed: () => _applyPreset(UserRole.employee),
                backgroundColor: c.pageBg,
                side: BorderSide(color: c.border),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: Icon(Icons.done_all_rounded,
                    size: 16, color: c.textPrimary),
                label: const Text('Select All', style: TextStyle(fontSize: 12)),
                onPressed: _selectAll,
                backgroundColor: c.pageBg,
                side: BorderSide(color: c.border),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar:
                    Icon(Icons.clear_all_rounded, size: 16, color: c.danger),
                label: const Text('Clear All', style: TextStyle(fontSize: 12)),
                onPressed: _clearAll,
                backgroundColor: c.pageBg,
                side: BorderSide(color: c.border),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Search Field
        TextField(
          controller: _searchCtrl,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Search permissions by name, code or action...',
            hintStyle: TextStyle(fontSize: 12, color: c.textMuted),
            prefixIcon: Icon(Icons.search, size: 18, color: c.textMuted),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: () {
                      setState(() {
                        _searchCtrl.clear();
                        _searchQuery = '';
                      });
                    },
                  )
                : null,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            isDense: true,
          ),
          onChanged: (val) => setState(() => _searchQuery = val.trim()),
        ),
        const SizedBox(height: 12),

        // Module Groups
        if (grouped.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text('No matching permissions found',
                  style: TextStyle(fontSize: 13, color: c.textMuted)),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: grouped.keys.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 20, thickness: 0.8),
            itemBuilder: (context, i) {
              final module = grouped.keys.elementAt(i);
              final modulePerms = grouped[module]!;
              final isExpanded =
                  _expandedModules.contains(module) || _searchQuery.isNotEmpty;

              final moduleSelectedCount = modulePerms
                  .where((p) => widget.selectedPermissions.contains(p.id))
                  .length;
              final allInModuleSelected =
                  moduleSelectedCount == modulePerms.length;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Module Header Row
                  InkWell(
                    onTap: () {
                      setState(() {
                        if (_expandedModules.contains(module)) {
                          _expandedModules.remove(module);
                        } else {
                          _expandedModules.add(module);
                        }
                      });
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_down_rounded
                                : Icons.keyboard_arrow_right_rounded,
                            color: c.textPrimary,
                            size: 22,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              module,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 14),
                            ),
                          ),
                          Text(
                            '$moduleSelectedCount / ${modulePerms.length}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: moduleSelectedCount > 0
                                  ? c.accentStrong
                                  : c.textMuted,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Checkbox(
                            value: allInModuleSelected,
                            tristate:
                                moduleSelectedCount > 0 && !allInModuleSelected,
                            activeColor: c.accent,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                            onChanged: (val) =>
                                _toggleModule(module, val == true),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Module Items List
                  if (isExpanded)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: modulePerms.length,
                      itemBuilder: (context, idx) {
                        final perm = modulePerms[idx];
                        final isChecked =
                            widget.selectedPermissions.contains(perm.id);
                        final actionColor = _getActionColor(perm.action, c);

                        return CheckboxListTile(
                          dense: true,
                          contentPadding:
                              const EdgeInsets.only(left: 12, right: 0),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: c.accent,
                          value: isChecked,
                          onChanged: (_) => _togglePermission(perm.id),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  perm.name,
                                  style: TextStyle(
                                    fontWeight: isChecked
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: actionColor.withAlpha(25),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: actionColor.withAlpha(60)),
                                ),
                                child: Text(
                                  perm.action.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                    color: actionColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                perm.code,
                                style: TextStyle(
                                    fontSize: 10,
                                    fontFamily: 'monospace',
                                    color: c.textFaint),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                perm.description,
                                style:
                                    TextStyle(fontSize: 11, color: c.textMuted),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}
