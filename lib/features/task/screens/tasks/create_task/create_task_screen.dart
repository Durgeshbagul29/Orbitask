import 'package:flutter/material.dart';
import 'package:projectchat/core/error/app_exception.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/project/controllers/project_controller.dart';
import 'package:projectchat/features/project/models/project_member_model.dart';
import 'package:projectchat/features/project/services/project_service.dart';
import 'package:projectchat/features/task/controllers/task_controller.dart';
import 'package:projectchat/features/task/screens/tasks/create_task/widgets/create_task_assignee_picker_sheet.dart';
import 'package:projectchat/features/task/screens/tasks/create_task/widgets/create_task_chip_selector.dart';
import 'package:projectchat/features/task/screens/tasks/create_task/widgets/create_task_project_dropdown.dart';
import 'package:projectchat/features/task/screens/tasks/create_task/widgets/create_task_section_header.dart';
import 'package:projectchat/features/task/screens/tasks/create_task/widgets/create_task_subtasks_section.dart';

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
                const CreateTaskSectionHeader(
                  title: 'Task Details',
                  icon: Icons.edit_note_rounded,
                ),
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
                const CreateTaskSectionHeader(
                  title: 'Project & Assignee',
                  icon: Icons.workspaces_outlined,
                ),

                CreateTaskProjectDropdown(
                  projectController: _projectController,
                  selectedProjectId: _selectedProjectId,
                  onChanged: (val) {
                    if (val != null && val != _selectedProjectId) {
                      setState(() => _selectedProjectId = val);
                      _loadProjectMembers(val);
                    }
                  },
                ),
                const SizedBox(height: 14),

                // Assignee Selector
                InkWell(
                  onTap: () => showCreateTaskAssigneePickerSheet(
                    context: context,
                    projectMembers: _projectMembers,
                    selectedAssigneeId: _selectedAssigneeId,
                    isLoadingMembers: _isLoadingMembers,
                    onSelected: (member) {
                      setState(() {
                        _selectedAssigneeId = member?.id;
                        _selectedAssignee = member;
                      });
                    },
                  ),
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
                              CreateTaskMemberAvatar(
                                member: _selectedAssignee!,
                                size: 24,
                              ),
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
                const CreateTaskSectionHeader(
                  title: 'Priority & Status',
                  icon: Icons.flag_outlined,
                ),

                CreateTaskChipSelector(
                  label: 'Priority *',
                  options: _priorityOptions,
                  selectedKey: _selectedPriority,
                  colorResolver: priorityColor,
                  onSelected: (key) => setState(() => _selectedPriority = key),
                ),
                const SizedBox(height: 16),

                CreateTaskChipSelector(
                  label: 'Initial Status *',
                  options: _statusOptions,
                  selectedKey: _selectedStatus,
                  colorResolver: statusColor,
                  runSpacing: 8,
                  onSelected: (key) => setState(() => _selectedStatus = key),
                ),

                const Divider(height: 36, thickness: 1),

                // 4. Schedule & Estimation
                const CreateTaskSectionHeader(
                  title: 'Schedule & Estimation',
                  icon: Icons.calendar_today_outlined,
                ),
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
                CreateTaskSubtasksSection(
                  inputController: _subtaskInputController,
                  subtasks: _subtasks,
                  onAddSubtask: _addSubtask,
                  onRemoveSubtask: (idx) {
                    setState(() => _subtasks.removeAt(idx));
                  },
                ),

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
