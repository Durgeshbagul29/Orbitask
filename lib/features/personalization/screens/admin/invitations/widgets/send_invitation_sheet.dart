import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/personalization/controllers/admin_invitation_controller.dart';
import 'package:projectchat/features/personalization/controllers/role_management_controller.dart';
import 'package:projectchat/features/personalization/models/role_model.dart';
import 'package:projectchat/features/personalization/services/admin_service.dart';
import 'package:projectchat/features/project/models/project_model.dart';
import 'package:projectchat/features/project/services/project_service.dart';

/// Modal bottom sheet to create and send team invitations
class SendInvitationSheet extends StatefulWidget {
  const SendInvitationSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SendInvitationSheet(),
    );
  }

  @override
  State<SendInvitationSheet> createState() => _SendInvitationSheetState();
}

class _SendInvitationSheetState extends State<SendInvitationSheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailCtrl = TextEditingController();
  final AdminService _adminService = const AdminService();
  final ProjectService _projectService = const ProjectService();

  String _selectedRole = 'employee';
  final List<int> _selectedProjectIds = [];

  List<RoleModel> _systemRoles = [];
  List<ProjectModel> _availableProjects = [];
  bool _isLoadingProjects = true;
  bool _isSending = false;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _loadProjects();
    _loadSystemRoles();
  }

  Future<void> _loadSystemRoles() async {
    try {
      final roles = await _adminService.getRoles(scope: 'system');
      if (mounted) {
        setState(() {
          _systemRoles = roles
              .where((r) => r.scope.toLowerCase() == 'system')
              .toList();
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _systemRoles = RoleManagementController.instance.roles
              .where((r) => r.scope.toLowerCase() == 'system')
              .toList();
        });
      }
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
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
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingProjects = false);
      }
    }
  }

  Future<void> _handleSend() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSending = true;
      _inlineError = null;
    });

    final email = _emailCtrl.text.trim().toLowerCase();

    try {
      await AdminInvitationController.instance.sendInvitation(
        email: email,
        role: _selectedRole,
        projectIds: _selectedProjectIds.isNotEmpty ? _selectedProjectIds : null,
      );

      AppToast.success('Invitation dispatched to $email');
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() {
        _isSending = false;
        _inlineError = e.toString().replaceFirst('Exception: ', '');
      });
      AppToast.error(_inlineError ?? 'Failed to send invitation');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final roles = _systemRoles
        .where((r) => r.scope.toLowerCase() == 'system')
        .toList();

    // Build role options list
    final List<Map<String, String>> roleOptions = [
      {'value': 'employee', 'label': 'Employee', 'desc': 'Standard workspace access'},
      {'value': 'manager', 'label': 'Manager', 'desc': 'Can lead assigned projects & teams'},
      {'value': 'admin', 'label': 'Admin', 'desc': 'Full administrative control'},
    ];

    for (final r in roles) {
      final val = r.name.toLowerCase();
      if (!roleOptions.any((o) => o['value'] == val)) {
        roleOptions.add({
          'value': val,
          'label': r.displayName,
          'desc': r.description.isNotEmpty ? r.description : '${r.scope} role',
        });
      }
    }

    return Container(
      margin: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 20),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            // Top Drag Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: c.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header Row
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.accent.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.send_rounded, color: c.accent, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Invite Team Member',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Generates secure token & dispatches onboarding email',
                          style: TextStyle(
                            fontSize: 12,
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: c.textMuted),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1),

            // Content Form
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_inlineError != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: c.danger.withAlpha(25),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: c.danger.withAlpha(70)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline_rounded,
                                  color: c.danger, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _inlineError!,
                                  style: TextStyle(
                                    color: c.danger,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Email Field
                      Text(
                        'Member Email Address',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: TextStyle(fontSize: 14, color: c.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'e.g. colleague@example.com',
                          hintStyle: TextStyle(fontSize: 13, color: c.textMuted),
                          prefixIcon: Icon(Icons.mail_outline_rounded,
                              size: 20, color: c.textMuted),
                          filled: true,
                          fillColor: c.pageBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: c.border),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter recipient email';
                          }
                          final emailRegEx = RegExp(
                              r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                          if (!emailRegEx.hasMatch(value.trim())) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Assigned Role
                      Text(
                        'Assigned Role',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: roleOptions.map((role) {
                          final isSelected = _selectedRole == role['value'];
                          return ChoiceChip(
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _selectedRole = role['value']!);
                              }
                            },
                            avatar: Icon(
                              isSelected
                                  ? Icons.check_circle_rounded
                                  : Icons.badge_outlined,
                              size: 16,
                              color: isSelected ? Colors.white : c.textMuted,
                            ),
                            label: Text(
                              role['label']!,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected ? Colors.white : c.textPrimary,
                              ),
                            ),
                            selectedColor: c.accent,
                            backgroundColor: c.pageBg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: isSelected ? c.accent : c.border,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // Project Assignment
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Assign Projects (Optional)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          if (_selectedProjectIds.isNotEmpty)
                            Text(
                              '${_selectedProjectIds.length} selected',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: c.accent,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      if (_isLoadingProjects)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: c.pageBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: c.border),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: c.accent,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Loading workspace projects...',
                                style: TextStyle(
                                    fontSize: 12, color: c.textMuted),
                              ),
                            ],
                          ),
                        )
                      else if (_availableProjects.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: c.pageBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: c.border),
                          ),
                          child: Text(
                            'No workspace projects found. Member will be invited without project assignments.',
                            style: TextStyle(fontSize: 12, color: c.textMuted),
                          ),
                        )
                      else
                        Container(
                          constraints: const BoxConstraints(maxHeight: 180),
                          decoration: BoxDecoration(
                            color: c.pageBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: c.border),
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: _availableProjects.length,
                            separatorBuilder: (_, __) =>
                                Divider(height: 1, color: c.border),
                            itemBuilder: (context, index) {
                              final proj = _availableProjects[index];
                              final id = int.tryParse(proj.id.toString()) ?? index + 1;
                              final isChecked = _selectedProjectIds.contains(id);

                              return CheckboxListTile(
                                value: isChecked,
                                dense: true,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                activeColor: c.accent,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 0),
                                title: Text(
                                  proj.name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isChecked
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    color: c.textPrimary,
                                  ),
                                ),
                                subtitle: proj.description.isNotEmpty
                                    ? Text(
                                        proj.description,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 11, color: c.textMuted),
                                      )
                                    : null,
                                onChanged: (val) {
                                  setState(() {
                                    if (val == true) {
                                      _selectedProjectIds.add(id);
                                    } else {
                                      _selectedProjectIds.remove(id);
                                    }
                                  });
                                },
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                side: BorderSide(color: c.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _isSending
                                  ? null
                                  : () => Navigator.pop(context),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                    color: c.textPrimary,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: c.accent,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _isSending ? null : _handleSend,
                              child: _isSending
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.send_rounded,
                                            size: 18, color: Colors.white),
                                        SizedBox(width: 8),
                                        Text(
                                          'Send Invitation',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}
