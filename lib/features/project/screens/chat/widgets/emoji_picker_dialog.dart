import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Clean WhatsApp-style emoji popup dialog for selecting emojis into the chat text field.
class EmojiPickerDialog extends StatefulWidget {
  final Function(String emoji) onEmojiSelected;

  const EmojiPickerDialog({
    super.key,
    required this.onEmojiSelected,
  });

  /// Displays the emoji popup dialog.
  static Future<void> show(
    BuildContext context, {
    required Function(String emoji) onEmojiSelected,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withAlpha(120),
      builder: (_) => EmojiPickerDialog(onEmojiSelected: onEmojiSelected),
    );
  }

  @override
  State<EmojiPickerDialog> createState() => _EmojiPickerDialogState();
}

class _EmojiPickerDialogState extends State<EmojiPickerDialog> {
  String _selectedCategory = 'Popular';

  static const Map<String, List<String>> _categories = {
    'Popular': [
      '👍',
      '❤️',
      '😂',
      '🔥',
      '🎉',
      '👏',
      '🙏',
      '😍',
      '😊',
      '🚀',
      '💯',
      '✨',
      '🤔',
      '😭',
      '😎',
      '🥳',
      '💪',
      '✅',
    ],
    'Smiles': [
      '😀',
      '😃',
      '😄',
      '😁',
      '😆',
      '😅',
      '😂',
      '🤣',
      '😊',
      '😇',
      '🙂',
      '😉',
      '😌',
      '😍',
      '🥰',
      '😘',
      '😋',
      '😜',
      '🤪',
      '😎',
      '🤩',
      '🥳',
      '😏',
      '🤔',
      '🤫',
      '🤐',
      '😴',
      '🥺',
      '😭',
      '😱',
      '😡',
      '🤯',
      '🥵',
      '🥶',
      '😷',
      '🤕',
    ],
    'Hands': [
      '👍',
      '👎',
      '👏',
      '🙌',
      '👐',
      '🤲',
      '🤝',
      '🙏',
      '✌️',
      '🤞',
      '🤟',
      '🤘',
      '🤙',
      '👈',
      '👉',
      '👆',
      '👇',
      '✋',
      '🤚',
      '🖐️',
      '🖖',
      '👋',
      '💪',
      '👊',
    ],
    'Hearts': [
      '❤️',
      '🧡',
      '💛',
      '💚',
      '💙',
      '💜',
      '🖤',
      '🤍',
      '🤎',
      '💔',
      '❣️',
      '💕',
      '💞',
      '💓',
      '💗',
      '💖',
      '💘',
      '💝',
    ],
    'Objects': [
      '🔥',
      '✨',
      '⚡',
      '💥',
      '💯',
      '🎉',
      '🎊',
      '🚀',
      '🎯',
      '🏆',
      '🥇',
      '🥈',
      '🥉',
      '🎈',
      '🎁',
      '💡',
      '📌',
      '✅',
      '⭐',
      '🌟',
      '🔔',
      '📢',
      '💼',
      '☕',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final emojis = _categories[_selectedCategory] ?? _categories['Popular']!;

    return Dialog(
      backgroundColor: c.surface,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: c.border.withAlpha(120)),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380, maxHeight: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Dialog Header ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 10, 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: c.accent.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.emoji_emotions_rounded,
                      size: 18,
                      color: c.accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Select Emoji',
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon:
                        Icon(Icons.close_rounded, size: 20, color: c.textMuted),
                    splashRadius: 18,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // ── Category Tabs ──────────────────────────────────────────────
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: _categories.keys.map((cat) {
                  final isSelected = cat == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? Colors.white : c.textMuted,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: c.accent,
                      backgroundColor: c.pageBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color:
                              isSelected ? c.accent : c.border.withAlpha(100),
                        ),
                      ),
                      showCheckmark: false,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 0),
                      onSelected: (_) {
                        setState(() => _selectedCategory = cat);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),

            const Divider(height: 1),

            // ── Emoji Grid ─────────────────────────────────────────────────
            Flexible(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                  childAspectRatio: 1.0,
                ),
                itemCount: emojis.length,
                itemBuilder: (context, index) {
                  final emoji = emojis[index];
                  return InkWell(
                    onTap: () {
                      widget.onEmojiSelected(emoji);
                      Navigator.of(context).pop();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Center(
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
