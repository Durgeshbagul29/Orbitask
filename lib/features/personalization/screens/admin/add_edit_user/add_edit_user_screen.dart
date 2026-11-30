import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/models/admin_user.dart';
import 'package:projectchat/features/personalization/services/admin_store.dart';
import 'package:projectchat/core/utils/app_toast.dart';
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

  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _titleCtrl;

  late UserRole _selectedRole;
  String? _customRole;
  late bool _isActive;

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
    _customRole = u?.customRole;
    _isActive = u?.isActive ?? true;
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
        : _selectedRole.label;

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
        customRole: _customRole,
        isActive: _isActive,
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
                  phoneController: _phoneCtrl,
                  titleController: _titleCtrl,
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
}
