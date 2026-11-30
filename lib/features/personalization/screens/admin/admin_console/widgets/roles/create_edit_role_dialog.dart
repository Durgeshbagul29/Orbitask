import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/personalization/controllers/permission_catalog_controller.dart';
import 'package:projectchat/features/personalization/controllers/role_management_controller.dart';
import 'package:projectchat/features/personalization/models/role_model.dart';
import 'create_edit_role_header.dart';
import 'create_edit_role_clone_selector.dart';
import 'create_edit_role_basic_fields.dart';
import 'create_edit_role_scope_selector.dart';
import 'create_edit_role_color_picker.dart';
import 'create_edit_role_permissions_selector.dart';
import 'create_edit_role_actions.dart';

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

  void _onTogglePermission(String permName) {
    setState(() {
      if (_selectedPermissions.contains(permName)) {
        _selectedPermissions.remove(permName);
      } else {
        _selectedPermissions.add(permName);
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
    final badgeColor = CreateEditRoleColorPicker.parseHex(_selectedColor);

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
              // 1. Dialog Header Component
              CreateEditRoleHeader(
                isEditing: _isEditing,
                selectedColor: badgeColor,
                onClose: () => Navigator.pop(context),
              ),

              // 2. Scrollable Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Clone Role Dropdown Component (Only for new role)
                      if (!_isEditing && _roleController.roles.isNotEmpty) ...[
                        CreateEditRoleCloneSelector(
                          roles: _roleController.roles,
                          selectedClonedRole: _clonedRole,
                          onCloneSelected: _onCloneRoleSelected,
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Basic Information Text Fields Component
                      CreateEditRoleBasicFields(
                        displayNameController: _displayNameCtrl,
                        nameController: _nameCtrl,
                        descriptionController: _descCtrl,
                        isEditing: _isEditing,
                        onDisplayNameChanged: _onDisplayNameChanged,
                      ),
                      const SizedBox(height: 16),

                      // Scope Selector Component (System vs Project)
                      if (!_isEditing) ...[
                        CreateEditRoleScopeSelector(
                          selectedScope: _selectedScope,
                          onScopeChanged: (val) => setState(() => _selectedScope = val),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Badge Color Picker Component
                      CreateEditRoleColorPicker(
                        selectedColorHex: _selectedColor,
                        onColorSelected: (hex) => setState(() => _selectedColor = hex),
                      ),

                      // Permissions Matrix Selector Component (For new roles)
                      if (!_isEditing) ...[
                        const SizedBox(height: 20),
                        CreateEditRolePermissionsSelector(
                          permissionsByCategory: _permController.permissionsByCategory,
                          selectedPermissions: _selectedPermissions,
                          onTogglePermission: _onTogglePermission,
                          onSelectAll: () {
                            setState(() {
                              _selectedPermissions.addAll(
                                _permController.permissions.map((p) => p.name),
                              );
                            });
                          },
                          onClearAll: () {
                            setState(() => _selectedPermissions.clear());
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // 3. Dialog Footer Actions Component
              CreateEditRoleActions(
                isEditing: _isEditing,
                isSubmitting: _isSubmitting,
                onCancel: () => Navigator.pop(context),
                onSubmit: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
