import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/data/models/mention_user.dart';
import 'package:projectchat/data/services/mention_service.dart';
import 'package:projectchat/data/widgets/avatar.dart';
import 'package:projectchat/data/widgets/mention_suggestion_overlay.dart';
import 'package:projectchat/data/widgets/mention_text.dart';
import 'package:projectchat/data/widgets/shimmer_loading.dart';
import 'package:projectchat/features/task/controllers/task_details_controller.dart';
import 'package:projectchat/features/task/models/task_details_model.dart';

/// Reusable Card displaying a single task comment with avatar, user info, body, and timestamp
class TaskCommentCard extends StatelessWidget {
  final TaskCommentItem comment;

  const TaskCommentCard({
    super.key,
    required this.comment,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final user = comment.user;
    final displayName = user?.name.isNotEmpty == true ? user!.name : 'User';
    final username = user?.username.isNotEmpty == true ? user!.username : null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Avatar, Name, Username, Role, and Formatted Timestamp
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UserAvatar(
                name: displayName,
                initials: user?.initials,
                avatarUrl: user?.avatarUrl,
                avatarColor: user?.avatarColor,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        Text(
                          displayName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        if (username != null)
                          Text(
                            '@$username',
                            style: TextStyle(
                              fontSize: 12,
                              color: c.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        if (user != null &&
                            user.role.isNotEmpty &&
                            user.role.toLowerCase() != 'member')
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: c.accent.withAlpha(20),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              user.role.toUpperCase(),
                              style: TextStyle(
                                fontSize: 9.5,
                                color: c.accent,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      comment.formattedDateTime.isNotEmpty
                          ? comment.formattedDateTime
                          : comment.formattedTime,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: c.textMuted,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Comment Body
          Padding(
            padding: const EdgeInsets.only(left: 46),
            child: MentionText(
              comment.body,
              style: TextStyle(
                fontSize: 14,
                color: c.textPrimary,
                height: 1.45,
              ),
              mentionStyle: TextStyle(
                fontSize: 14,
                color: c.accent,
                fontWeight: FontWeight.w700,
              ),
              selectable: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable Comment Input Bar with multiline support, avatar, and send button
class TaskCommentInput extends StatefulWidget {
  final TaskDetailsController controller;
  final VoidCallback? onCommentSubmitted;

  const TaskCommentInput({
    super.key,
    required this.controller,
    this.onCommentSubmitted,
  });

  @override
  State<TaskCommentInput> createState() => _TaskCommentInputState();
}

class _TaskCommentInputState extends State<TaskCommentInput> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;
  List<MentionUser> _mentionMembers = [];
  bool _isLoadingMentionMembers = false;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);
    _loadMentionMembers();
  }

  Future<void> _loadMentionMembers() async {
    final projectMembers =
        widget.controller.task?.project?.members ?? const [];
    if (projectMembers.isNotEmpty) {
      if (mounted) {
        setState(() {
          _mentionMembers = projectMembers
              .map((m) => MentionUser.fromTaskProjectMember(m))
              .toList();
        });
      }
      return;
    }

    setState(() => _isLoadingMentionMembers = true);
    try {
      final projectId = widget.controller.task?.projectId ??
          widget.controller.task?.project?.id;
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

  void _onTextChanged() {
    final hasContent = _textController.text.trim().isNotEmpty;
    if (hasContent != _hasText) {
      setState(() {
        _hasText = hasContent;
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _textController.text.trim();
    if (text.isEmpty || widget.controller.isSubmittingComment) return;

    _focusNode.unfocus();
    final res = await widget.controller.addComment(text);

    if (!mounted) return;

    if (res['success'] == true) {
      _textController.clear();
      final msg = res['message']?.toString() ?? 'Comment posted successfully';
      AppToast.success(msg);
      widget.onCommentSubmitted?.call();
    } else {
      final msg = res['message']?.toString() ?? 'Failed to post comment';
      AppToast.error(msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final currentUser = SessionManager.instance.currentUser;
    final isSubmitting = widget.controller.isSubmittingComment;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // WhatsApp / Slack style Mention Overlay
        MentionSuggestionOverlay(
          controller: _textController,
          focusNode: _focusNode,
          members: _mentionMembers,
          isLoading: _isLoadingMentionMembers,
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(5),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UserAvatar(
                name: currentUser?.name ?? 'You',
                initials: currentUser?.initials,
                avatarUrl: currentUser?.avatarUrl,
                avatarColor: currentUser?.avatarColor,
                size: 32,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  minLines: 1,
                  maxLines: 5,
                  enabled: !isSubmitting,
                  style: TextStyle(color: c.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Write a comment or mention @team...',
                    hintStyle: TextStyle(color: c.textMuted, fontSize: 13.5),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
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
              ),
              const SizedBox(width: 4),
              IconButton.filled(
                onPressed: (_hasText && !isSubmitting) ? _submit : null,
                icon: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 18),
                style: IconButton.styleFrom(
                  backgroundColor: _hasText ? c.accent : c.border,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: c.border.withAlpha(120),
                  disabledForegroundColor: c.textMuted,
                  padding: const EdgeInsets.all(10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  ],
);
  }
}

/// Shimmer placeholder loader for comments list
class CommentListShimmer extends StatelessWidget {
  final int count;
  const CommentListShimmer({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      children: List.generate(
        count,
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
                      width: 36,
                      height: 36,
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
                            width: 70,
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
                padding: const EdgeInsets.only(left: 46),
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
                        width: index.isEven ? 220 : 160,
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
}

/// Modular Comments Section Widget that handles loading, error, empty, and populated states
class TaskCommentsSection extends StatelessWidget {
  final TaskDetailsController controller;

  const TaskCommentsSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final comments = controller.comments;
    final isLoading = controller.isLoadingComments ||
        (controller.isLoading && comments.isEmpty);
    final error = controller.commentsError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Inline Comment Input Field
        TaskCommentInput(controller: controller),

        const SizedBox(height: 14),

        // Comments List Content
        if (isLoading && comments.isEmpty)
          const CommentListShimmer()
        else if (error != null && comments.isEmpty)
          _buildErrorCard(c, error)
        else if (comments.isEmpty)
          _buildEmptyCard(c)
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: comments.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              return TaskCommentCard(comment: comments[index]);
            },
          ),
      ],
    );
  }

  Widget _buildEmptyCard(AppColors c) {
    return Container(
      width: double.infinity,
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
              color: c.accent.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.chat_bubble_outline_rounded,
                size: 28, color: c.accent),
          ),
          const SizedBox(height: 12),
          Text(
            'No comments yet',
            style: TextStyle(
              color: c.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Be the first to share your thoughts, updates, or questions above.',
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textMuted, fontSize: 12.5),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(AppColors c, String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444).withAlpha(15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEF4444).withAlpha(60)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: Color(0xFFEF4444), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(color: Color(0xFFEF4444), fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: () => controller.fetchComments(isRefresh: true),
            child: const Text('Retry',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
