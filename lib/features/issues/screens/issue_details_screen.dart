import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/shared/widgets/avatar.dart';
import 'package:sarachat/shared/widgets/shimmer_loading.dart';
import '../models/issue_model.dart';
import '../controllers/issue_details_controller.dart';
import '../../../shared/models/mention_user.dart';
import '../../../shared/services/mention_service.dart';
import '../../../shared/widgets/mention_suggestion_overlay.dart';
import '../../../shared/widgets/mention_text.dart';

/// Professional, comprehensive Issue Details Screen matching the Task Details UI/UX standard
class IssueDetailsScreen extends StatefulWidget {
  final dynamic issueId;
  final IssueModel? initialIssue;

  const IssueDetailsScreen({
    super.key,
    required this.issueId,
    this.initialIssue,
  });

  @override
  State<IssueDetailsScreen> createState() => _IssueDetailsScreenState();
}

class _IssueDetailsScreenState extends State<IssueDetailsScreen> {
  late final IssueDetailsController _controller;
  int _selectedTab = 0; // 0 = Comments, 1 = Activity History
  final TextEditingController _commentInputController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();
  bool _hasCommentText = false;
  List<MentionUser> _mentionMembers = [];
  bool _isLoadingMentionMembers = false;

  static const List<Map<String, dynamic>> _statusOptions = [
    {'key': 'open', 'label': 'Open', 'color': Color(0xFF3B82F6)},
    {'key': 'triaging', 'label': 'Triaging', 'color': Color(0xFF8B5CF6)},
    {'key': 'in_progress', 'label': 'In Progress', 'color': Color(0xFFF59E0B)},
    {'key': 'resolved', 'label': 'Resolved', 'color': Color(0xFF10B981)},
    {'key': 'closed', 'label': 'Closed', 'color': Color(0xFF6B7280)},
  ];

  static const List<Map<String, dynamic>> _priorityOptions = [
    {'key': 'low', 'label': 'Low', 'color': Color(0xFF3A7BD5)},
    {'key': 'medium', 'label': 'Medium', 'color': Color(0xFFE08A2E)},
    {'key': 'high', 'label': 'High', 'color': Color(0xFFEA580C)},
    {'key': 'critical', 'label': 'Critical', 'color': Color(0xFFEF4444)},
  ];

  @override
  void initState() {
    super.initState();
    _controller = IssueDetailsController(
      issueId: widget.issueId,
      initialIssue: widget.initialIssue,
    );
    _controller.addListener(_onControllerChanged);

    _commentInputController.addListener(() {
      final hasText = _commentInputController.text.trim().isNotEmpty;
      if (hasText != _hasCommentText) {
        setState(() => _hasCommentText = hasText);
      }
    });

    _controller.fetchIssueDetails().then((_) {
      if (mounted) _loadMentionMembers();
    });
    _loadMentionMembers();
  }

  Future<void> _loadMentionMembers() async {
    setState(() => _isLoadingMentionMembers = true);
    try {
      final projectId = widget.initialIssue?.projectId ??
          _controller.issue?.projectId;
      final members =
          await MentionService().getProjectMentionableUsers(projectId);
      if (mounted) {
        setState(() {
          _mentionMembers = members;
          _isLoadingMentionMembers = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingMentionMembers = false);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _commentInputController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  // ==========================================
  // Action Dialogs & Bottom Sheets
  // ==========================================

  void _showStatusBottomSheet(IssueModel issue) {
    final c = context.colors;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final isUpdating = _controller.isUpdatingStatus;

          return Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    width: 42,
                    height: 4,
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
                        Icon(Icons.flag_outlined, color: c.accent, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Update Issue Status',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 18),
                  ..._statusOptions.map((opt) {
                    final key = opt['key'] as String;
                    final label = opt['label'] as String;
                    final color = opt['color'] as Color;
                    final isSelected = issue.status.toLowerCase() == key;

                    return ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 2),
                      leading: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      title: Text(
                        label,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? c.textPrimary : c.textMuted,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(Icons.check_circle_rounded,
                              color: color, size: 20)
                          : null,
                      onTap: isUpdating
                          ? null
                          : () async {
                              setSheetState(() {});
                              final success =
                                  await _controller.updateStatus(key);
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (success) {
                                AppToast.success(
                                    'Issue status updated to $label');
                              } else {
                                AppToast.error('Failed to update issue status');
                              }
                            },
                    );
                  }),
                  if (isUpdating)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    const SizedBox(height: 8),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showPriorityBottomSheet(IssueModel issue) {
    final c = context.colors;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final isUpdating = _controller.isUpdatingPriority;

          return Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    width: 42,
                    height: 4,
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
                        Icon(Icons.priority_high_rounded,
                            color: c.accent, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Update Issue Priority',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 18),
                  ..._priorityOptions.map((opt) {
                    final key = opt['key'] as String;
                    final label = opt['label'] as String;
                    final color = opt['color'] as Color;
                    final isSelected = issue.priority.toLowerCase() == key;

                    return ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 2),
                      leading: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      title: Text(
                        label,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? c.textPrimary : c.textMuted,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(Icons.check_circle_rounded,
                              color: color, size: 20)
                          : null,
                      onTap: isUpdating
                          ? null
                          : () async {
                              setSheetState(() {});
                              final success =
                                  await _controller.updatePriority(key);
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (success) {
                                AppToast.success(
                                    'Issue priority updated to $label');
                              } else {
                                AppToast.error(
                                    'Failed to update issue priority');
                              }
                            },
                    );
                  }),
                  if (isUpdating)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    const SizedBox(height: 8),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showDeleteIssueDialog() {
    final c = context.colors;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isDeleting = _controller.isDeleting;

            return AlertDialog(
              backgroundColor: c.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFEF4444),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Delete Issue?',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              content: Text(
                'Are you sure you want to delete this issue? This action cannot be undone.',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isDeleting ? null : () => Navigator.pop(ctx),
                  child: Text('Cancel', style: TextStyle(color: c.textMuted)),
                ),
                ElevatedButton(
                  onPressed: isDeleting
                      ? null
                      : () async {
                          final parentNavigator = Navigator.of(context);
                          setDialogState(() {});
                          final success = await _controller.deleteIssue();
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (success) {
                            AppToast.success('Issue deleted successfully');
                            if (mounted) {
                              parentNavigator.pop(true);
                            }
                          } else {
                            AppToast.error('Failed to delete issue');
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                  ),
                  child: isDeleting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Delete',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _handlePostComment() async {
    final body = _commentInputController.text.trim();
    if (body.isEmpty || _controller.isSubmittingComment) return;

    _commentFocusNode.unfocus();
    final newComment = await _controller.postComment(body);

    if (newComment != null) {
      _commentInputController.clear();
      AppToast.success('Comment posted successfully');
    } else {
      AppToast.error('Failed to post comment. Please try again.');
    }
  }

  // ==========================================
  // Build Methods
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final issue = _controller.issue ?? widget.initialIssue;

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          issue != null ? 'Issue #${issue.id}' : 'Issue #${widget.issueId}',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          if (issue != null) ...[
            // Status Quick Selector
            Center(
              child: InkWell(
                onTap: () => _showStatusBottomSheet(issue),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: issue.statusColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: issue.statusColor.withAlpha(70)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                            color: issue.statusColor, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        issue.statusLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: issue.statusColor,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.arrow_drop_down_rounded,
                          size: 16, color: issue.statusColor),
                    ],
                  ),
                ),
              ),
            ),

            // More Actions Menu
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onSelected: (value) {
                if (value == 'status') {
                  _showStatusBottomSheet(issue);
                } else if (value == 'priority') {
                  _showPriorityBottomSheet(issue);
                } else if (value == 'delete') {
                  _showDeleteIssueDialog();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'status',
                  child: Row(
                    children: [
                      Icon(Icons.flag_outlined, size: 18),
                      SizedBox(width: 10),
                      Text('Change Status'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'priority',
                  child: Row(
                    children: [
                      Icon(Icons.priority_high_rounded, size: 18),
                      SizedBox(width: 10),
                      Text('Change Priority'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 18, color: Color(0xFFEF4444)),
                      SizedBox(width: 10),
                      Text('Delete Issue',
                          style: TextStyle(color: Color(0xFFEF4444))),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: _buildBody(c),
      ),
    );
  }

  Widget _buildBody(AppColors c) {
    if (_controller.isLoading && _controller.issue == null) {
      return _buildSkeletonLoading(c);
    }

    if (_controller.isNotFound) {
      return _buildNotFoundState(c);
    }

    if (_controller.errorMessage != null && _controller.issue == null) {
      return _buildErrorState(c, _controller.errorMessage!);
    }

    final issue = _controller.issue!;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return RefreshIndicator(
      onRefresh: () => _controller.fetchIssueDetails(isRefresh: true),
      color: c.accent,
      backgroundColor: c.surface,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        padding: EdgeInsets.fromLTRB(
            16, 12, 16, 32 + (bottomInset > 0 ? bottomInset : 16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header Card (ID, Project, Status, Priority, Title, Time)
            _buildHeaderCard(c, issue),
            const SizedBox(height: 12),

            // 2. Overview & Details Card (Status, Priority, Assignee, Reporter)
            _buildOverviewCard(c, issue),
            const SizedBox(height: 12),

            // 3. Linked Project Card
            if (issue.project != null) ...[
              _buildProjectCard(c, issue.project!),
              const SizedBox(height: 12),
            ],

            // 4. Description Card
            if (issue.description.isNotEmpty) ...[
              _buildDescriptionCard(c, issue),
              const SizedBox(height: 12),
            ],

            // 5. Steps to Reproduce Card
            if (issue.stepsToReproduce != null &&
                issue.stepsToReproduce!.isNotEmpty) ...[
              _buildStepsToReproduceCard(c, issue.stepsToReproduce!),
              const SizedBox(height: 12),
            ],

            // 6. Environment Card
            if (issue.environment != null && issue.environment!.isNotEmpty) ...[
              _buildEnvironmentCard(c, issue.environment!),
              const SizedBox(height: 12),
            ],

            // 7. Labels & Linked Task
            if (issue.labels.isNotEmpty || issue.linkedTask != null) ...[
              _buildLabelsAndTaskCard(c, issue),
              const SizedBox(height: 12),
            ],

            // 8. Section Tab Bar (Comments vs Activity History)
            _buildSectionTabBar(c),
            const SizedBox(height: 12),

            // 9. Tab Content
            if (_selectedTab == 0)
              _buildCommentsSection(c)
            else
              _buildActivityTimeline(c),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // Layout Component Cards
  // ==========================================

  Widget _buildHeaderCard(AppColors c, IssueModel issue) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: c.border.withAlpha(120),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '#${issue.id}',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: c.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (issue.project != null)
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                            color: issue.project!.color,
                            shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          issue.project!.name,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.textMuted,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              Icon(Icons.access_time_rounded, size: 12, color: c.textMuted),
              const SizedBox(width: 4),
              Text(
                issue.timeAgo,
                style: TextStyle(fontSize: 11.5, color: c.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            issue.title,
            style: TextStyle(
              fontFamily: 'Sora',
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: c.textPrimary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(AppColors c, IssueModel issue) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 17, color: c.accent),
              const SizedBox(width: 8),
              Text(
                'Overview & Details',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Status & Priority Quick Action Rows
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _showStatusBottomSheet(issue),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: c.pageBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Status',
                            style:
                                TextStyle(fontSize: 10.5, color: c.textMuted)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                  color: issue.statusColor,
                                  shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                issue.statusLabel,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: issue.statusColor,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Icon(Icons.arrow_drop_down_rounded,
                                size: 16, color: c.textMuted),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () => _showPriorityBottomSheet(issue),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: c.pageBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Priority',
                            style:
                                TextStyle(fontSize: 10.5, color: c.textMuted)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                  color: issue.priorityColor,
                                  shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                issue.priorityLabel,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: issue.priorityColor,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Icon(Icons.arrow_drop_down_rounded,
                                size: 16, color: c.textMuted),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: c.border),
          const SizedBox(height: 14),

          // People (Assignee & Reporter)
          _buildPersonRow(
            c: c,
            roleLabel: 'Assignee',
            user: issue.assignee,
            roleColor: const Color(0xFF10B981),
          ),
          const SizedBox(height: 12),
          _buildPersonRow(
            c: c,
            roleLabel: 'Reported By',
            user: issue.reporter,
            roleColor: const Color(0xFF6D5BD0),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonRow({
    required AppColors c,
    required String roleLabel,
    required IssueUser? user,
    required Color roleColor,
  }) {
    if (user == null || user.id == 0) {
      return Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: c.border.withAlpha(120), shape: BoxShape.circle),
            child:
                Icon(Icons.person_off_outlined, color: c.textMuted, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(roleLabel,
                  style: TextStyle(fontSize: 11, color: c.textMuted)),
              Text('Unassigned',
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary)),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        UserAvatar(
          name: user.name,
          initials: user.initials,
          avatarUrl: user.avatarUrl,
          avatarColor: user.avatarColor,
          size: 36,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(roleLabel,
                      style: TextStyle(fontSize: 11, color: c.textMuted)),
                  if (user.role != null && user.role!.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: roleColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        user.role!.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: roleColor,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 1),
              Text(
                user.name,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (user.email.isNotEmpty)
          Tooltip(
            message: user.email,
            child: Icon(Icons.email_outlined, size: 16, color: c.textMuted),
          ),
      ],
    );
  }

  Widget _buildProjectCard(AppColors c, IssueProject project) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.folder_special_outlined,
                  size: 18, color: project.color),
              const SizedBox(width: 8),
              Text(
                'Linked Project',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (project.status != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: project.color.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    project.status!.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: project.color,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            project.name,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          if (project.description != null &&
              project.description!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              project.description!,
              style: TextStyle(fontSize: 13, color: c.textMuted, height: 1.3),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (project.progress > 0) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Project Progress',
                    style: TextStyle(fontSize: 11.5, color: c.textMuted)),
                Text('${project.progress}%',
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: project.color)),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: project.progress / 100,
                minHeight: 5,
                backgroundColor: c.pageBg,
                valueColor: AlwaysStoppedAnimation<Color>(project.color),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(AppColors c, IssueModel issue) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notes_rounded, size: 17, color: c.accent),
              const SizedBox(width: 8),
              Text(
                'Description',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            issue.description,
            style: TextStyle(
              fontSize: 14,
              color: c.textPrimary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsToReproduceCard(AppColors c, String steps) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bug_report_outlined,
                  size: 17, color: Color(0xFFEA580C)),
              const SizedBox(width: 8),
              Text(
                'Steps to Reproduce',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.pageBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.border),
            ),
            child: Text(
              steps,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12.5,
                color: c.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnvironmentCard(AppColors c, String env) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: c.accent.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.devices_rounded, size: 18, color: c.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Environment',
                  style: TextStyle(
                      fontSize: 11.5,
                      color: c.textMuted,
                      fontWeight: FontWeight.w600),
                ),
                Text(
                  env,
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabelsAndTaskCard(AppColors c, IssueModel issue) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (issue.labels.isNotEmpty) ...[
            Text('Labels',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.textMuted)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: issue.labels.map((l) {
                final labelName =
                    (l is Map) ? (l['name']?.toString() ?? '') : l.toString();
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: c.accent.withAlpha(20),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: c.accent.withAlpha(60)),
                  ),
                  child: Text(
                    labelName,
                    style: TextStyle(
                        fontSize: 11.5,
                        color: c.accent,
                        fontWeight: FontWeight.w600),
                  ),
                );
              }).toList(),
            ),
          ],
          if (issue.linkedTask != null) ...[
            if (issue.labels.isNotEmpty) const SizedBox(height: 12),
            Text('Linked Task',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.textMuted)),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.check_circle_outline_rounded,
                    size: 16, color: c.accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    issue.linkedTask is Map
                        ? (issue.linkedTask['title']?.toString() ?? 'Task')
                        : issue.linkedTask.toString(),
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // Section Tab Bar
  // ==========================================

  Widget _buildSectionTabBar(AppColors c) {
    final commentCount = _controller.comments.length;
    final historyCount = _controller.activityLogs.length;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              c: c,
              label: 'Comments ($commentCount)',
              icon: Icons.chat_bubble_outline_rounded,
              isSelected: _selectedTab == 0,
              onTap: () => setState(() => _selectedTab = 0),
            ),
          ),
          Expanded(
            child: _buildTabButton(
              c: c,
              label: 'Activity History ($historyCount)',
              icon: Icons.history_rounded,
              isSelected: _selectedTab == 1,
              onTap: () => setState(() => _selectedTab = 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required AppColors c,
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? c.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 15, color: isSelected ? c.accentStrong : c.textMuted),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? c.accentStrong : c.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // Comments Tab
  // ==========================================

  Widget _buildCommentsSection(AppColors c) {
    final comments = _controller.comments;
    final isSubmitting = _controller.isSubmittingComment;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // WhatsApp / Slack style Mention Overlay
        MentionSuggestionOverlay(
          controller: _commentInputController,
          focusNode: _commentFocusNode,
          members: _mentionMembers,
          isLoading: _isLoadingMentionMembers,
        ),

        // Inline Comment Input Box
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _commentInputController,
                focusNode: _commentFocusNode,
                minLines: 1,
                maxLines: 4,
                enabled: !isSubmitting,
                style: TextStyle(color: c.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Write a comment or issue update...',
                  hintStyle: TextStyle(color: c.textMuted, fontSize: 13.5),
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  filled: true,
                  fillColor: c.pageBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: c.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: c.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: c.accent, width: 1.4),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _hasCommentText ? c.accent : c.border,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: c.border.withAlpha(120),
                      disabledForegroundColor: c.textMuted,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      elevation: 0,
                    ),
                    onPressed: (_hasCommentText && !isSubmitting)
                        ? _handlePostComment
                        : null,
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.send_rounded, size: 14),
                    label: Text(
                      isSubmitting ? 'Posting...' : 'Post Comment',
                      style: const TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Comments List
        if ((_controller.isLoadingComments || _controller.isLoading) &&
            comments.isEmpty)
          _buildCommentsShimmer(c)
        else if (comments.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: c.accent.withAlpha(20), shape: BoxShape.circle),
                  child: Icon(Icons.chat_bubble_outline_rounded,
                      size: 26, color: c.accent),
                ),
                const SizedBox(height: 10),
                Text(
                  'No comments yet',
                  style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5),
                ),
                const SizedBox(height: 4),
                Text(
                  'Be the first to share your thoughts, updates, or fixes above.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textMuted, fontSize: 12.5),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: comments.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final comment = comments[i];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UserAvatar(
                          name: comment.user?.name ?? 'User',
                          initials: comment.user?.initials,
                          avatarUrl: comment.user?.avatarUrl,
                          avatarColor: comment.user?.avatarColor,
                          size: 34,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    comment.user?.name ?? 'User',
                                    style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: c.textPrimary),
                                  ),
                                  if (comment.user?.username.isNotEmpty ==
                                      true) ...[
                                    const SizedBox(width: 4),
                                    Text(
                                      '@${comment.user!.username}',
                                      style: TextStyle(
                                          fontSize: 11.5, color: c.textMuted),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                comment.timeAgo,
                                style:
                                    TextStyle(fontSize: 11, color: c.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    MentionText(
                      comment.body,
                      style: TextStyle(
                          fontSize: 13.5, color: c.textPrimary, height: 1.4),
                      mentionStyle: TextStyle(
                        fontSize: 13.5,
                        color: c.accent,
                        fontWeight: FontWeight.w700,
                      ),
                      selectable: true,
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildCommentsShimmer(AppColors c) {
    return Column(
      children: List.generate(
        3,
        (index) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppShimmer(
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: c.border,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AppShimmer(
                              child: Container(
                                width: 110,
                                height: 13,
                                decoration: BoxDecoration(
                                  color: c.border,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            AppShimmer(
                              child: Container(
                                width: 55,
                                height: 11,
                                decoration: BoxDecoration(
                                  color: c.border,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        AppShimmer(
                          child: Container(
                            width: 65,
                            height: 10,
                            decoration: BoxDecoration(
                              color: c.border,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 44),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppShimmer(
                      child: Container(
                        width: double.infinity,
                        height: 12,
                        decoration: BoxDecoration(
                          color: c.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    AppShimmer(
                      child: Container(
                        width: index.isEven ? 200 : 150,
                        height: 12,
                        decoration: BoxDecoration(
                          color: c.border,
                          borderRadius: BorderRadius.circular(4),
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
    );
  }

  // ==========================================
  // Activity History Timeline Tab
  // ==========================================

  Widget _buildActivityTimeline(AppColors c) {
    final logs = _controller.activityLogs;

    if (_controller.isLoadingHistory && logs.isEmpty) {
      return const Center(
          child: Padding(
              padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
    }

    if (logs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border),
        ),
        alignment: Alignment.center,
        child: Column(
          children: [
            Icon(Icons.history_toggle_off_rounded,
                size: 36, color: c.textMuted),
            const SizedBox(height: 8),
            Text(
              'No activity history logged yet',
              style: TextStyle(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: logs.length,
        separatorBuilder: (_, __) => Divider(height: 20, color: c.border),
        itemBuilder: (context, i) {
          final log = logs[i];

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: log.actionColor.withAlpha(25),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(log.actionIcon, color: log.actionColor, size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      log.description,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (log.user != null) ...[
                          Text(
                            log.user!.name,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: c.accentStrong,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(' • ',
                              style:
                                  TextStyle(fontSize: 11, color: c.textMuted)),
                        ],
                        Text(
                          log.formattedTime,
                          style: TextStyle(fontSize: 11, color: c.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ==========================================
  // Shimmer, Error & Empty States
  // ==========================================

  Widget _buildSkeletonLoading(AppColors c) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 32 + (bottomInset > 0 ? bottomInset : 16)),
      child: AppShimmer(
        child: Column(
          children: [
            Container(
              height: 120,
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(16)),
            ),
            const SizedBox(height: 12),
            Container(
              height: 160,
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(16)),
            ),
            const SizedBox(height: 12),
            Container(
              height: 100,
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(16)),
            ),
            const SizedBox(height: 12),
            Container(
              height: 200,
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotFoundState(AppColors c) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 54, color: c.textMuted),
            const SizedBox(height: 12),
            Text(
              'Issue Not Found',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              'Issue #${widget.issueId} could not be found. It may have been deleted or resolved.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: c.textMuted),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(AppColors c, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 50, color: c.danger),
            const SizedBox(height: 12),
            Text(
              'Unable to load issue details',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: c.textMuted),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => _controller.fetchIssueDetails(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
