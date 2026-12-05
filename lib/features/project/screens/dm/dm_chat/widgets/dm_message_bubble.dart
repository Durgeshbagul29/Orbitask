import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../../../../data/widgets/mention_text.dart';
import '../../../chat/widgets/video_message_widget.dart';
import '../../../../models/dm_message_model.dart';
import 'dm_file_message.dart';
import 'dm_image_message.dart';
import 'dm_message_context_menu.dart';
import 'dm_poll_message.dart';
import 'dm_voice_message.dart';

/// Message Bubble Widget for rendering direct messages
class DmMessageBubble extends StatelessWidget {
  final DmMessageModel message;
  final bool isMe;
  final VoidCallback? onEdit;
  final Function(String emoji)? onReact;
  final VoidCallback? onDelete;
  final void Function(int optionIndex)? onVotePoll;

  const DmMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onEdit,
    this.onReact,
    this.onDelete,
    this.onVotePoll,
  });

  void _showContextMenu(BuildContext context) {
    if (message.isDeleted) return;

    DmMessageContextMenu.show(
      context,
      message: message,
      isMe: isMe,
      onReact: (emoji) => onReact?.call(emoji),
      onEdit: onEdit,
      onDelete: onDelete,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDeleted = message.isDeleted;
    final bubbleColor = isMe ? c.chatBubbleSend : c.surface;
    final textColor = isMe ? c.chatBubbleSendText : c.textPrimary;
    final metaColor = isMe
        ? (c.isDark
            ? Colors.white70
            : c.chatBubbleSendText.withValues(alpha: 0.75))
        : c.textMuted;
    final checkmarkColor = message.isRead
        ? (c.isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7))
        : metaColor;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            child: GestureDetector(
              onLongPress: () => _showContextMenu(context),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isMe ? 16 : 4),
                    bottomRight: Radius.circular(isMe ? 4 : 16),
                  ),
                  border: isMe
                      ? null
                      : Border.all(color: c.border.withValues(alpha: 0.7)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(c.isDark ? 30 : 8),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                      isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    // Deleted message state
                    if (isDeleted)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.block_rounded,
                              size: 14,
                              color: metaColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'This message was deleted',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                fontSize: 12.5,
                                color: metaColor,
                              ),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      // Content by Type
                      if (message.isVideo)
                        VideoMessageWidget.fromDm(message: message, isMe: isMe)
                      else if (message.type == 'image')
                        DmImageMessage(message: message, isMe: isMe)
                      else if (message.type == 'file' ||
                          message.type == 'document')
                        DmFileMessage(message: message, isMe: isMe)
                      else if (message.type == 'voice')
                        DmVoiceMessage(message: message, isMe: isMe)
                      else if (message.type == 'poll' ||
                          message.pollData != null)
                        DmPollMessage(
                            message: message, isMe: isMe, onVote: onVotePoll)
                      else
                        MentionText(
                          message.body,
                          style: TextStyle(
                            fontSize: 14,
                            color: textColor,
                            height: 1.35,
                          ),
                          mentionStyle: TextStyle(
                            fontSize: 14,
                            color: isMe ? Colors.white : c.accent,
                            fontWeight: FontWeight.w700,
                          ),
                          selectable: true,
                        ),
                    ],

                    const SizedBox(height: 3),
                    // Message Timestamp & Status Indicators
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (message.isEdited && !isDeleted) ...[
                          Text(
                            'Edited ',
                            style: TextStyle(
                              fontSize: 10,
                              fontStyle: FontStyle.italic,
                              color: metaColor,
                            ),
                          ),
                        ],
                        Text(
                          message.timeFormatted,
                          style: TextStyle(
                            fontSize: 10,
                            color: metaColor,
                          ),
                        ),
                        if (isMe && !isDeleted) ...[
                          const SizedBox(width: 4),
                          Icon(
                            message.isRead
                                ? Icons.done_all_rounded
                                : Icons.done_rounded,
                            size: 13,
                            color: checkmarkColor,
                          ),
                        ],
                      ],
                    ),

                    // Emoji Reactions Badges
                    if (message.reactions.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: message.reactions.map((r) {
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: onReact != null
                                  ? () => onReact!(r.emoji)
                                  : null,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: r.reactedByMe
                                      ? c.accent.withValues(alpha: 0.15)
                                      : (c.isDark
                                          ? const Color(0xFF334155)
                                          : const Color(0xFFE2E8F0)),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: r.reactedByMe
                                        ? c.accent
                                        : Colors.transparent,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(r.emoji,
                                        style: const TextStyle(fontSize: 12)),
                                    const SizedBox(width: 3),
                                    Text(
                                      '${r.count}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: r.reactedByMe
                                            ? c.accent
                                            : c.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
