import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/features/projects/controllers/project_controller.dart';
import 'package:sarachat/features/projects/services/project_service.dart';
import 'package:sarachat/shared/models/user.dart';
import 'package:sarachat/shared/widgets/avatar.dart';
import 'package:sarachat/core/utils/app_toast.dart';

class CreateProjectScreen extends StatefulWidget {
  const CreateProjectScreen({super.key});

  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _deadlineController = TextEditingController();
  final _searchMemberController = TextEditingController();

  List<AppUser> _users = [];
  bool _isLoadingUsers = false;
  String _selectedStatus = 'Active';
  int _progress = 0;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 45));
  final Set<String> _selectedMemberIds = {};
  String _memberSearchQuery = '';

  final List<String> _statuses = [
    'Active',
    'In Progress',
    'Planning',
    'On Hold'
  ];

  @override
  void initState() {
    super.initState();
    _deadlineController.text = _formatDate(_selectedDate);
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoadingUsers = true);
    try {
      final members = await const ProjectService().getAllUsers();
      if (mounted) {
        setState(() {
          _users = members.map((m) => m.toAppUser()).toList();
          _isLoadingUsers = false;
          if (_users.isNotEmpty) {
            _selectedMemberIds.add(_users.first.id);
            if (_users.length > 1) _selectedMemberIds.add(_users[1].id);
            if (_users.length > 2) _selectedMemberIds.add(_users[2].id);
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingUsers = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _deadlineController.dispose();
    _searchMemberController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    final y = dt.year.toString();
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 1000)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _deadlineController.text = _formatDate(picked);
      });
    }
  }

  void _toggleMember(String userId) {
    setState(() {
      if (_selectedMemberIds.contains(userId)) {
        if (_selectedMemberIds.length > 1) {
          _selectedMemberIds.remove(userId);
        } else {
          AppToast.info('At least one member is required in the project.');
        }
      } else {
        _selectedMemberIds.add(userId);
      }
    });
  }

  void _toggleSelectAll() {
    setState(() {
      if (_selectedMemberIds.length == _users.length) {
        _selectedMemberIds.clear();
        if (_users.isNotEmpty) {
          _selectedMemberIds.add(_users.first.id);
        }
      } else {
        _selectedMemberIds.addAll(_users.map((u) => u.id));
      }
    });
  }

  void _handleCreateProject() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMemberIds.isEmpty) {
      AppToast.info('Please select at least one team member.');
      return;
    }

    final name = _nameController.text.trim();
    AppToast.success('Project "$name" created successfully');
    ProjectController.instance.fetchProjects();
    Navigator.pop(context, true);
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Active':
        return const Color(0xFF10B981);
      case 'In Progress':
        return const Color(0xFF3B82F6);
      case 'Planning':
        return const Color(0xFF8B5CF6);
      case 'On Hold':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String _getProjectInitials(String name) {
    if (name.trim().isEmpty) return 'PR';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final projName = _nameController.text.trim();
    final badgeColor =
        colorForName(projName.isNotEmpty ? projName : 'New Project');

    final filteredUsers = _users.where((u) {
      if (_memberSearchQuery.isEmpty) return true;
      final query = _memberSearchQuery.toLowerCase();
      return u.name.toLowerCase().contains(query) ||
          u.title.toLowerCase().contains(query) ||
          u.role.label.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: c.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'New Project',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Project Header Avatar & Preview
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              badgeColor,
                              badgeColor.withAlpha(200),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: badgeColor.withAlpha(90),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _getProjectInitials(projName),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 24,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        projName.isNotEmpty ? projName : 'New Project',
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Project Name
                Text(
                  'Project Name *',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  style: TextStyle(color: c.textPrimary, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: 'e.g. Mobile App Redesign, Billing Engine',
                    prefixIcon:
                        Icon(Icons.folder_outlined, color: c.accent, size: 20),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter a project name';
                    }
                    if (val.trim().length < 3) {
                      return 'Project name must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                // Description & Objective
                Text(
                  'Description & Objective',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  style: TextStyle(color: c.textPrimary, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText:
                        'Describe the key deliverables and scope of this group project...',
                    contentPadding: EdgeInsets.all(14),
                  ),
                ),
                const SizedBox(height: 22),

                // Project Status
                Text(
                  'Status',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _statuses.map((s) {
                    final selected = s == _selectedStatus;
                    final color = _getStatusColor(s);
                    return ChoiceChip(
                      label: Text(s),
                      selected: selected,
                      selectedColor: color.withAlpha(40),
                      labelStyle: TextStyle(
                        color: selected ? color : c.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13,
                      ),
                      backgroundColor: c.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: selected ? color : c.border,
                        ),
                      ),
                      onSelected: (val) {
                        if (val) setState(() => _selectedStatus = s);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),

                // Initial Progress Slider
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Initial Progress',
                      style: TextStyle(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.accent.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$_progress%',
                        style: TextStyle(
                          color: c.accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Slider(
                  value: _progress.toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 20,
                  activeColor: c.accent,
                  inactiveColor: c.border,
                  onChanged: (val) => setState(() => _progress = val.toInt()),
                ),
                const SizedBox(height: 14),

                // Target Deadline
                Text(
                  'Target Deadline',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _pickDeadline,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: c.accent,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _deadlineController.text,
                          style: TextStyle(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Change',
                          style: TextStyle(
                            color: c.accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 26),

                // Team Members Header & Search
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Team Members',
                          style: TextStyle(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_selectedMemberIds.length} of ${_users.length} selected',
                          style: TextStyle(
                            color: c.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: _toggleSelectAll,
                      icon: Icon(
                        _selectedMemberIds.length == _users.length
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 18,
                        color: c.accent,
                      ),
                      label: Text(
                        _selectedMemberIds.length == _users.length
                            ? 'Deselect All'
                            : 'Select All',
                        style: TextStyle(
                          color: c.accent,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Compact Search Input for Team Members
                TextField(
                  controller: _searchMemberController,
                  style: TextStyle(color: c.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search members by name or role...',
                    hintStyle: TextStyle(color: c.textMuted, fontSize: 13.5),
                    prefixIcon: Icon(Icons.search_rounded,
                        color: c.textMuted, size: 20),
                    suffixIcon: _memberSearchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchMemberController.clear();
                              setState(() => _memberSearchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: c.surface,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.border),
                    ),
                  ),
                  onChanged: (val) =>
                      setState(() => _memberSearchQuery = val.trim()),
                ),
                const SizedBox(height: 12),

                // Filtered Members List
                if (_isLoadingUsers && _users.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (filteredUsers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'No team members match "$_memberSearchQuery"',
                        style: TextStyle(color: c.textMuted, fontSize: 13.5),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredUsers.length,
                    separatorBuilder: (_, __) => Divider(
                      color: c.border.withAlpha(80),
                      height: 1,
                      indent: 52,
                    ),
                    itemBuilder: (context, idx) {
                      final user = filteredUsers[idx];
                      final isSelected = _selectedMemberIds.contains(user.id);

                      return InkWell(
                        onTap: () => _toggleMember(user.id),
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 9,
                            horizontal: 4,
                          ),
                          child: Row(
                            children: [
                              UserAvatar(user: user, size: 38),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.name,
                                      style: TextStyle(
                                        color: c.textPrimary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${user.role.label} · ${user.title}',
                                      style: TextStyle(
                                        color: c.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Checkbox(
                                value: isSelected,
                                activeColor: c.accent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                onChanged: (_) => _toggleMember(user.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 30),

                // Submit Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _handleCreateProject,
                  child: const Text(
                    'Create Project',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
