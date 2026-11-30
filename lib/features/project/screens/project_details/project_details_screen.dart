import 'dart:async';
import 'package:flutter/material.dart';
import 'package:projectchat/app/app_state.dart';
import 'package:projectchat/core/error/api_error_handler.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/data/widgets/app_system_ui_overlay.dart';
import 'package:projectchat/features/wiki/screens/project_wiki/project_wiki_screen.dart';

import '../chat/chat_screen.dart';
import '../../models/project.dart';
import '../../models/project_details_model.dart';
import '../../models/project_member_model.dart';
import '../../models/project_model.dart';
import '../../controllers/project_details_controller.dart';
import 'widgets/add_project_member_sheet.dart';
import 'widgets/project_action_menu.dart';
import 'widgets/project_details_shimmer.dart';
import 'widgets/project_files_tab.dart';
import 'widgets/project_meetings_tab.dart';
import 'widgets/project_wiki_tab.dart';

/// WhatsApp Group Details-style Project Screen.
/// Features a dynamic collapsing SliverAppBar where the project name moves into the App Bar,
/// clean tab navigation (Members, Overview, Tasks, Files, Activity), quick actions,
/// and an Admin-only Delete Group action at the bottom.
class ProjectDetailsScreen extends StatefulWidget {
  final Project? project;
  final ProjectModel? projectModel;
  final dynamic projectId;
  final String? projectName;

  const ProjectDetailsScreen({
    super.key,
    this.project,
    this.projectModel,
    this.projectId,
    this.projectName,
  });

  @override
  State<ProjectDetailsScreen> createState() => _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends State<ProjectDetailsScreen> {
  late final ProjectDetailsController _controller;
  final ScrollController _scrollController = ScrollController();

  // 0: Members, 1: Overview, 2: Tasks, 3: Files, 4: Activity
  int _selectedTab = 0;
  String _memberSearchQuery = '';
  final TextEditingController _memberSearchController = TextEditingController();
  String _taskFilter = 'all';

  dynamic get _resolvedProjectId {
    if (widget.projectId != null &&
        widget.projectId != 0 &&
        widget.projectId.toString() != '0') {
      return widget.projectId;
    }
    if (widget.projectModel != null && widget.projectModel!.id > 0) {
      return widget.projectModel!.id;
    }
    if (widget.project != null) {
      final parsed = int.tryParse(widget.project!.id.toString());
      if (parsed != null && parsed > 0) return parsed;
      if (widget.project!.id.isNotEmpty && widget.project!.id != '0') {
        return widget.project!.id;
      }
    }
    return widget.projectId ?? 1;
  }

  String get _resolvedProjectName {
    if (_controller.project != null && _controller.project!.name.isNotEmpty) {
      return _controller.project!.name;
    }
    if (widget.projectModel != null && widget.projectModel!.name.isNotEmpty) {
      return widget.projectModel!.name;
    }
    if (widget.project != null && widget.project!.name.isNotEmpty) {
      return widget.project!.name;
    }
    return widget.projectName ?? 'Project Details';
  }

  bool _isAdminUser() {
    final sessionRole = SessionManager.instance.role.toLowerCase().trim();
    if (sessionRole == 'admin') return true;
    if (sessionRole == 'manager' || sessionRole == 'employee') return false;
    return AppStateScope.of(context).isAdmin;
  }

  bool _canManageMembers() {
    final sessionRole = SessionManager.instance.role.toLowerCase().trim();
    return sessionRole == 'admin' || sessionRole == 'manager' || _isAdminUser();
  }

  @override
  void initState() {
    super.initState();
    _controller = ProjectDetailsController(projectId: _resolvedProjectId);
    _controller.addListener(_onControllerUpdate);
    _controller.fetchProjectDetails();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _memberSearchController.dispose();
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  Future<void> _handleRefresh() async {
    await _controller.fetchProjectDetails(isRefresh: true);
  }

  void _openChat() {
    final projectModel = _controller.project;
    final pid = _resolvedProjectId;
    final pname = _resolvedProjectName;

    final legacyProject = Project(
      id: pid.toString(),
      name: pname,
      status: projectModel?.status ?? 'active',
      progress: projectModel?.progress ?? 0,
      totalTasks: projectModel?.tasks.length ?? 0,
      doneTasks: projectModel?.tasks.where((t) => t.isCompleted).length ?? 0,
      deadline: projectModel?.formattedDeadline ?? 'No deadline',
      teamIds: const [],
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          initialProject: legacyProject,
          projectId: pid,
          projectName: pname,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PROGRESS UPDATE MODAL (0 - 100%)
  // ---------------------------------------------------------------------------
  void _openProgressUpdateDialog() {
    final currentProgress = _controller.project?.progress ?? 0;
    int selectedProgress = currentProgress;
    final textController =
        TextEditingController(text: selectedProgress.toString());
    String? validationError;
    bool isSubmitting = false;
    final c = context.colors;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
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
                                _resolvedProjectName,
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
                              : () => Navigator.pop(sheetCtx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Large percentage indicator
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
                                  color: progressColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: selectedProgress / 100.0,
                              minHeight: 8,
                              backgroundColor: c.border,
                              valueColor: AlwaysStoppedAnimation(progressColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Slider
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: progressColor,
                        inactiveTrackColor: c.border,
                        thumbColor: progressColor,
                        overlayColor: progressColor.withValues(alpha: 0.15),
                        trackHeight: 6,
                        thumbShape:
                            const RoundSliderThumbShape(enabledThumbRadius: 10),
                      ),
                      child: Slider(
                        value: selectedProgress.toDouble(),
                        min: 0,
                        max: 100,
                        divisions: 100,
                        onChanged: isSubmitting
                            ? null
                            : (val) {
                                setSheetState(() {
                                  selectedProgress = val.round();
                                  textController.text =
                                      selectedProgress.toString();
                                  validationError = null;
                                });
                              },
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Numeric TextField
                    TextField(
                      controller: textController,
                      keyboardType: TextInputType.number,
                      enabled: !isSubmitting,
                      decoration: InputDecoration(
                        labelText: 'Progress percentage (0 - 100)',
                        suffixText: '%',
                        errorText: validationError,
                      ),
                      onChanged: (val) {
                        final parsed = int.tryParse(val.trim());
                        if (parsed == null || parsed < 0 || parsed > 100) {
                          setSheetState(() {
                            validationError =
                                'Enter a valid number between 0 and 100';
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

                    // Actions
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isSubmitting
                                ? null
                                : () => Navigator.pop(sheetCtx),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: BorderSide(color: c.border),
                            ),
                            child: Text('Cancel',
                                style: TextStyle(color: c.textPrimary)),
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
                                            'Progress must be between 0 and 100';
                                      });
                                      return;
                                    }

                                    setSheetState(() => isSubmitting = true);
                                    try {
                                      final res = await _controller
                                          .updateProgress(entered);
                                      if (sheetCtx.mounted)
                                        Navigator.pop(sheetCtx);
                                      final msg = res['message']?.toString() ??
                                          'Project progress updated';
                                      AppToast.success(msg);
                                    } catch (e) {
                                      setSheetState(() => isSubmitting = false);
                                      AppToast.error(e.toString());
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
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation(Colors.white),
                                    ),
                                  )
                                : const Text(
                                    'Save Progress',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // ADD MEMBER BOTTOM SHEET (Calls GET available-members & POST members)
  // ---------------------------------------------------------------------------
  void _openAddMemberSheet() {
    AddProjectMemberSheet.show(
      context,
      projectId: _resolvedProjectId,
      projectName: _resolvedProjectName,
      onMemberAdded: () => _controller.fetchProjectDetails(isRefresh: true),
    );
  }

  // ---------------------------------------------------------------------------
  // DELETE PROJECT CONFIRMATION DIALOG (ADMIN ONLY)
  // Calls DELETE {{baseUrl}}/projects/{{projectId}}
  // Response: {"success": true, "message": "Project deleted successfully"}
  // ---------------------------------------------------------------------------
  Future<void> _confirmAndDeleteProject() async {
    final pid = _resolvedProjectId;
    if (pid == null || pid == 0) {
      AppToast.error('Invalid project identifier. Cannot delete.');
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
                      color: Colors.red.withValues(alpha: 0.12),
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
                    'Are you sure you want to delete "$_resolvedProjectName"?',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This action will permanently delete the project and all its associated tasks, messages, and files. This action cannot be undone.',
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
                        color: c.textMuted, fontWeight: FontWeight.w600),
                  ),
                ),
                ElevatedButton(
                  onPressed: isProcessing
                      ? null
                      : () async {
                          setDialogState(() => isProcessing = true);
                          try {
                            // Call live DELETE API: {{baseUrl}}/projects/{{projectId}}
                            final message = await _controller.deleteProject();
                            if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                            AppToast.success(message);
                            if (mounted) {
                              Navigator.of(context)
                                  .popUntil((route) => route.isFirst);
                            }
                          } catch (e) {
                            setDialogState(() => isProcessing = false);
                            AppToast.error(ApiErrorHandler.handle(e).message);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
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
                            Text('Delete',
                                style: TextStyle(fontWeight: FontWeight.bold)),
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

  // ---------------------------------------------------------------------------
  // MEMBER PROFILE SHEET
  // ---------------------------------------------------------------------------
  void _showMemberProfileSheet(ProjectMemberModel member) {
    final c = context.colors;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: c.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            CircleAvatar(
              radius: 32,
              backgroundColor: member.color,
              child: Text(
                member.initials,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              member.name,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              member.title.isNotEmpty ? member.title : member.roleDisplay,
              style: TextStyle(fontSize: 13, color: c.textMuted),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.email_outlined, color: c.textMuted, size: 20),
              title: Text(member.email,
                  style: TextStyle(fontSize: 13.5, color: c.textPrimary)),
              contentPadding: EdgeInsets.zero,
            ),
            if (_canManageMembers() &&
                member.id != SessionManager.instance.userId) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    try {
                      final msg = await _controller.removeMember(member.id);
                      AppToast.success(msg);
                    } catch (e) {
                      AppToast.error(e.toString());
                    }
                  },
                  icon: const Icon(Icons.person_remove_outlined,
                      size: 18, color: Colors.red),
                  label: const Text('Remove from Project',
                      style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // MAIN BUILD
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (_controller.isLoading) {
      return Scaffold(
        backgroundColor: c.pageBg,
        body: const SafeArea(child: ProjectDetailsShimmer()),
      );
    }

    if (_controller.errorMessage != null && _controller.project == null) {
      return Scaffold(
        backgroundColor: c.pageBg,
        body: SafeArea(child: _buildErrorState(c)),
      );
    }

    final project = _controller.project ??
        ProjectDetailModel(
          id: _resolvedProjectId is int ? _resolvedProjectId : 0,
          name: _resolvedProjectName,
        );

    final projectColor = project.color;
    final members = _controller.members;

    return AppSystemUiOverlay(
      navigationBarColor: c.pageBg,
      child: Scaffold(
        backgroundColor: c.pageBg,
        body: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: _handleRefresh,
            color: c.accent,
            child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // 1. WhatsApp-Style Collapsing SliverAppBar
            SliverAppBar(
              pinned: true,
              floating: false,
              expandedHeight: 168,
              backgroundColor: c.surface,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                ),
                color: c.textPrimary,
                tooltip: 'Back',
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                ProjectActionMenu(
                  projectId: project.id,
                  projectName: project.name,
                  isAdmin: _isAdminUser(),
                  onUpdateProgress: _openProgressUpdateDialog,
                  onAddMembers: _openAddMemberSheet,
                  onOpenChat: _openChat,
                  onDeleteProject: _confirmAndDeleteProject,
                ),
              ],
              flexibleSpace: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final top = constraints.biggest.height;
                  final isCollapsed = top <=
                      kToolbarHeight + MediaQuery.of(context).padding.top + 16;

                  return FlexibleSpaceBar(
                    centerTitle: true,
                    titlePadding: const EdgeInsets.only(bottom: 12),
                    title: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: isCollapsed ? 1.0 : 0.0,
                      child: Text(
                        _resolvedProjectName,
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    background: Container(
                      color: c.surface,
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Large WhatsApp-style circular group avatar
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  projectColor,
                                  projectColor.withValues(alpha: 0.85),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: projectColor.withValues(alpha: 0.24),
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
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Project Name
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              _resolvedProjectName,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: c.textPrimary,
                                letterSpacing: -0.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 2),

                          // Subtitle: "Group · X members"
                          Text(
                            'Group · ${members.length} member${members.length == 1 ? '' : 's'}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: c.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // 2. WhatsApp-style Quick Action Buttons Bar
            SliverToBoxAdapter(
              child: Container(
                color: c.surface,
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Chat Button
                    Expanded(
                      child: _buildQuickActionBtn(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'Chat',
                        color: c.accentStrong,
                        onTap: _openChat,
                      ),
                    ),

                    // Progress Button
                    Expanded(
                      child: _buildQuickActionBtn(
                        icon: Icons.tune_rounded,
                        label: 'Progress',
                        color: const Color(0xFFE08A2E),
                        onTap: _openProgressUpdateDialog,
                      ),
                    ),

                    // Add Member Button
                    Expanded(
                      child: _buildQuickActionBtn(
                        icon: Icons.person_add_outlined,
                        label: 'Add',
                        color: c.info,
                        onTap: _openAddMemberSheet,
                      ),
                    ),

                    // Wiki / Docs Button
                    Expanded(
                      child: _buildQuickActionBtn(
                        icon: Icons.auto_stories_outlined,
                        label: 'Wiki',
                        color: c.accent,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProjectWikiScreen(
                                projectId: widget.projectId,
                                projectName: project.name,
                                projectColor: project.color,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Video Meetings Button
                    Expanded(
                      child: _buildQuickActionBtn(
                        icon: Icons.videocam_outlined,
                        label: 'Meet',
                        color: c.accentStrong,
                        onTap: () => setState(() => _selectedTab = 6),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Tab Bar (WhatsApp modern segmented tabs)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.only(top: 4),
                color: c.surface,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildTabChip('Overview', 0),
                      const SizedBox(width: 6),
                      _buildTabChip('Members (${members.length})', 1),
                      const SizedBox(width: 6),
                      _buildTabChip('Tasks (${project.tasks.length})', 2),
                      const SizedBox(width: 6),
                      _buildTabChip('Files (${project.files.length})', 3),
                      const SizedBox(width: 6),
                      _buildTabChip('Wiki', 5),
                      const SizedBox(width: 6),
                      _buildTabChip('Meetings', 6),
                      const SizedBox(width: 6),
                      _buildTabChip('Activity', 4),
                    ],
                  ),
                ),
              ),
            ),

            // 4. Tab View Content
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: _buildSelectedTabContent(c, project),
              ),
            ),

            // 5. WhatsApp-Style Danger Zone (At Bottom: Delete Group / Project)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
                child: _buildBottomDangerZone(c),
              ),
            ),
          ],
        ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB NAVIGATION CHIP
  // ---------------------------------------------------------------------------
  Widget _buildTabChip(String label, int index) {
    final c = context.colors;
    final isSelected = _selectedTab == index;

    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? c.accent : c.pageBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? c.accent : c.border.withValues(alpha: 0.8),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : c.textPrimary,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // QUICK ACTION BUTTON
  // ---------------------------------------------------------------------------
  Widget _buildQuickActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    final c = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB CONTENT BUILDER
  // ---------------------------------------------------------------------------
  Widget _buildSelectedTabContent(AppColors c, ProjectDetailModel project) {
    switch (_selectedTab) {
      case 0:
        return _buildOverviewTabContent(c, project);
      case 1:
        return _buildMembersTabContent(c, project);
      case 2:
        return _buildTasksTabContent(c, project);
      case 3:
        return _buildFilesTabContent(c, project);
      case 4:
        return _buildActivityTabContent(c, project);
      case 5:
        return ProjectWikiTab(
          projectId: widget.projectId,
          projectName: project.name,
          projectColor: project.color,
        );
      case 6:
        return ProjectMeetingsTab(
          projectId: _resolvedProjectId,
          projectName: project.name,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  // ---------------------------------------------------------------------------
  // TAB 1: MEMBERS (WHATSAPP & SAAS PROFESSIONAL STYLE)
  // ---------------------------------------------------------------------------
  Widget _buildMembersTabContent(AppColors c, ProjectDetailModel project) {
    final allMembers = _controller.members;

    // Sort so logged-in user ("You") is the first member name
    final currentUserId = SessionManager.instance.userId;
    final sortedMembers = List<ProjectMemberModel>.from(allMembers);
    sortedMembers.sort((a, b) {
      if (a.id == currentUserId) return -1;
      if (b.id == currentUserId) return 1;
      return 0;
    });

    final visibleMembers = sortedMembers.where((m) {
      if (_memberSearchQuery.trim().isEmpty) return true;
      final q = _memberSearchQuery.toLowerCase().trim();
      return m.name.toLowerCase().contains(q) ||
          m.email.toLowerCase().contains(q) ||
          m.title.toLowerCase().contains(q) ||
          m.role.toLowerCase().contains(q);
    }).toList();

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header: Section title with count pill
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Members',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: c.accentSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${allMembers.length}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: c.accentStrong,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_memberSearchQuery.trim().isNotEmpty)
                  Text(
                    '${visibleMembers.length} found',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.accentStrong,
                    ),
                  ),
              ],
            ),
          ),

          // 2. Clean, Modern Search Bar (No green border, seamless background)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: c.pageBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search_rounded, size: 19, color: c.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _memberSearchController,
                      style: TextStyle(fontSize: 13.5, color: c.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Search members by name or role...',
                        hintStyle:
                            TextStyle(fontSize: 12.5, color: c.textMuted),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        filled: false,
                        fillColor: Colors.transparent,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (val) {
                        setState(() {
                          _memberSearchQuery = val;
                        });
                      },
                    ),
                  ),
                  if (_memberSearchQuery.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _memberSearchController.clear();
                        setState(() => _memberSearchQuery = '');
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Icon(Icons.cancel_rounded,
                            size: 16, color: c.textMuted),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: c.border.withValues(alpha: 0.35)),

          // 3. "Add members" Action Tile (Directly above first member)
          if (_memberSearchQuery.trim().isEmpty) ...[
            InkWell(
              onTap: _openAddMemberSheet,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: c.accentSoft,
                      child: Icon(
                        Icons.person_add_alt_1_rounded,
                        color: c.accentStrong,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Add members',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: c.accentStrong,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Invite team members to this project',
                            style: TextStyle(
                              fontSize: 11,
                              color: c.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: c.accentStrong.withValues(alpha: 0.5),
                    ),
                  ],
                ),
              ),
            ),
            Divider(
                height: 1, indent: 56, color: c.border.withValues(alpha: 0.3)),
          ],

          // 4. Members List
          if (visibleMembers.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 32,
                      color: c.textMuted.withValues(alpha: 0.4),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _memberSearchQuery.isNotEmpty
                          ? 'No members found for "$_memberSearchQuery"'
                          : 'No members in this project',
                      style: TextStyle(fontSize: 13, color: c.textMuted),
                      textAlign: TextAlign.center,
                    ),
                    if (_memberSearchQuery.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          _memberSearchController.clear();
                          setState(() => _memberSearchQuery = '');
                        },
                        child: const Text('Clear search',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleMembers.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 56,
                color: c.border.withValues(alpha: 0.35),
              ),
              itemBuilder: (context, index) {
                final member = visibleMembers[index];
                final isCurrent = member.id == SessionManager.instance.userId;

                return ListTile(
                  onTap: () => _showMemberProfileSheet(member),
                  dense: true,
                  visualDensity:
                      const VisualDensity(horizontal: 0, vertical: -1),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  leading: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: member.color,
                        child: Text(
                          member.initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Positioned(
                        right: -1,
                        bottom: -1,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: member.isOnline
                                ? const Color(0xFF10B981)
                                : Colors.grey.shade400,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.surface, width: 1.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(
                          member.name,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: c.accentSoft,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'You',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: c.accentStrong,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle: Text(
                    member.title.isNotEmpty
                        ? member.title
                        : (member.email.isNotEmpty
                            ? member.email
                            : 'Team Member'),
                    style: TextStyle(fontSize: 11.5, color: c.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: member.isAdmin || member.isManager || member.isOwner
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: member.isAdmin
                                ? const Color(0xFFFEF3C7)
                                : (member.isOwner
                                    ? const Color(0xFFEDE9FE)
                                    : c.accentSoft),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: member.isAdmin
                                  ? const Color(0xFFD97706)
                                      .withValues(alpha: 0.3)
                                  : (member.isOwner
                                      ? const Color(0xFF7C3AED)
                                          .withValues(alpha: 0.3)
                                      : c.accent.withValues(alpha: 0.3)),
                            ),
                          ),
                          child: Text(
                            member.isAdmin
                                ? 'Admin'
                                : (member.isOwner
                                    ? 'Owner'
                                    : member.displayRole),
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: member.isAdmin
                                  ? const Color(0xFFD97706)
                                  : (member.isOwner
                                      ? const Color(0xFF7C3AED)
                                      : c.accentStrong),
                            ),
                          ),
                        )
                      : null,
                );
              },
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 1: OVERVIEW (DESCRIPTION, PROGRESS, METRICS)
  // ---------------------------------------------------------------------------
  Widget _buildOverviewTabContent(AppColors c, ProjectDetailModel project) {
    final metrics = _controller.metrics;
    final totalTasks =
        metrics.totalTasks > 0 ? metrics.totalTasks : project.tasks.length;
    final completedTasks = metrics.completedTasks > 0
        ? metrics.completedTasks
        : project.tasks.where((t) => t.isCompleted).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Description Card (WhatsApp Style)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.border.withValues(alpha: 0.8)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Group Description',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: c.accentStrong,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                project.description.isNotEmpty
                    ? project.description
                    : 'No description provided for this project group.',
                style: TextStyle(
                  fontSize: 14,
                  color: c.textPrimary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: c.border.withValues(alpha: 0.5)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 14, color: c.textMuted),
                  const SizedBox(width: 6),
                  Text(
                    'Created on ${project.formattedCreatedAt}',
                    style: TextStyle(fontSize: 12, color: c.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Progress Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.border.withValues(alpha: 0.8)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Project Progress',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  Text(
                    '${project.progress}%',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: c.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: project.progress / 100.0,
                  minHeight: 8,
                  backgroundColor: c.pageBg,
                  valueColor: AlwaysStoppedAnimation(c.accent),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Deadline: ${project.formattedDeadline}',
                    style: TextStyle(fontSize: 12, color: c.textMuted),
                  ),
                  InkWell(
                    onTap: _openProgressUpdateDialog,
                    child: Text(
                      'Update Progress',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: c.accentStrong,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3-Metric Row
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                context,
                title: 'Tasks',
                value: '$completedTasks/$totalTasks',
                icon: Icons.check_circle_outline_rounded,
                color: c.accent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                context,
                title: 'Issues',
                value: '${project.issues.length}',
                icon: Icons.bug_report_outlined,
                color: const Color(0xFFE08A2E),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                context,
                title: 'Files',
                value: '${project.files.length}',
                icon: Icons.folder_open_rounded,
                color: const Color(0xFF8B5CF6),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricTile(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withValues(alpha: 0.8)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(fontSize: 11, color: c.textMuted),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 2: TASKS
  // ---------------------------------------------------------------------------
  Widget _buildTasksTabContent(AppColors c, ProjectDetailModel project) {
    final allTasks = project.tasks;
    final filtered = allTasks.where((t) {
      if (_taskFilter == 'completed') return t.isCompleted;
      if (_taskFilter == 'active') return !t.isCompleted;
      return true;
    }).toList();

    return Column(
      children: [
        // Filter pills
        Row(
          children: [
            _buildTaskFilterPill('All (${allTasks.length})', 'all'),
            const SizedBox(width: 8),
            _buildTaskFilterPill(
              'Active (${allTasks.where((t) => !t.isCompleted).length})',
              'active',
            ),
            const SizedBox(width: 8),
            _buildTaskFilterPill(
              'Done (${allTasks.where((t) => t.isCompleted).length})',
              'completed',
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                'No tasks matching this filter',
                style: TextStyle(color: c.textMuted),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final task = filtered[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border.withValues(alpha: 0.7)),
                ),
                child: Row(
                  children: [
                    Icon(
                      task.isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: task.isCompleted ? c.accent : c.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: task.isCompleted
                                  ? c.textMuted
                                  : c.textPrimary,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Due: ${task.dueDateFormatted}',
                            style:
                                TextStyle(fontSize: 11.5, color: c.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildTaskFilterPill(String label, String key) {
    final c = context.colors;
    final isSel = _taskFilter == key;

    return InkWell(
      onTap: () => setState(() => _taskFilter = key),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSel ? c.accent : c.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSel ? c.accent : c.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: isSel ? Colors.white : c.textMuted,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 3: FILES (WHATSAPP-STYLE MEDIA & DOCUMENT GALLERY)
  // ---------------------------------------------------------------------------
  Widget _buildFilesTabContent(AppColors c, ProjectDetailModel project) {
    return ProjectFilesTab(
      project: project,
      onRefresh: () => _controller.fetchProjectDetails(isRefresh: true),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 4: ACTIVITY
  // ---------------------------------------------------------------------------
  Widget _buildActivityTabContent(AppColors c, ProjectDetailModel project) {
    if (project.activityLogs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          child: Text(
            'No recent activity logs',
            style: TextStyle(color: c.textMuted),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: project.activityLogs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final log = project.activityLogs[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border.withValues(alpha: 0.7)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.history_rounded, size: 18, color: c.accentStrong),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      log.description,
                      style: TextStyle(fontSize: 13, color: c.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      log.timeAgo,
                      style: TextStyle(fontSize: 11, color: c.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // BOTTOM DANGER ZONE (WHATSAPP GROUP INFO STYLE: DELETE GROUP AT BOTTOM)
  // ---------------------------------------------------------------------------
  Widget _buildBottomDangerZone(AppColors c) {
    final isAdmin = _isAdminUser();
    if (!isAdmin) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        onTap: _confirmAndDeleteProject,
        leading: const Icon(
          Icons.delete_forever_rounded,
          color: Colors.red,
          size: 22,
        ),
        title: const Text(
          'Delete Project',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: Colors.red,
          ),
        ),
        subtitle: Text(
          'Permanently delete this project and all data',
          style:
              TextStyle(fontSize: 12, color: Colors.red.withValues(alpha: 0.7)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ERROR STATE
  // ---------------------------------------------------------------------------
  Widget _buildErrorState(AppColors c) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: Colors.red,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to Load Project',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _controller.errorMessage ??
                  'An error occurred while fetching details.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: c.textMuted),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _controller.fetchProjectDetails(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
