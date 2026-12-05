import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Horizontal scrollable markdown formatting toolbar with text and icon buttons.
///
/// Provides quick shortcuts for headings, bold, italic, lists, code blocks,
/// blockquotes, links, and task lists.
class WikiPageMarkdownToolbar extends StatelessWidget {
  final ValueChanged<String> onInsertPrefix;
  final void Function(String prefix, String suffix) onInsertWrap;

  const WikiPageMarkdownToolbar({
    super.key,
    required this.onInsertPrefix,
    required this.onInsertWrap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    Widget toolBtn(String label, VoidCallback onTap) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: c.textPrimary,
            ),
          ),
        ),
      );
    }

    Widget toolIcon(IconData icon, VoidCallback onTap) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Icon(icon, size: 17, color: c.textPrimary),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          toolBtn('H1', () => onInsertPrefix('# ')),
          toolBtn('H2', () => onInsertPrefix('## ')),
          toolBtn('H3', () => onInsertPrefix('### ')),
          toolIcon(Icons.format_bold_rounded,
              () => onInsertWrap('**', '**')),
          toolIcon(Icons.format_italic_rounded,
              () => onInsertWrap('*', '*')),
          toolIcon(Icons.format_list_bulleted_rounded,
              () => onInsertPrefix('- ')),
          toolIcon(Icons.format_list_numbered_rounded,
              () => onInsertPrefix('1. ')),
          toolIcon(Icons.code_rounded,
              () => onInsertWrap('```\n', '\n```')),
          toolIcon(Icons.format_quote_rounded,
              () => onInsertPrefix('> ')),
          toolIcon(Icons.link_rounded,
              () => onInsertWrap('[link title](', ')')),
          toolIcon(Icons.check_box_outlined,
              () => onInsertPrefix('- [ ] ')),
        ],
      ),
    );
  }
}
