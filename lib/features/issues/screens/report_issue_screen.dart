import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import '../../../features/projects/controllers/project_controller.dart';
import '../../../features/projects/models/project_member_model.dart';
import '../../../features/projects/services/project_service.dart';
import '../controllers/issue_controller.dart';

/// Full screen interface to report and create a new issue
class ReportIssueScreen extends StatefulWidget {
  final dynamic initialProjectId;

  const ReportIssueScreen({super.key, this.initialProjectId});

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _stepsController = TextEditingController();
  final _environmentController = TextEditingController();

  final ProjectController _projectController = ProjectController.instance;
  final ProjectService _projectService = const ProjectService();
  final IssueController _issueController = IssueController.instance;

  dynamic _selectedProjectId;
  int? _selectedAssigneeId;

  String _selectedPriority = 'high'; // low, medium, high, critical
  String _selectedStatus = 'open'; // open, in_progress, resolved, closed

  List<ProjectMemberModel> _projectMembers = [];
  bool _isLoadingMembers = false;
  bool _isSubmitting = false;

  static const List<Map<String, dynamic>> _priorityOptions = [
    {'key': 'low', 'label': 'Low', 'color': Color(0xFF3A7BD5)},
    {'key': 'medium', 'label': 'Medium', 'color': Color(0xFFE08A2E)},
    {'key': 'high', 'label': 'High', 'color': Color(0xFFEA580C)},
    {'key': 'critical', 'label': 'Critical', 'color': Color(0xFFEF4444)},
  ];

  static const List<Map<String, dynamic>> _statusOptions = [
    {
      'key': 'open',
      'label': 'Open',
      'icon': Icons.radio_button_unchecked_rounded
    },
    {
      'key': 'in_progress',
      'label': 'In Progress',
      'icon': Icons.timelapse_rounded
    },
    {
      'key': 'resolved',
      'label': 'Resolved',
      'icon': Icons.check_circle_outline_rounded
    },
    {'key': 'closed', 'label': 'Closed', 'icon': Icons.highlight_off_rounded},
  ];

  @override
  void initState() {
    super.initState();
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
    } else if (_issueController.selectedProjectId != null) {
      final match = projects.firstWhere(
        (p) => p.id.toString() == _issueController.selectedProjectId.toString(),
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
          if (_selectedAssigneeId != null &&
              !_projectMembers.any((m) => m.id == _selectedAssigneeId)) {
            _selectedAssigneeId = null;
          }
        });
      }
    } catch (e) {
      debugPrint('⚠️ Could not load project members: $e');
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
    _stepsController.dispose();
    _environmentController.dispose();
    super.dispose();
  }

  Future<void> _submitIssue() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedProjectId == null) {
      AppToast.error('Please select a project');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final res = await _issueController.reportIssue(
        projectId: _selectedProjectId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        status: _selectedStatus,
        priority: _selectedPriority,
        assignedTo: _selectedAssigneeId,
        stepsToReproduce: _stepsController.text.trim(),
        environment: _environmentController.text.trim(),
      );

      if (mounted) {
        setState(() => _isSubmitting = false);
        if (res['success'] == true) {
          final msg =
              res['message']?.toString() ?? 'Issue reported successfully';
          AppToast.success(msg);
          Navigator.pop(context, true);
        } else {
          final msg = res['message']?.toString() ?? 'Failed to report issue';
          AppToast.error(msg);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        AppToast.error(e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final projects = _projectController.projects;

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          tooltip: 'Back',
          splashRadius: 20,
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Report Issue',
          style: TextStyle(
            fontFamily: 'Sora',
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Project Selector
              _buildSectionCard(
                c: c,
                title: 'Project *',
                icon: Icons.workspaces_rounded,
                child: projects.isEmpty
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: c.border),
                        ),
                        child: Text('Loading projects...',
                            style: TextStyle(color: c.textMuted)),
                      )
                    : DropdownButtonFormField<dynamic>(
                        initialValue: _selectedProjectId,
                        decoration: InputDecoration(
                          isDense: true,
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
                        items: projects.map((p) {
                          return DropdownMenuItem<dynamic>(
                            value: p.id,
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: p.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  p.name,
                                  style: TextStyle(
                                    color: c.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null && val != _selectedProjectId) {
                            setState(() {
                              _selectedProjectId = val;
                              _selectedAssigneeId = null;
                            });
                            _loadProjectMembers(val);
                          }
                        },
                        validator: (val) =>
                            val == null ? 'Please select a project' : null,
                      ),
              ),
              const SizedBox(height: 14),

              // Title and Description Card
              _buildSectionCard(
                c: c,
                title: 'Issue Details',
                icon: Icons.title_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Title *',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _titleController,
                      style: TextStyle(color: c.textPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'e.g. Dark mode flicker on initial page load',
                        hintStyle: TextStyle(
                            color: c.textMuted.withAlpha(140), fontSize: 13.5),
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
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please provide a descriptive title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      style: TextStyle(color: c.textPrimary, fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText:
                            'When refreshing in dark mode, white background flashes for 100ms.',
                        hintStyle: TextStyle(
                            color: c.textMuted.withAlpha(140), fontSize: 13),
                        contentPadding: const EdgeInsets.all(12),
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
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Priority Selection Card
              _buildSectionCard(
                c: c,
                title: 'Priority',
                icon: Icons.flag_outlined,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _priorityOptions.map((opt) {
                    final key = opt['key'] as String;
                    final label = opt['label'] as String;
                    final color = opt['color'] as Color;
                    final isSelected = _selectedPriority == key;

                    return ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                                color: color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Text(label),
                        ],
                      ),
                      selected: isSelected,
                      selectedColor: color.withAlpha(30),
                      labelStyle: TextStyle(
                        color: isSelected ? color : c.textPrimary,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 12.5,
                      ),
                      backgroundColor: c.pageBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected ? color : c.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedPriority = key),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // Status Selection Card
              _buildSectionCard(
                c: c,
                title: 'Status',
                icon: Icons.hourglass_top_rounded,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _statusOptions.map((opt) {
                    final key = opt['key'] as String;
                    final label = opt['label'] as String;
                    final icon = opt['icon'] as IconData;
                    final isSelected = _selectedStatus == key;

                    return ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon,
                              size: 14,
                              color: isSelected ? c.accent : c.textMuted),
                          const SizedBox(width: 6),
                          Text(label),
                        ],
                      ),
                      selected: isSelected,
                      selectedColor: c.accent.withAlpha(30),
                      labelStyle: TextStyle(
                        color: isSelected ? c.accent : c.textPrimary,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 12.5,
                      ),
                      backgroundColor: c.pageBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected ? c.accent : c.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      onSelected: (_) => setState(() => _selectedStatus = key),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // Assignee Selection Card
              _buildSectionCard(
                c: c,
                title: 'Assigned To',
                icon: Icons.person_outline_rounded,
                child: _isLoadingMembers
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: c.border),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: c.accent),
                            ),
                            const SizedBox(width: 10),
                            Text('Loading members...',
                                style: TextStyle(
                                    color: c.textMuted, fontSize: 13)),
                          ],
                        ),
                      )
                    : DropdownButtonFormField<int?>(
                        initialValue: _selectedAssigneeId,
                        decoration: InputDecoration(
                          isDense: true,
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
                        items: [
                          DropdownMenuItem<int?>(
                            value: null,
                            child: Row(
                              children: [
                                Icon(Icons.person_off_outlined,
                                    size: 18, color: c.textMuted),
                                const SizedBox(width: 8),
                                Text(
                                  'Unassigned',
                                  style: TextStyle(
                                      color: c.textMuted, fontSize: 13.5),
                                ),
                              ],
                            ),
                          ),
                          ..._projectMembers.map((m) {
                            return DropdownMenuItem<int?>(
                              value: m.id,
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: c.accent.withAlpha(30),
                                    child: Text(
                                      m.name.isNotEmpty
                                          ? m.name[0].toUpperCase()
                                          : '?',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: c.accent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    m.name,
                                    style: TextStyle(
                                      color: c.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  if (m.role.isNotEmpty) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      '(${m.role})',
                                      style: TextStyle(
                                          color: c.textMuted, fontSize: 11),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedAssigneeId = val;
                          });
                        },
                      ),
              ),
              const SizedBox(height: 14),

              // Steps to Reproduce & Environment Card
              _buildSectionCard(
                c: c,
                title: 'Reproduction & Environment',
                icon: Icons.bug_report_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Steps to Reproduce',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _stepsController,
                      maxLines: 4,
                      style: TextStyle(color: c.textPrimary, fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText:
                            '1. Set theme to dark.\n2. Hard refresh.\n3. Observe header background flash.',
                        hintStyle: TextStyle(
                            color: c.textMuted.withAlpha(140), fontSize: 12.5),
                        contentPadding: const EdgeInsets.all(12),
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
                    const SizedBox(height: 14),
                    Text(
                      'Environment',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _environmentController,
                      style: TextStyle(color: c.textPrimary, fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: 'e.g. Chrome 124 / Windows 11',
                        hintStyle: TextStyle(
                            color: c.textMuted.withAlpha(140), fontSize: 13),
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.border, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              onPressed: _isSubmitting ? null : _submitIssue,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Report Issue',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required AppColors c,
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: c.accent),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
