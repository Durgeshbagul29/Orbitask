import 'package:flutter/material.dart';
import 'package:projectchat/core/error/app_exception.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/controllers/role_management_controller.dart';
import 'package:projectchat/features/personalization/models/admin_user.dart';
import 'package:projectchat/features/personalization/models/role_model.dart';
import 'package:projectchat/features/personalization/services/admin_service.dart';
import 'package:projectchat/features/personalization/services/admin_store.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/project/models/project_model.dart';
import 'package:projectchat/features/project/services/project_service.dart';
import '../../../../../data/models/user.dart';
import 'widgets/add_edit_user_basic_info.dart';
import 'widgets/add_edit_user_role_selector.dart';
import 'widgets/add_edit_user_section_header.dart';
import 'widgets/add_edit_user_status_switch.dart';
import 'widgets/add_edit_user_submit_button.dart';

class AddEditUserScreen extends StatefulWidget {
  final AdminUser? user; // if null => Add User, if not null => Edit User

  const AddEditUserScreen({super.key, this.user});

  @override
  State<AddEditUserScreen> createState() => _AddEditUserScreenState();
}

class _AddEditUserScreenState extends State<AddEditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final AdminStore _store = AdminStore.instance;
  final AdminService _adminService = const AdminService();
  final ProjectService _projectService = const ProjectService();

  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _passwordCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _titleCtrl;

  late UserRole _selectedRole;
  String? _customRole;
  late bool _isActive;

  List<RoleModel> _systemRoles = [];
  bool _isLoadingRoles = true;
  List<ProjectModel> _availableProjects = [];
  final List<int> _selectedProjectIds = [];
  bool _isLoadingProjects = true;
  bool _isSaving = false;

  bool get _isEditing => widget.user != null;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _nameCtrl = TextEditingController(text: u?.name ?? '');
    _emailCtrl = TextEditingController(text: u?.email ?? '');
    _passwordCtrl = TextEditingController();
    _phoneCtrl = TextEditingController(text: u?.phone ?? '');
    _titleCtrl = TextEditingController(text: u?.title ?? '');

    _selectedRole = u?.role ?? UserRole.employee;
    _customRole = u?.customRole;
    _isActive = u?.isActive ?? true;
    _loadSystemRoles();
    _loadProjects();
  }

  Future<void> _loadSystemRoles() async {
    try {
      final roles = await _adminService.getRoles(scope: 'system');
      if (mounted) {
        setState(() {
          _systemRoles = roles
              .where((r) => r.scope.toLowerCase() == 'system')
              .toList();
          _isLoadingRoles = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _systemRoles = RoleManagementController.instance.roles
              .where((r) => r.scope.toLowerCase() == 'system')
              .toList();
          _isLoadingRoles = false;
        });
      }
    }
  }

  Future<void> _loadProjects() async {
    try {
      final projects = await _projectService.getProjects();
      if (mounted) {
        setState(() {
          _availableProjects = projects;
          _isLoadingProjects = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingProjects = false);
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _phoneCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  void _onRoleChanged(UserRole newRole) {
    setState(() {
      _selectedRole = newRole;
    });
  }

  Future<void> _saveUser() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      AppToast.error('Please resolve the errors highlighted above.');
      return;
    }

    setState(() => _isSaving = true);

    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim().toLowerCase();
    final password = _passwordCtrl.text;
    final phone = _phoneCtrl.text.trim();
    final title = _titleCtrl.text.trim().isNotEmpty
        ? _titleCtrl.text.trim()
        : _selectedRole.label;

    try {
      if (_isEditing) {
        final updated = widget.user!.copyWith(
          name: name,
          email: email,
          phone: phone,
          title: title,
          role: _selectedRole,
          customRole: _customRole,
          isActive: _isActive,
        );
        await _store.updateUser(
          updated,
          projectIds:
              _selectedProjectIds.isNotEmpty ? _selectedProjectIds : null,
        );
        AppToast.success('User "$name" updated successfully');
      } else {
        final newUser = AdminUser(
          id: 'u_${DateTime.now().millisecondsSinceEpoch}',
          name: name,
          email: email,
          phone: phone,
          title: title,
          role: _selectedRole,
          customRole: _customRole,
          isActive: _isActive,
          createdAt: DateTime.now(),
          lastActive: 'Just registered',
        );
        await _store.addUser(
          newUser,
          password: password,
          projectIds:
              _selectedProjectIds.isNotEmpty ? _selectedProjectIds : null,
        );
        AppToast.success('User "$name" created successfully');
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
      }
      final msg = e is AppException
          ? (e.firstValidationError ?? e.message)
          : 'Failed to save user. Please try again.';
      AppToast.error(msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit User' : 'Add New User'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              size: 20, color: c.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _isSaving ? null : _saveUser,
              icon: _isSaving
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.check_rounded, size: 18),
              label: Text(_isEditing ? 'Update' : 'Save'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Basic Information Section
                const AddEditUserSectionHeader(
                  title: 'Basic Information',
                  icon: Icons.person_outline_rounded,
                ),
                AddEditUserBasicInfo(
                  nameController: _nameCtrl,
                  emailController: _emailCtrl,
                  passwordController: _passwordCtrl,
                  phoneController: _phoneCtrl,
                  titleController: _titleCtrl,
                  isEditing: _isEditing,
                ),

                // Section Divider
                const Divider(height: 36, thickness: 1),

                // 2. Role & Placement Section
                const AddEditUserSectionHeader(
                  title: 'Role & Organization',
                  icon: Icons.business_outlined,
                ),
                AddEditUserRoleSelector(
                  selectedRole: _selectedRole,
                  customRole: _customRole,
                  systemRoles: _systemRoles,
                  isLoadingRoles: _isLoadingRoles,
                  onRoleChanged: _onRoleChanged,
                  onCustomRoleChanged: (val) => setState(() => _customRole = val),
                ),
                const SizedBox(height: 12),
                AddEditUserStatusSwitch(
                  isActive: _isActive,
                  onChanged: (val) => setState(() => _isActive = val),
                ),

                // Section Divider
                const Divider(height: 36, thickness: 1),

                // 3. Project Assignments Section
                const AddEditUserSectionHeader(
                  title: 'Project Assignments',
                  icon: Icons.folder_outlined,
                ),
                _buildProjectSelector(c),

                // Section Divider
                const Divider(height: 36, thickness: 1),

                // Bottom Save Action Button
                AddEditUserSubmitButton(
                  isEditing: _isEditing,
                  isSaving: _isSaving,
                  onPressed: _saveUser,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProjectSelector(AppColors c) {
    if (_isLoadingProjects) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (_availableProjects.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No projects available to assign.',
          style: TextStyle(color: c.textMuted, fontSize: 13),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _availableProjects.map((project) {
        final pid = int.tryParse(project.id.toString());
        if (pid == null) return const SizedBox.shrink();
        final isSelected = _selectedProjectIds.contains(pid);
        return FilterChip(
          label: Text(project.name),
          selected: isSelected,
          selectedColor: c.accentSoft,
          checkmarkColor: c.accentStrong,
          labelStyle: TextStyle(
            color: isSelected ? c.accentStrong : c.textPrimary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
          side: BorderSide(
            color: isSelected ? c.accent : c.border,
          ),
          onSelected: (selected) {
            setState(() {
              if (selected) {
                if (!_selectedProjectIds.contains(pid)) {
                  _selectedProjectIds.add(pid);
                }
              } else {
                _selectedProjectIds.remove(pid);
              }
            });
          },
        );
      }).toList(),
    );
  }
}
