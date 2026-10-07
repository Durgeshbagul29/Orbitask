import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/shared/models/user.dart';
import 'package:sarachat/features/admin/data/models/admin_models.dart';
import 'package:sarachat/features/admin/data/services/admin_store.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/admin/widgets/permission_assignment_widget.dart';

class AddEditUserScreen extends StatefulWidget {
  final AdminUser? user; // if null => Add User, if not null => Edit User

  const AddEditUserScreen({super.key, this.user});

  @override
  State<AddEditUserScreen> createState() => _AddEditUserScreenState();
}

class _AddEditUserScreenState extends State<AddEditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final AdminStore _store = AdminStore.instance;

  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _titleCtrl;

  late UserRole _selectedRole;
  late String _selectedDepartment;
  late String _selectedBranch;
  late bool _isActive;
  late Set<String> _selectedPermissions;

  bool _isSaving = false;

  bool get _isEditing => widget.user != null;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _nameCtrl = TextEditingController(text: u?.name ?? '');
    _emailCtrl = TextEditingController(text: u?.email ?? '');
    _phoneCtrl = TextEditingController(text: u?.phone ?? '');
    _titleCtrl = TextEditingController(text: u?.title ?? '');

    _selectedRole = u?.role ?? UserRole.employee;
    _selectedDepartment = u?.department ?? _store.departments.first;
    _selectedBranch = u?.branch ?? _store.branches.first;
    _isActive = u?.isActive ?? true;

    if (u != null) {
      _selectedPermissions = Set<String>.from(u.permissions);
    } else {
      _selectedPermissions = _store.getPresetPermissions(_selectedRole);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  void _onRoleChanged(UserRole newRole) {
    setState(() {
      _selectedRole = newRole;
      if (!_isEditing) {
        _selectedPermissions = _store.getPresetPermissions(newRole);
      }
    });
  }

  Future<void> _saveUser() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      AppToast.error('Please resolve the errors highlighted above.');
      return;
    }

    setState(() => _isSaving = true);
    await Future.delayed(const Duration(milliseconds: 400));

    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim().toLowerCase();
    final phone = _phoneCtrl.text.trim();
    final title = _titleCtrl.text.trim().isNotEmpty
        ? _titleCtrl.text.trim()
        : '${_selectedRole.label} · $_selectedDepartment';

    if (_isEditing) {
      final updated = widget.user!.copyWith(
        name: name,
        email: email,
        phone: phone,
        title: title,
        role: _selectedRole,
        department: _selectedDepartment,
        branch: _selectedBranch,
        isActive: _isActive,
        permissions: _selectedPermissions,
      );
      await _store.updateUser(updated);
      AppToast.success('User "$name" updated successfully');
    } else {
      final newUser = AdminUser(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        phone: phone,
        title: title,
        role: _selectedRole,
        department: _selectedDepartment,
        branch: _selectedBranch,
        isActive: _isActive,
        permissions: _selectedPermissions,
        createdAt: DateTime.now(),
        lastActive: 'Just registered',
      );
      await _store.addUser(newUser);
      AppToast.success('User "$name" created successfully');
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  Widget _buildSectionHeader(String title, IconData icon, AppColors c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.accentStrong),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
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
                _buildSectionHeader(
                    'Basic Information', Icons.person_outline_rounded, c),
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    hintText: 'e.g. Sara Iqbal',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty)
                      return 'Full name is required';
                    if (val.trim().length < 2)
                      return 'Name must be at least 2 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address *',
                    hintText: 'e.g. sara.iqbal@sarachat.com',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty)
                      return 'Email address is required';
                    final emailRegex =
                        RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                    if (!emailRegex.hasMatch(val.trim()))
                      return 'Enter a valid email address';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number *',
                    hintText: '+91 98765 43210',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty)
                      return 'Phone number is required';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Job Title / Designation',
                    hintText: 'e.g. Senior Frontend Developer',
                    prefixIcon: Icon(Icons.work_outline_rounded),
                  ),
                ),

                // Section Divider
                const Divider(height: 36, thickness: 1),

                // 2. Role & Placement Section
                _buildSectionHeader(
                    'Role & Organization', Icons.business_outlined, c),
                Text(
                  'Account Role *',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textMuted),
                ),
                const SizedBox(height: 8),

                SegmentedButton<UserRole>(
                  segments: [
                    ButtonSegment(
                      value: UserRole.admin,
                      icon: const Text('👑', style: TextStyle(fontSize: 14)),
                      label: Text(UserRole.admin.label),
                    ),
                    ButtonSegment(
                      value: UserRole.manager,
                      icon: const Text('👨‍💼', style: TextStyle(fontSize: 14)),
                      label: Text(UserRole.manager.label),
                    ),
                    ButtonSegment(
                      value: UserRole.employee,
                      icon: const Text('👨‍💻', style: TextStyle(fontSize: 14)),
                      label: Text(UserRole.employee.label),
                    ),
                  ],
                  selected: {_selectedRole},
                  onSelectionChanged: (set) => _onRoleChanged(set.first),
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _selectedDepartment,
                  decoration: const InputDecoration(
                    labelText: 'Department *',
                    prefixIcon: Icon(Icons.account_tree_outlined),
                  ),
                  items: _store.departments
                      .map((d) => DropdownMenuItem(
                          value: d,
                          child: Text(d, style: const TextStyle(fontSize: 13))))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedDepartment = val);
                  },
                ),
                const SizedBox(height: 14),

                DropdownButtonFormField<String>(
                  initialValue: _selectedBranch,
                  decoration: const InputDecoration(
                    labelText: 'Branch / Office Location *',
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  items: _store.branches
                      .map((b) => DropdownMenuItem(
                          value: b,
                          child: Text(b, style: const TextStyle(fontSize: 13))))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedBranch = val);
                  },
                ),
                const SizedBox(height: 8),

                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: c.accent,
                  value: _isActive,
                  onChanged: (val) => setState(() => _isActive = val),
                  title: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isActive ? c.accent : c.textFaint,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isActive
                            ? 'User Status: Active'
                            : 'User Status: Inactive / Suspended',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _isActive ? c.accentStrong : c.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    _isActive
                        ? 'User can log in and access workspace'
                        : 'Account access is temporarily suspended',
                    style: TextStyle(fontSize: 12, color: c.textMuted),
                  ),
                ),

                // Section Divider
                const Divider(height: 36, thickness: 1),

                // 3. Permissions Assignment Section
                PermissionAssignmentWidget(
                  initialRole: _selectedRole,
                  selectedPermissions: _selectedPermissions,
                  onChanged: (updated) {
                    setState(() => _selectedPermissions = updated);
                  },
                ),

                const Divider(height: 36, thickness: 1),

                // Bottom Save Action Button
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveUser,
                    child: _isSaving
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2)),
                              SizedBox(width: 12),
                              Text('Saving...'),
                            ],
                          )
                        : Text(
                            _isEditing ? 'Save Changes' : 'Create User',
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
