import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/core/error/app_exception.dart';
import 'package:projectchat/features/task/controllers/task_controller.dart';
import 'package:projectchat/features/project/controllers/project_controller.dart';
import 'package:projectchat/features/project/models/project_model.dart';
import 'package:projectchat/features/project/models/project_member_model.dart';
import 'package:projectchat/features/project/services/project_service.dart';

class CreateTaskScreen extends StatefulWidget {
  final dynamic initialProjectId;

  const CreateTaskScreen({super.key, this.initialProjectId});

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _deadlineController = TextEditingController();
  final _estimatedHoursController = TextEditingController();
  final _subtaskInputController = TextEditingController();

  final ProjectController _projectController = ProjectController.instance;
  final ProjectService _projectService = const ProjectService();

  dynamic _selectedProjectId;
  int? _selectedAssigneeId;
  ProjectMemberModel? _selectedAssignee;

  String _selectedPriority = 'medium'; // low, medium, high, urgent
  String _selectedStatus =
      'todo'; // todo, in_progress, review, testing, completed, blocked

  final List<String> _subtasks = [];
  List<ProjectMemberModel> _projectMembers = [];
  bool _isLoadingMembers = false;
  bool _isSubmitting = false;

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));

  static const List<Map<String, String>> _statusOptions = [
    {'key': 'todo', 'label': 'To Do'},
    {'key': 'in_progress', 'label': 'In Progress'},
    {'key': 'review', 'label': 'Review'},
    {'key': 'testing', 'label': 'Testing'},
    {'key': 'completed', 'label': 'Completed'},
    {'key': 'blocked', 'label': 'Blocked'},
  ];

  static const List<Map<String, String>> _priorityOptions = [
    {'key': 'low', 'label': 'Low'},
    {'key': 'medium', 'label': 'Medium'},
    {'key': 'high', 'label': 'High'},
    {'key': 'urgent', 'label': 'Urgent'},
  ];

  @override
  void initState() {
    super.initState();
    _deadlineController.text = _formatDate(_selectedDate);

    // Initial project setup
    if (_projectController.projects.isEmpty) {
      _projectController.fetchProjects().then((_) {
        if (mounted) _setupInitialProject();
      });
    } else {
      _setupInitialProject();
    }
  }

  void _setupInitialProject() {
    final projects = _projectController.projects;
    if (projects.isEmpty) return;

    if (widget.initialProjectId != null) {
      final match = projects.firstWhere(
        (p) => p.id.toString() == widget.initialProjectId.toString(),
        orElse: () => projects.first,
      );
      setState(() => _selectedProjectId = match.id);
    } else {
      setState(() => _selectedProjectId = projects.first.id);
    }

    if (_selectedProjectId != null) {
      _loadProjectMembers(_selectedProjectId);
    }
  }

  Future<void> _loadProjectMembers(dynamic projectId) async {
    if (projectId == null) return;
    setState(() => _isLoadingMembers = true);

    try {
      final members = await _projectService.getProjectMembers(projectId);
      if (mounted) {
        setState(() {
          _projectMembers = members;
          _isLoadingMembers = false;
          // Reset assignee if not in new project members
          if (_selectedAssigneeId != null &&
              !_projectMembers.any((m) => m.id == _selectedAssigneeId)) {
            _selectedAssigneeId = null;
            _selectedAssignee = null;
          }
        });
      }
    } catch (e) {
      debugPrint('⚠️ Could not load project members: $e');
      // Fallback: try mentionable users
      try {
        final all = await _projectService.getAllUsers(projectId: projectId);
        if (mounted) {
          setState(() {
            _projectMembers = all;
            _isLoadingMembers = false;
          });
        }
      } catch (_) {
        if (mounted) setState(() => _isLoadingMembers = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _deadlineController.dispose();
    _estimatedHoursController.dispose();
    _subtaskInputController.dispose();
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
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _deadlineController.text = _formatDate(picked);
      });
    }
  }

  void _addSubtask() {
    final text = _subtaskInputController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _subtasks.add(text);
      _subtaskInputController.clear();
    });
  }

  Future<void> _handleCreateTask() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProjectId == null) {
      AppToast.error('Please select a project');
      return;
    }

    double? estimatedHours;
    final hoursStr = _estimatedHoursController.text.trim();
    if (hoursStr.isNotEmpty) {
      estimatedHours = double.tryParse(hoursStr);
      if (estimatedHours == null) {
        AppToast.error('Please enter a valid number for estimated hours');
        return;
      }
    }

    setState(() => _isSubmitting = true);

    try {
      final response = await TaskController.instance.createTask(
        projectId: _selectedProjectId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isNotEmpty
            ? _descriptionController.text.trim()
            : null,
        status: _selectedStatus,
        priority: _selectedPriority,
        assignedTo: _selectedAssigneeId,
        deadline: _deadlineController.text.trim().isNotEmpty
            ? _deadlineController.text.trim()
            : null,
        estimatedHours: estimatedHours,
        subtasks: _subtasks.isNotEmpty ? _subtasks : null,
      );

      if (!mounted) return;
      final msg = response['message']?.toString() ??
          'Task "${_titleController.text.trim()}" created successfully';
      AppToast.success(msg);
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final msg = e is AppException
          ? e.message
          : 'Failed to create task. Please try again.';
      AppToast.error(msg);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Widget _buildSectionHeader(String title, IconData icon, AppColors c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: c.accentStrong),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberAvatar(ProjectMemberModel member, {double size = 30}) {
    if (member.avatarUrl != null && member.avatarUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: Image.network(
          member.avatarUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildInitialsAvatar(member, size),
        ),
      );
    }
    return _buildInitialsAvatar(member, size);
  }

  Widget _buildInitialsAvatar(ProjectMemberModel member, double size) {
    Color bgColor;
    if (member.avatarColor != null && member.avatarColor!.isNotEmpty) {
      try {
        bgColor =
            Color(int.parse(member.avatarColor!.replaceFirst('#', '0xFF')));
      } catch (_) {
        bgColor = colorForName(member.name);
      }
    } else {
      bgColor = colorForName(member.name);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        member.initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.38,
        ),
      ),
    );
  }

  void _showAssigneePicker(BuildContext context, AppColors c) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = _projectMembers.where((m) {
              if (query.trim().isEmpty) return true;
              final q = query.toLowerCase().trim();
              return m.name.toLowerCase().contains(q) ||
                  m.email.toLowerCase().contains(q) ||
                  m.title.toLowerCase().contains(q);
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.65,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: c.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          const Text(
                            'Assign Task To',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search members...',
                          prefixIcon:
                              const Icon(Icons.search_rounded, size: 20),
                          filled: true,
                          fillColor: c.pageBg,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: c.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: c.border),
                          ),
                        ),
                        onChanged: (val) => setModalState(() => query = val),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        children: [
                          ListTile(
                            leading: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: c.border.withAlpha(128),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.person_off_outlined,
                                  size: 18, color: c.textMuted),
                            ),
                            title: Text(
                              'Unassigned',
                              style: TextStyle(
                                color: c.textPrimary,
                                fontWeight: _selectedAssigneeId == null
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                            trailing: _selectedAssigneeId == null
                                ? Icon(Icons.check_circle_rounded,
                                    color: c.accentStrong, size: 20)
                                : null,
                            onTap: () {
                              setState(() {
                                _selectedAssigneeId = null;
                                _selectedAssignee = null;
                              });
                              Navigator.pop(context);
                            },
                          ),
                          const Divider(height: 1),
                          if (_isLoadingMembers)
                            const Padding(
                              padding: EdgeInsets.all(24.0),
                              child: Center(
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2)),
                            )
                          else if (filtered.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Center(
                                child: Text(
                                  'No team members found',
                                  style: TextStyle(
                                      color: c.textMuted, fontSize: 13),
                                ),
                              ),
                            )
                          else
                            ...filtered.map((member) {
                              final isSelected =
                                  _selectedAssigneeId == member.id;
                              return ListTile(
                                leading: _buildMemberAvatar(member, size: 36),
                                title: Text(
                                  member.name,
                                  style: TextStyle(
                                    color: c.textPrimary,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  member.title.isNotEmpty
                                      ? member.title
                                      : member.role,
                                  style: TextStyle(
                                      color: c.textMuted, fontSize: 12),
                                ),
                                trailing: isSelected
                                    ? Icon(Icons.check_circle_rounded,
                                        color: c.accentStrong, size: 20)
                                    : null,
                                onTap: () {
                                  setState(() {
                                    _selectedAssigneeId = member.id;
                                    _selectedAssignee = member;
                                  });
                                  Navigator.pop(context);
                                },
                              );
                            }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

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
          'Create Task',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Task Information
                _buildSectionHeader('Task Details', Icons.edit_note_rounded, c),
                TextFormField(
                  controller: _titleController,
                  autofocus: false,
                  style: TextStyle(color: c.textPrimary, fontSize: 15),
                  decoration: const InputDecoration(
                    labelText: 'Task Title *',
                    hintText: 'e.g. Implement OAuth Google Login',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter a task title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  style: TextStyle(color: c.textPrimary, fontSize: 14),
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    hintText:
                        'Support Sign in with Google on web and mobile client...',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),

                const Divider(height: 36, thickness: 1),

                // 2. Project & Assignee
                _buildSectionHeader(
                    'Project & Assignee', Icons.workspaces_outlined, c),

                // Project Dropdown
                AnimatedBuilder(
                  animation: _projectController,
                  builder: (context, _) {
                    final projects = _projectController.projects;
                    return DropdownButtonFormField<dynamic>(
                      initialValue: _selectedProjectId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Project *',
                        prefixIcon: Icon(Icons.folder_outlined),
                      ),
                      selectedItemBuilder: (BuildContext context) {
                        return projects.map<Widget>((ProjectModel p) {
                          Color dotColor;
                          try {
                            dotColor = Color(int.parse(
                                p.colorHex.replaceFirst('#', '0xFF')));
                          } catch (_) {
                            dotColor = colorForName(p.name);
                          }
                          return Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  p.name,
                                  style: TextStyle(
                                    color: c.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.5,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          );
                        }).toList();
                      },
                      items: projects.map((ProjectModel p) {
                        Color dotColor;
                        try {
                          dotColor = Color(
                              int.parse(p.colorHex.replaceFirst('#', '0xFF')));
                        } catch (_) {
                          dotColor = colorForName(p.name);
                        }
                        return DropdownMenuItem<dynamic>(
                          value: p.id,
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  p.name,
                                  style: TextStyle(
                                    color: c.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.5,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      validator: (val) {
                        if (val == null) return 'Please select a project';
                        return null;
                      },
                      onChanged: (val) {
                        if (val != null && val != _selectedProjectId) {
                          setState(() {
                            _selectedProjectId = val;
                          });
                          _loadProjectMembers(val);
                        }
                      },
                    );
                  },
                ),
                const SizedBox(height: 14),

                // Assignee Selector
                InkWell(
                  onTap: () => _showAssigneePicker(context, c),
                  borderRadius: BorderRadius.circular(10),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Assignee',
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      suffixIcon: _isLoadingMembers
                          ? const Padding(
                              padding: EdgeInsets.all(12.0),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : const Icon(Icons.arrow_drop_down_rounded),
                    ),
                    child: _selectedAssignee != null
                        ? Row(
                            children: [
                              _buildMemberAvatar(_selectedAssignee!, size: 24),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _selectedAssignee!.name,
                                  style: TextStyle(
                                    color: c.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.5,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            'Unassigned (Tap to select)',
                            style: TextStyle(
                              color: c.textMuted,
                              fontSize: 13.5,
                            ),
                          ),
                  ),
                ),

                const Divider(height: 36, thickness: 1),

                // 3. Priority & Status
                _buildSectionHeader(
                    'Priority & Status', Icons.flag_outlined, c),

                Text(
                  'Priority *',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _priorityOptions.map((opt) {
                    final key = opt['key']!;
                    final label = opt['label']!;
                    final selected = key == _selectedPriority;
                    final pColor = priorityColor(label);
                    return ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      selectedColor: pColor.withAlpha(45),
                      labelStyle: TextStyle(
                        color: selected ? pColor : c.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13,
                      ),
                      backgroundColor: c.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: selected ? pColor : c.border,
                        ),
                      ),
                      onSelected: (val) {
                        if (val) setState(() => _selectedPriority = key);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                Text(
                  'Initial Status *',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _statusOptions.map((opt) {
                    final key = opt['key']!;
                    final label = opt['label']!;
                    final selected = key == _selectedStatus;
                    final sColor = statusColor(label);
                    return ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      selectedColor: sColor.withAlpha(45),
                      labelStyle: TextStyle(
                        color: selected ? sColor : c.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13,
                      ),
                      backgroundColor: c.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: selected ? sColor : c.border,
                        ),
                      ),
                      onSelected: (val) {
                        if (val) setState(() => _selectedStatus = key);
                      },
                    );
                  }).toList(),
                ),

                const Divider(height: 36, thickness: 1),

                // 4. Schedule & Estimation
                _buildSectionHeader(
                    'Schedule & Estimation', Icons.calendar_today_outlined, c),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Deadline Picker Input
                    Expanded(
                      flex: 6,
                      child: InkWell(
                        onTap: _pickDeadline,
                        borderRadius: BorderRadius.circular(10),
                        child: IgnorePointer(
                          child: TextFormField(
                            controller: _deadlineController,
                            decoration: const InputDecoration(
                              labelText: 'Deadline *',
                              prefixIcon: Icon(Icons.event_outlined),
                              suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Estimated Hours
                    Expanded(
                      flex: 5,
                      child: TextFormField(
                        controller: _estimatedHoursController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        style: TextStyle(color: c.textPrimary, fontSize: 14),
                        decoration: const InputDecoration(
                          labelText: 'Est. Hours',
                          hintText: 'e.g. 8',
                          prefixIcon: Icon(Icons.access_time_rounded),
                        ),
                      ),
                    ),
                  ],
                ),

                const Divider(height: 36, thickness: 1),

                // 5. Subtasks
                Row(
                  children: [
                    Expanded(
                      child: _buildSectionHeader(
                          'Subtasks', Icons.checklist_rounded, c),
                    ),
                    if (_subtasks.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: c.accentStrong.withAlpha(30),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_subtasks.length}',
                          style: TextStyle(
                            color: c.accentStrong,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),

                // Add Subtask Row
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _subtaskInputController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _addSubtask(),
                        style: TextStyle(color: c.textPrimary, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Add a subtask...',
                          prefixIcon:
                              const Icon(Icons.add_task_rounded, size: 20),
                          filled: true,
                          fillColor: c.surface,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: c.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: c.border),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _addSubtask,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Add',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),

                if (_subtasks.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ..._subtasks.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final subtaskText = entry.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: c.border.withAlpha(150)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 18,
                            color: c.accentStrong,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              subtaskText,
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close_rounded,
                                size: 18, color: c.textMuted),
                            splashRadius: 18,
                            constraints: const BoxConstraints(),
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              setState(() => _subtasks.removeAt(idx));
                            },
                          ),
                        ],
                      ),
                    );
                  }),
                ],

                const SizedBox(height: 28),

                // Submit Button
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _handleCreateTask,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Create Task',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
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
