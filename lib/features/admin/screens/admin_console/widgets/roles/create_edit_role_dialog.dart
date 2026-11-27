import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/admin/controllers/permission_catalog_controller.dart';
import 'package:sarachat/features/admin/controllers/role_management_controller.dart';
import 'package:sarachat/features/admin/models/role_model.dart';
import 'package:sarachat/features/admin/models/permission_model.dart';

/// Modal dialog for creating a custom role or editing role profile
class CreateEditRoleDialog extends StatefulWidget {
  final RoleModel? roleToEdit; // null if creating a new role

  const CreateEditRoleDialog({super.key, this.roleToEdit});

  @override
  State<CreateEditRoleDialog> createState() => _CreateEditRoleDialogState();
}

class _CreateEditRoleDialogState extends State<CreateEditRoleDialog> {
  final _formKey = GlobalKey<FormState>();
  final RoleManagementController _roleController = RoleManagementController.instance;
  final PermissionCatalogController _permController = PermissionCatalogController.instance;

  late TextEditingController _displayNameCtrl;
  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;

  late String _selectedScope;
  late String _selectedColor;
  final Set<String> _selectedPermissions = {};

  RoleModel? _clonedRole;
  bool _isSubmitting = false;

  bool get _isEditing => widget.roleToEdit != null;

  static const List<String> _colorPalette = [
    '#6366F1', // Indigo
    '#8B5CF6', // Purple
    '#EC4899', // Pink
    '#EF4444', // Red
    '#F59E0B', // Amber
    '#10B981', // Emerald
    '#0EA5E9', // Sky
    '#14B8A6', // Teal
  ];

  @override
  void initState() {
    super.initState();
    final r = widget.roleToEdit;
    _displayNameCtrl = TextEditingController(text: r?.displayName ?? '');
    _nameCtrl = TextEditingController(text: r?.name ?? '');
    _descCtrl = TextEditingController(text: r?.description ?? '');

    _selectedScope = r?.scope ?? 'system';
    _selectedColor = r?.color ?? '#6366F1';

    if (r != null) {
      _selectedPermissions.addAll(r.permissions);
    }

    // Ensure permission catalog is available for selection
    if (!_permController.hasData && !_permController.isLoading) {
      _permController.fetchPermissions();
    }
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _onDisplayNameChanged(String val) {
    if (!_isEditing) {
      final slug = val.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
      _nameCtrl.text = slug;
    }
  }

  void _onCloneRoleSelected(RoleModel? role) {
    setState(() {
      _clonedRole = role;
      if (role != null) {
        _selectedPermissions.clear();
        _selectedPermissions.addAll(role.permissions);
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      if (_isEditing) {
        final updated = await _roleController.updateRoleProfile(
          roleId: widget.roleToEdit!.id,
          displayName: _displayNameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          color: _selectedColor,
        );

        if (updated != null) {
          AppToast.success('Role "${updated.displayName}" updated successfully');
          if (mounted) Navigator.pop(context, updated);
        }
      } else {
        final created = await _roleController.createRole(
          displayName: _displayNameCtrl.text.trim(),
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          scope: _selectedScope,
          color: _selectedColor,
          permissions: _selectedPermissions.toList(),
          cloneRoleId: _clonedRole?.id,
        );

        if (created != null) {
          AppToast.success('Custom role "${created.displayName}" created');
          if (mounted) Navigator.pop(context, created);
        }
      }
    } catch (e) {
      AppToast.error('Operation failed: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Dialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 720),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Dialog Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.border)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _parseColor(_selectedColor).withAlpha(25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _isEditing ? Icons.edit_rounded : Icons.security_rounded,
                        color: _parseColor(_selectedColor),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEditing ? 'Edit Role Profile' : 'Create Custom Role',
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            _isEditing
                                ? 'Update name, description and badge color'
                                : 'Configure dynamic RBAC permissions & scope',
                            style: TextStyle(fontSize: 11.5, color: c.textMuted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Scrollable Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Clone Role Dropdown (Only for new role)
                      if (!_isEditing && _roleController.roles.isNotEmpty) ...[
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
                          value: _clonedRole,
                          isExpanded: true,
                          decoration: _inputDecoration(c, 'Select a role to clone...'),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('Start from scratch (No clone)'),
                            ),
                            for (final r in _roleController.roles)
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
                          onChanged: _onCloneRoleSelected,
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Display Name
                      Text(
                        'Display Name *',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _displayNameCtrl,
                        onChanged: _onDisplayNameChanged,
                        decoration: _inputDecoration(c, 'e.g. QA Lead, Release Manager'),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Display name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Name / Identifier (Slug)
                      if (!_isEditing) ...[
                        Text(
                          'Role Identifier (Slug) *',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: _inputDecoration(c, 'e.g. qa_lead, release_manager'),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Role identifier is required';
                            }
                            if (!RegExp(r'^[a-z0-9_]+$').hasMatch(val.trim())) {
                              return 'Only lowercase letters, numbers, and underscores';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Scope Selector (System vs Project)
                        Text(
                          'Governance Scope *',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _buildScopeOption(
                                title: 'System',
                                subtitle: 'Workspace-wide governance',
                                value: 'system',
                                icon: Icons.settings_suggest_rounded,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildScopeOption(
                                title: 'Project',
                                subtitle: 'Project-level governance',
                                value: 'project',
                                icon: Icons.folder_shared_rounded,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Description
                      Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 2,
                        decoration: _inputDecoration(
                          c,
                          'Describe roles, responsibilities, and permissions...',
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Badge Color Picker
                      Text(
                        'Badge Color',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _colorPalette.map((hex) {
                          final isSelected = _selectedColor.toUpperCase() == hex.toUpperCase();
                          final col = _parseColor(hex);
                          return InkWell(
                            onTap: () => setState(() => _selectedColor = hex),
                            borderRadius: BorderRadius.circular(20),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: col,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? Colors.white : Colors.transparent,
                                  width: 2.5,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: col.withAlpha(120),
                                          blurRadius: 8,
                                          spreadRadius: 1,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: isSelected
                                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),

                      // Permissions Matrix selector (for new roles)
                      if (!_isEditing) ...[
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Permissions (${_selectedPermissions.length} selected)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                            Row(
                              children: [
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _selectedPermissions.addAll(
                                        _permController.permissions.map((p) => p.name),
                                      );
                                    });
                                  },
                                  child: const Text('Select All', style: TextStyle(fontSize: 11)),
                                ),
                                TextButton(
                                  onPressed: () {
                                    setState(() => _selectedPermissions.clear());
                                  },
                                  child: const Text('Clear', style: TextStyle(fontSize: 11)),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildPermissionsSelector(context),
                      ],
                    ],
                  ),
                ),
              ),

              // Dialog Footer
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: c.border)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _isSubmitting ? null : _submit,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_rounded, size: 18),
                      label: Text(_isEditing ? 'Save Changes' : 'Create Role'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScopeOption({
    required String title,
    required String subtitle,
    required String value,
    required IconData icon,
  }) {
    final c = context.colors;
    final isSelected = _selectedScope == value;

    return InkWell(
      onTap: () => setState(() => _selectedScope = value),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? c.accent.withAlpha(20) : c.pageBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? c.accent : c.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? c.accent : c.textMuted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? c.accent : c.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 10.5, color: c.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionsSelector(BuildContext context) {
    final c = context.colors;
    final grouped = _permController.permissionsByCategory;

    if (grouped.isEmpty) {
      return Container(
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
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: c.pageBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: grouped.length,
        separatorBuilder: (_, __) => Divider(height: 1, color: c.border),
        itemBuilder: (context, idx) {
          final entry = grouped.entries.elementAt(idx);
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
                '${perms.where((p) => _selectedPermissions.contains(p.name)).length} / ${perms.length} granted',
                style: TextStyle(fontSize: 11, color: c.textMuted),
              ),
              children: perms.map((p) {
                final isGranted = _selectedPermissions.contains(p.name);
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
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        _selectedPermissions.add(p.name);
                      } else {
                        _selectedPermissions.remove(p.name);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }

  InputDecoration _inputDecoration(AppColors c, String hint) {
    return InputDecoration(
      hintText: hint,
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
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c.accent, width: 1.5),
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      String clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) clean = 'FF$clean';
      if (clean.length == 8) return Color(int.parse(clean, radix: 16));
    } catch (_) {}
    return const Color(0xFF6366F1);
  }
}
