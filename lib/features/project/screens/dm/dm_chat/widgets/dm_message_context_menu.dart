import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../../../models/dm_message_model.dart';

/// WhatsApp-style contextual action menu shown on DM message long-press.
///
/// Features:
/// - Quick emoji reaction bar with WhatsApp defaults & expandable '+' picker
/// - Active user reaction highlight
/// - Edit Message (only for editable text messages sent by current user)
/// - Copy Text
/// - Delete Message (with danger styling)
class DmMessageContextMenu extends StatefulWidget {
  final DmMessageModel message;
  final bool isMe;
  final Function(String emoji) onReact;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const DmMessageContextMenu({
    super.key,
    required this.message,
    required this.isMe,
    required this.onReact,
    this.onEdit,
    this.onDelete,
  });

  /// Displays the contextual action menu.
  static Future<void> show(
    BuildContext context, {
    required DmMessageModel message,
    required bool isMe,
    required Function(String emoji) onReact,
    VoidCallback? onEdit,
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DmMessageContextMenu(
        message: message,
        isMe: isMe,
        onReact: onReact,
        onEdit: onEdit,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<DmMessageContextMenu> createState() => _DmMessageContextMenuState();
}

class _DmMessageContextMenuState extends State<DmMessageContextMenu> {
  bool _isMoreEmojisOpen = false;

  // Standard WhatsApp reaction emojis
  static const List<String> _quickEmojis = ['👍', '❤️', '😂', '😮', '😢', '🙏'];

  // Extended WhatsApp / popular emoji set
  static const List<String> _moreEmojis = [
    '🔥',
    '🎉',
    '👏',
    '🚀',
    '💯',
    '🤔',
    '👀',
    '✨',
    '🤝',
    '💪',
    '😍',
    '🤩',
    '✅',
    '⚡',
    '💡',
    '📌',
    '😎',
    '🙌',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDeleted = widget.message.isDeleted;
    final isTextMsg = widget.message.type == 'text' || widget.message.type.isEmpty;
    final canEdit = widget.isMe && isTextMsg && !isDeleted;
    final canDelete = widget.isMe && !isDeleted;
    final canCopy = !isDeleted && widget.message.body.isNotEmpty;

    // Set of emojis the current user has already reacted with
    final userActiveEmojis = widget.message.reactions
        .where((r) => r.reactedByMe)
        .map((r) => r.emoji)
        .toSet();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(top: BorderSide(color: c.border.withValues(alpha: 0.6))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: c.isDark ? 0.35 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle Bar
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: c.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 14),

            // WhatsApp-Style Emoji Reaction Bar
            if (!isDeleted) ...[
              Container(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  color: c.pageBg,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: c.border.withValues(alpha: 0.5)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ..._quickEmojis.map((emoji) {
                      final isSelected = userActiveEmojis.contains(emoji);
                      return _buildEmojiButton(emoji, isSelected, c);
                    }),

                    // '+' Button for more emojis
                    InkWell(
                      onTap: () {
                        setState(() => _isMoreEmojisOpen = !_isMoreEmojisOpen);
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: _isMoreEmojisOpen
                              ? c.accentSoft
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isMoreEmojisOpen
                              ? Icons.close_rounded
                              : Icons.add_rounded,
                          size: 20,
                          color: _isMoreEmojisOpen
                              ? c.accentStrong
                              : c.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Expanded Extended Emoji Picker
              if (_isMoreEmojisOpen) ...[
                const SizedBox(height: 10),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  decoration: BoxDecoration(
                    color: c.pageBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.border.withValues(alpha: 0.5)),
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: _moreEmojis.map((emoji) {
                      final isSelected = userActiveEmojis.contains(emoji);
                      return _buildEmojiButton(emoji, isSelected, c);
                    }).toList(),
                  ),
                ),
              ],

              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 6),
            ],

            // Action: Edit
            if (canEdit && widget.onEdit != null) ...[
              _MenuItem(
                icon: Icons.edit_rounded,
                iconColor: const Color(0xFFF59E0B),
                title: 'Edit Message',
                onTap: () {
                  Navigator.pop(context);
                  widget.onEdit!();
                },
              ),
            ],

            // Action: Copy Text
            if (canCopy) ...[
              _MenuItem(
                icon: Icons.copy_rounded,
                iconColor: const Color(0xFF3B82F6),
                title: 'Copy Text',
                onTap: () {
                  Clipboard.setData(ClipboardData(text: widget.message.body));
                  Navigator.pop(context);
                  AppToast.success('Copied to clipboard');
                },
              ),
            ],

            // Action: Delete
            if (canDelete && widget.onDelete != null) ...[
              const Divider(height: 1),
              const SizedBox(height: 4),
              _MenuItem(
                icon: Icons.delete_outline_rounded,
                iconColor: c.danger,
                title: 'Delete Message',
                titleColor: c.danger,
                onTap: () {
                  Navigator.pop(context);
                  widget.onDelete!();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmojiButton(String emoji, bool isSelected, AppColors c) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        widget.onReact(emoji);
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? c.accentSoft : Colors.transparent,
          shape: BoxShape.circle,
          border:
              isSelected ? Border.all(color: c.accentStrong, width: 1.5) : null,
        ),
        child: Text(
          emoji,
          style: const TextStyle(fontSize: 23),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Color? titleColor;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.titleColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: titleColor ?? c.textPrimary,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onTap: onTap,
    );
  }
}
