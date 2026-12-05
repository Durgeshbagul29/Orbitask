import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'wiki_page_markdown_toolbar.dart';

/// Card containing the Write / Preview tab switcher, markdown toolbar,
/// and the body text editor or live markdown preview.
class WikiPageEditorCard extends StatelessWidget {
  final int activeTab;
  final Color coverColor;
  final TextEditingController bodyController;
  final ValueChanged<int> onTabChanged;
  final ValueChanged<String> onInsertPrefix;
  final void Function(String prefix, String suffix) onInsertWrap;

  const WikiPageEditorCard({
    super.key,
    required this.activeTab,
    required this.coverColor,
    required this.bodyController,
    required this.onTabChanged,
    required this.onInsertPrefix,
    required this.onInsertWrap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    Widget tabItem({
      required int index,
      required IconData icon,
      required String label,
    }) {
      final isActive = activeTab == index;
      return Expanded(
        child: InkWell(
          onTap: () => onTabChanged(index),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isActive ? c.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                          color: Colors.black.withAlpha(10), blurRadius: 4)
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isActive ? coverColor : c.textMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive ? coverColor : c.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tab switcher (Write vs Preview)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              children: [
                tabItem(
                  index: 0,
                  icon: Icons.edit_note_rounded,
                  label: 'Write Markdown',
                ),
                tabItem(
                  index: 1,
                  icon: Icons.visibility_rounded,
                  label: 'Live Preview',
                ),
              ],
            ),
          ),

          // Markdown quick toolbar (only shown in Write tab)
          if (activeTab == 0)
            WikiPageMarkdownToolbar(
              onInsertPrefix: onInsertPrefix,
              onInsertWrap: onInsertWrap,
            ),

          const Divider(height: 1),

          // Editor / Preview Body
          if (activeTab == 0)
            TextField(
              controller: bodyController,
              maxLines: 16,
              style: const TextStyle(
                  fontFamily: 'Outfit', fontSize: 14, height: 1.5),
              decoration: InputDecoration(
                hintText:
                    '# Architecture Overview\n\nWrite your document using Markdown...',
                hintStyle: TextStyle(color: c.textMuted, fontSize: 14),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
            )
          else
            Container(
              constraints: const BoxConstraints(minHeight: 280),
              padding: const EdgeInsets.all(16),
              child: MarkdownBody(
                data: bodyController.text.trim().isNotEmpty
                    ? bodyController.text
                    : '_Nothing to preview yet._',
                styleSheet:
                    MarkdownStyleSheet.fromTheme(Theme.of(context)),
              ),
            ),
        ],
      ),
    );
  }
}
