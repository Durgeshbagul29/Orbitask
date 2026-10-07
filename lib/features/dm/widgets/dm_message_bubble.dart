import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import '../models/dm_message_model.dart';
import 'dm_file_message.dart';
import 'dm_image_message.dart';
import 'dm_poll_message.dart';
import 'dm_voice_message.dart';

/// Message Bubble Widget for rendering direct messages
class DmMessageBubble extends StatelessWidget {
  final DmMessageModel message;
  final bool isMe;
  final VoidCallback? onDelete;
  final void Function(int optionIndex)? onVotePoll;

  const DmMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onDelete,
    this.onVotePoll,
  });

  void _showContextMenu(BuildContext context) {
    final c = context.colors;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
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
              const SizedBox(height: 12),
              if (message.body.isNotEmpty && !message.isDeleted)
                ListTile(
                  leading: const Icon(Icons.copy_rounded, size: 20),
                  title: const Text('Copy Text'),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: message.body));
                    Navigator.pop(ctx);
                    AppToast.success('Copied to clipboard');
                  },
                ),
              if (isMe && !message.isDeleted && onDelete != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded,
                      size: 20, color: Colors.red),
                  title: const Text('Delete Message',
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(ctx);
                    onDelete!();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDeleted = message.isDeleted;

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
                  color: isMe ? c.accent : c.surface,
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
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 1.5),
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
                              color: isMe ? Colors.white70 : c.textMuted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'This message was deleted',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                fontSize: 12.5,
                                color: isMe ? Colors.white70 : c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      // Content by Type
                      if (message.type == 'image')
                        DmImageMessage(message: message, isMe: isMe)
                      else if (message.type == 'file' ||
                          message.type == 'document')
                        DmFileMessage(message: message, isMe: isMe)
                      else if (message.type == 'voice')
                        DmVoiceMessage(message: message, isMe: isMe)
                      else if (message.type == 'poll')
                        DmPollMessage(
                            message: message, isMe: isMe, onVote: onVotePoll)
                      else
                        Text(
                          message.body,
                          style: TextStyle(
                            fontSize: 14,
                            color: isMe ? Colors.white : c.textPrimary,
                            height: 1.35,
                          ),
                        ),
                    ],

                    const SizedBox(height: 3),
                    // Message Timestamp & Status Indicators
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (message.isEdited && !isDeleted) ...[
                          Text(
                            'Edited',
                            style: TextStyle(
                              fontSize: 10,
                              fontStyle: FontStyle.italic,
                              color: isMe ? Colors.white70 : c.textMuted,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          message.timeFormatted,
                          style: TextStyle(
                            fontSize: 10,
                            color: isMe ? Colors.white70 : c.textMuted,
                          ),
                        ),
                        if (isMe && !isDeleted) ...[
                          const SizedBox(width: 4),
                          Icon(
                            message.isRead
                                ? Icons.done_all_rounded
                                : Icons.done_rounded,
                            size: 13,
                            color: message.isRead
                                ? const Color(0xFF67E8F9)
                                : Colors.white70,
                          ),
                        ],
                      ],
                    ),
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
