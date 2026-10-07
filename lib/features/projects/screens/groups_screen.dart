import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/app/app_state.dart';
import 'package:sarachat/shared/widgets/pills.dart';
import 'package:sarachat/shared/widgets/app_bar_actions.dart';
import 'package:sarachat/shared/widgets/shimmer_loading.dart';
import 'package:sarachat/features/projects/controllers/project_controller.dart';
import 'package:sarachat/features/projects/models/project_model.dart';
import 'package:sarachat/core/storage/session_manager.dart';
import 'package:sarachat/core/error/api_error_handler.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/projects/data/models/project.dart';
import 'package:sarachat/features/chat/screens/chat_screen.dart';
import 'package:sarachat/features/projects/screens/create_project_screen.dart';
import 'package:sarachat/features/projects/project_details/screens/project_details_screen.dart';

/// Production Projects Screen consuming live data from GET {{baseUrl}}/projects?status=active
class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final ProjectController _controller = ProjectController.instance;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerUpdate);
    _controller.fetchProjects();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _searchController.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  /// Strict validation of Admin privileges
  bool _isAdminUser() {
    final sessionRole = SessionManager.instance.role.toLowerCase().trim();
    if (sessionRole == 'admin') return true;
    if (sessionRole == 'manager' || sessionRole == 'employee') return false;
    return AppStateScope.of(context).isAdmin;
  }

  /// Shows professional confirmation dialog and deletes project via DELETE API
  Future<void> _confirmAndDeleteProject(ProjectModel project) async {
    if (project.id <= 0) {
      AppToast.error('Invalid project identifier. Cannot delete project.');
      return;
    }

    if (!_isAdminUser()) {
      AppToast.error('Only administrators are authorized to delete projects.');
      return;
    }

    final c = context.colors;
    bool isProcessing = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
              contentPadding: const EdgeInsets.symmetric(horizontal: 22),
              actionsPadding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              title: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.red.withAlpha(31),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.red,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Delete Project?',
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Are you sure you want to delete "${project.name}"?',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This action will permanently delete the project and all its associated data. This action cannot be undone.',
                    style: TextStyle(
                      color: c.textMuted,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed:
                      isProcessing ? null : () => Navigator.pop(dialogCtx),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: c.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: isProcessing
                      ? null
                      : () async {
                          setDialogState(() => isProcessing = true);
                          try {
                            final message =
                                await _controller.deleteProject(project.id);
                            if (dialogCtx.mounted) {
                              Navigator.pop(dialogCtx);
                            }
                            AppToast.success(message);
                            unawaited(
                                _controller.fetchProjects(isRefresh: true));
                          } catch (e) {
                            setDialogState(() => isProcessing = false);
                            final errorMsg = ApiErrorHandler.handle(e).message;
                            AppToast.error(errorMsg);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                  ),
                  child: isProcessing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.delete_forever_rounded, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Delete',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Opens dialog to update project progress from 0-100%
  void _openQuickProgressDialog(ProjectModel project) {
    if (project.id <= 0) {
      AppToast.error('Invalid project identifier. Cannot update progress.');
      return;
    }

    final c = context.colors;
    int selectedProgress = project.progress;
    final textController =
        TextEditingController(text: selectedProgress.toString());
    String? validationError;
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            Color progressColor;
            if (selectedProgress < 30) {
              progressColor = const Color(0xFFF59E0B);
            } else if (selectedProgress < 75) {
              progressColor = c.accent;
            } else {
              progressColor = const Color(0xFF10B981);
            }

            void updateProgressValue(int val) {
              final clamped = val.clamp(0, 100);
              setSheetState(() {
                selectedProgress = clamped;
                textController.text = clamped.toString();
                validationError = null;
              });
            }

            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: c.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: c.accentSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.tune_rounded,
                              color: c.accentStrong, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Update Project Progress',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: c.textPrimary,
                                ),
                              ),
                              Text(
                                project.name,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: c.textMuted,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: c.textMuted, size: 20),
                          onPressed: isSubmitting
                              ? null
                              : () => Navigator.pop(sheetContext),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 18, horizontal: 16),
                      decoration: BoxDecoration(
                        color: c.pageBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: c.border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '$selectedProgress',
                                style: TextStyle(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w900,
                                  color: progressColor,
                                  letterSpacing: -1,
                                ),
                              ),
                              Text(
                                '%',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: progressColor.withAlpha(204),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            selectedProgress == 100
                                ? 'Project Complete 🎉'
                                : selectedProgress == 0
                                    ? 'Not Started'
                                    : 'In Progress',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: c.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SliderTheme(
                      data: SliderTheme.of(ctx).copyWith(
                        activeTrackColor: progressColor,
                        inactiveTrackColor: c.border,
                        thumbColor: progressColor,
                        overlayColor: progressColor.withAlpha(51),
                        trackHeight: 6,
                        thumbShape:
                            const RoundSliderThumbShape(enabledThumbRadius: 10),
                      ),
                      child: Slider(
                        value: selectedProgress.toDouble(),
                        min: 0,
                        max: 100,
                        divisions: 100,
                        label: '$selectedProgress%',
                        onChanged: isSubmitting
                            ? null
                            : (double val) => updateProgressValue(val.round()),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [0, 25, 50, 75, 100].map((preset) {
                          final isSelected = selectedProgress == preset;
                          return InkWell(
                            onTap: isSubmitting
                                ? null
                                : () => updateProgressValue(preset),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: isSelected ? progressColor : c.pageBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected ? progressColor : c.border,
                                ),
                              ),
                              child: Text(
                                '$preset%',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      isSelected ? Colors.white : c.textMuted,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: textController,
                      keyboardType: TextInputType.number,
                      enabled: !isSubmitting,
                      decoration: InputDecoration(
                        hintText: 'Enter 0 - 100',
                        suffixText: '%',
                        errorText: validationError,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: c.border),
                        ),
                      ),
                      onChanged: (val) {
                        final parsed = int.tryParse(val.trim());
                        if (parsed == null || parsed < 0 || parsed > 100) {
                          setSheetState(() {
                            validationError =
                                'Please enter an integer between 0 and 100';
                          });
                        } else {
                          setSheetState(() {
                            validationError = null;
                            selectedProgress = parsed;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isSubmitting
                                ? null
                                : () => Navigator.pop(sheetContext),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: isSubmitting
                                ? null
                                : () async {
                                    final entered = int.tryParse(
                                        textController.text.trim());
                                    if (entered == null ||
                                        entered < 0 ||
                                        entered > 100) {
                                      setSheetState(() {
                                        validationError =
                                            'Progress must be an integer between 0 and 100';
                                      });
                                      return;
                                    }

                                    setSheetState(() {
                                      isSubmitting = true;
                                      validationError = null;
                                    });

                                    try {
                                      final res = await _controller
                                          .updateProjectProgress(
                                        project.id,
                                        entered,
                                      );

                                      if (sheetContext.mounted) {
                                        Navigator.pop(sheetContext);
                                      }

                                      final successMsg =
                                          res['message']?.toString() ??
                                              'Project progress updated';
                                      AppToast.success(successMsg);
                                    } catch (e) {
                                      setSheetState(() => isSubmitting = false);
                                      final errorMsg =
                                          ApiErrorHandler.handle(e).message;
                                      AppToast.error(errorMsg);
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: c.accent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation(Colors.white),
                                    ),
                                  )
                                : const Text('Save Progress',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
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

  void _openCreateProjectScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateProjectScreen(),
      ),
    ).then((val) {
      if (val == true && mounted) {
        _controller.fetchProjects(isRefresh: true);
      }
    });
  }

  void _openProjectChat(ProjectModel project) {
    // Map live ProjectModel to legacy UI Project object for ChatScreen integration
    final legacyProject = Project(
      id: project.id.toString(),
      name: project.name,
      status: project.status,
      progress: project.progress,
      totalTasks: project.tasksCount,
      doneTasks: (project.tasksCount * (project.progress / 100.0)).round(),
      deadline: project.formattedDeadline,
      teamIds: const [],
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(initialProject: legacyProject),
      ),
    ).then((_) {
      if (mounted) {
        _controller.fetchProjects(isRefresh: true);
      }
    });
  }

  void _showProjectOptionsSheet(ProjectModel project) {
    final c = context.colors;
    final isAdmin = _isAdminUser();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                            color: project.color, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          project.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading:
                      Icon(Icons.chat_bubble_outline_rounded, color: c.accent),
                  title: const Text('Open Chat'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _openProjectChat(project);
                  },
                ),
                ListTile(
                  leading:
                      Icon(Icons.info_outline_rounded, color: c.textPrimary),
                  title: const Text('Project Details'),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProjectDetailsScreen(
                          projectId: project.id,
                          projectModel: project,
                          projectName: project.name,
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: Icon(Icons.tune_rounded, color: c.textPrimary),
                  title: const Text('Update Progress'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _openQuickProgressDialog(project);
                  },
                ),
                if (isAdmin)
                  ListTile(
                    leading: const Icon(Icons.delete_forever_rounded,
                        color: Colors.red),
                    title: const Text('Delete Project',
                        style: TextStyle(
                            color: Colors.red, fontWeight: FontWeight.w600)),
                    onTap: () {
                      Navigator.pop(ctx);
                      _confirmAndDeleteProject(project);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static const List<Map<String, dynamic>> _projectStatusOptions = [
    {'value': '', 'label': 'All', 'color': Color(0xFF9CA3AF)},
    {'value': 'planning', 'label': 'Planning', 'color': Color(0xFF6B7280)},
    {'value': 'active', 'label': 'Active', 'color': Color(0xFF10B981)},
    {
      'value': 'in_progress',
      'label': 'In Progress',
      'color': Color(0xFF3B82F6)
    },
    {'value': 'testing', 'label': 'Testing', 'color': Color(0xFF8B5CF6)},
    {'value': 'delayed', 'label': 'Delayed', 'color': Color(0xFFEF4444)},
    {'value': 'on_hold', 'label': 'On Hold', 'color': Color(0xFFF59E0B)},
    {'value': 'completed', 'label': 'Completed', 'color': Color(0xFF059669)},
  ];

  String _getStatusLabel(String status) {
    final match = _projectStatusOptions.firstWhere(
      (opt) => opt['value'] == status,
      orElse: () => {'label': status.isEmpty ? 'All' : status},
    );
    return match['label'] as String;
  }

  Widget _buildStatusFilterMenu(AppColors c) {
    final currentStatus = _controller.selectedStatus;
    final bool isFilterActive =
        currentStatus.isNotEmpty && currentStatus != 'all';

    return PopupMenuButton<String>(
      icon: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            isFilterActive
                ? Icons.filter_alt_rounded
                : Icons.filter_list_rounded,
            color: isFilterActive ? c.accent : null,
            size: 22,
          ),
          if (isFilterActive)
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: c.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.surface, width: 1.2),
                ),
              ),
            ),
        ],
      ),
      tooltip: 'Filter by status',
      elevation: 6,
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.border.withAlpha(100)),
      ),
      onSelected: (String status) {
        _controller.setStatusFilter(status);
        final label = _getStatusLabel(status);
        AppToast.info(
            status.isEmpty ? 'Showing all projects' : 'Filter: $label');
      },
      itemBuilder: (context) {
        return [
          PopupMenuItem<String>(
            enabled: false,
            height: 32,
            child: Text(
              'FILTER BY STATUS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: c.textMuted,
              ),
            ),
          ),
          const PopupMenuDivider(height: 1),
          ..._projectStatusOptions.map((opt) {
            final val = opt['value'] as String;
            final label = opt['label'] as String;
            final color = opt['color'] as Color;
            final isSelected =
                currentStatus == val || (currentStatus.isEmpty && val.isEmpty);

            return PopupMenuItem<String>(
              value: val,
              height: 42,
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? c.accent : c.textPrimary,
                      ),
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: c.accent,
                    ),
                ],
              ),
            );
          }),
        ];
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final canCreateProject = AppStateScope.of(context).isManagerPlus;
    final filteredProjects = _controller.filteredProjects;

    return Scaffold(
      backgroundColor: c.pageBg,
      floatingActionButton: canCreateProject
          ? FloatingActionButton(
              heroTag: 'groups_fab',
              onPressed: _openCreateProjectScreen,
              backgroundColor: c.accent,
              foregroundColor: Colors.white,
              elevation: 3,
              tooltip: 'New Project',
              child: const Icon(Icons.add_rounded, size: 24),
            )
          : null,
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: TextStyle(color: c.textPrimary, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Search projects...',
                  hintStyle: TextStyle(color: c.textMuted),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (val) => _controller.setSearchQuery(val.trim()),
              )
            : const Text(
                'Projects',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
              ),
        actions: [
          if (_isSearching)
            IconButton(
              icon: const Icon(Icons.close_rounded),
              tooltip: 'Close search',
              onPressed: () {
                setState(() {
                  _searchController.clear();
                  _controller.setSearchQuery('');
                  _isSearching = false;
                });
              },
            )
          else
            SaraAppBarActions(
              leadingActions: [
                IconButton(
                  icon: const Icon(Icons.search_rounded),
                  tooltip: 'Search projects',
                  onPressed: () => setState(() => _isSearching = true),
                ),
              ],
              trailingActions: [
                _buildStatusFilterMenu(c),
              ],
            ),
        ],
      ),
      body: RefreshIndicator(
        color: c.accent,
        onRefresh: () => _controller.fetchProjects(isRefresh: true),
        child: Column(
          children: [
            if (_controller.selectedStatus.isNotEmpty &&
                _controller.selectedStatus != 'all')
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: c.accent.withAlpha(18),
                  border:
                      Border(bottom: BorderSide(color: c.border.withAlpha(60))),
                ),
                child: Row(
                  children: [
                    Icon(Icons.filter_alt_outlined, size: 15, color: c.accent),
                    const SizedBox(width: 6),
                    Text(
                      'Status: ${_getStatusLabel(_controller.selectedStatus)}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: c.accent,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => _controller.setStatusFilter(''),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        child: Row(
                          children: [
                            Text(
                              'Clear',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: c.textMuted,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(Icons.close_rounded,
                                size: 14, color: c.textMuted),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: _buildContent(c, filteredProjects),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(AppColors c, List<ProjectModel> projects) {
    if (_controller.isLoading) {
      return _buildLoadingSkeleton(c);
    }

    if (_controller.errorMessage != null && _controller.projects.isEmpty) {
      return _buildErrorState(c, _controller.errorMessage!);
    }

    if (projects.isEmpty) {
      return _buildEmptyState(c);
    }

    return ListView.separated(
      physics:
          const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      itemCount: projects.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        indent: 76,
        endIndent: 16,
        color: c.border.withAlpha(120),
      ),
      itemBuilder: (context, index) {
        final project = projects[index];
        final projColor = project.color;
        final hasUnread = project.messagesCount > 0;

        String subtitleText = project.description.isNotEmpty
            ? project.description
            : '${project.membersCount} members · ${project.tasksCount} tasks · ${project.progress}% completed';

        return InkWell(
          onTap: () => _openProjectChat(project),
          onLongPress: () => _showProjectOptionsSheet(project),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            child: Row(
              children: [
                // Project Avatar
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: projColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: projColor.withAlpha(40),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    project.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Project Info & Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              project.name,
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          StatusPill(project.status),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitleText,
                        style: TextStyle(
                          color: hasUnread ? c.textPrimary : c.textMuted,
                          fontSize: 13.5,
                          fontWeight:
                              hasUnread ? FontWeight.w600 : FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Time / Deadline & Unread Badge
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      project.formattedDeadline,
                      style: TextStyle(
                        color: hasUnread ? c.accent : c.textMuted,
                        fontSize: 12,
                        fontWeight:
                            hasUnread ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 5),
                    if (project.messagesCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6.5,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: c.accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${project.messagesCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 18),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Shimmer loading skeleton matching the original list items
  Widget _buildLoadingSkeleton(AppColors c) {
    return AppShimmer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 8,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          indent: 76,
          endIndent: 16,
          color: c.border.withAlpha(120),
        ),
        itemBuilder: (_, __) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              ShimmerBox(width: 50, height: 50, borderRadius: 16),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ShimmerBox(width: 130, height: 16, borderRadius: 6),
                        ShimmerBox(width: 55, height: 14, borderRadius: 8),
                      ],
                    ),
                    SizedBox(height: 8),
                    ShimmerBox(width: 210, height: 12, borderRadius: 4),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.all(Radius.circular(2)),
                            child:
                                ShimmerBox(width: double.infinity, height: 4),
                          ),
                        ),
                        SizedBox(width: 12),
                        ShimmerBox(width: 28, height: 10, borderRadius: 4),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10),
              ShimmerBox(width: 16, height: 24, borderRadius: 4),
            ],
          ),
        ),
      ),
    );
  }

  /// Empty state
  Widget _buildEmptyState(AppColors c) {
    final status = _controller.selectedStatus;
    final emptyMsg = _controller.searchQuery.isNotEmpty
        ? 'No projects match "${_controller.searchQuery}"'
        : (status.isNotEmpty && status != 'all'
            ? 'No ${_getStatusLabel(status).toLowerCase()} projects found.'
            : 'You have no active projects yet.');

    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.workspaces_outlined, size: 56, color: c.textMuted),
            const SizedBox(height: 16),
            Text(
              'No projects found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              emptyMsg,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textMuted, fontSize: 14),
            ),
            if (status.isNotEmpty &&
                status != 'all' &&
                _controller.searchQuery.isEmpty) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _controller.setStatusFilter(''),
                icon: const Icon(Icons.filter_list_off_rounded, size: 16),
                label: const Text('Show All Projects'),
              ),
            ],
            if (_controller.searchQuery.isNotEmpty) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  _searchController.clear();
                  _controller.setSearchQuery('');
                  setState(() => _isSearching = false);
                },
                icon: const Icon(Icons.clear_rounded, size: 16),
                label: const Text('Clear Search'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Error state with retry CTA
  Widget _buildErrorState(AppColors c, String message) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded, size: 48, color: c.danger),
            const SizedBox(height: 16),
            Text(
              'Unable to load projects',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textMuted, fontSize: 14),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _controller.fetchProjects(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
