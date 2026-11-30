import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Modal dialog for choosing a Notion-style document icon (emoji)
class WikiIconPickerDialog extends StatelessWidget {
  final String selectedIcon;

  const WikiIconPickerDialog({
    super.key,
    required this.selectedIcon,
  });

  static const List<String> commonIcons = [
    '📄',
    '🚀',
    '💡',
    '📚',
    '⚙️',
    '🔒',
    '📝',
    '🎯',
    '📊',
    '🛠️',
    '🧩',
    '🏷️',
    '🌐',
    '📦',
    '💻',
    '📌',
    '🔬',
    '🔍',
    '🏗️',
    '📋',
    '🎨',
    '🧪',
    '🛡️',
    '📈',
    '💬',
    '🔑',
    '📱',
    '⚡',
    '🌟',
    '🔔',
    '🚩',
    '💼',
    '🗺️',
    '☕',
    '🔥',
    '✨',
    '📖',
    '💾',
    '📂',
    '🎉',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AlertDialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: c.accentSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child:
                Icon(Icons.emoji_emotions_outlined, color: c.accent, size: 20),
          ),
          const SizedBox(width: 12),
          const Text(
            'Select Document Icon',
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 320,
        height: 280,
        child: GridView.builder(
          physics: const BouncingScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: commonIcons.length,
          itemBuilder: (context, index) {
            final icon = commonIcons[index];
            final isSelected = icon == selectedIcon;

            return InkWell(
              onTap: () => Navigator.pop(context, icon),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? c.accent.withAlpha(35) : c.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? c.accent : c.border.withAlpha(50),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  icon,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
            );
          },
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: c.textMuted)),
        ),
      ],
    );
  }
}
