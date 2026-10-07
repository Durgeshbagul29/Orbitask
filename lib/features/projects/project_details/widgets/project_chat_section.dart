import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/features/chat/models/message_model.dart';
import 'package:sarachat/features/chat/services/chat_service.dart';

/// Project Chat Section displaying recent conversation preview and direct navigation into ChatScreen.
class ProjectChatSection extends StatefulWidget {
  final dynamic projectId;
  final String projectName;
  final VoidCallback onOpenChat;

  const ProjectChatSection({
    super.key,
    required this.projectId,
    required this.projectName,
    required this.onOpenChat,
  });

  @override
  State<ProjectChatSection> createState() => _ProjectChatSectionState();
}

class _ProjectChatSectionState extends State<ProjectChatSection> {
  final ChatService _chatService = const ChatService();
  ProjectMessage? _latestMessage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadLatestMessage();
  }

  @override
  void didUpdateWidget(covariant ProjectChatSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.projectId != widget.projectId) {
      _loadLatestMessage();
    }
  }

  Future<void> _loadLatestMessage() async {
    if (widget.projectId == null || widget.projectId == 0) return;
    setState(() => _isLoading = true);

    try {
      final response = await _chatService.getProjectMessages(
        widget.projectId,
        perPage: 1,
        page: 1,
      );
      if (mounted && response.data.isNotEmpty) {
        setState(() {
          _latestMessage = response.data.first;
          _isLoading = false;
        });
      } else if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'Project Chat',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF10B981),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            InkWell(
              onTap: widget.onOpenChat,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.accent.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Open Chat',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.accentStrong,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded,
                        size: 14, color: c.accentStrong),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Chat Preview Card
        InkWell(
          onTap: widget.onOpenChat,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.border.withValues(alpha: 0.8)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: _isLoading
                ? Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: c.pageBg,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(width: 100, height: 14, color: c.pageBg),
                            const SizedBox(height: 6),
                            Container(width: 160, height: 12, color: c.pageBg),
                          ],
                        ),
                      ),
                    ],
                  )
                : _latestMessage != null
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: _latestMessage!.user.color,
                            child: Text(
                              _latestMessage!.user.initials,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _latestMessage!.user.name,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      _latestMessage!.formattedTime,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: c.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _latestMessage!.body.isNotEmpty
                                      ? _latestMessage!.body
                                      : 'Sent an attachment',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: c.textMuted,
                                    height: 1.35,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: c.textMuted.withValues(alpha: 0.7),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: c.accentSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.chat_outlined,
                              color: c.accentStrong,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Team Discussion',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Start a conversation with your project team',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: c.textMuted.withValues(alpha: 0.7),
                          ),
                        ],
                      ),
          ),
        ),
      ],
    );
  }
}
