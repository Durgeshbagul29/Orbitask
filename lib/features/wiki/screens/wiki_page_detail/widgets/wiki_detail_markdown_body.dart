import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Styled Markdown body viewer for Wiki document content.
class WikiDetailMarkdownBody extends StatelessWidget {
  final String body;

  const WikiDetailMarkdownBody({super.key, required this.body});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return MarkdownBody(
      data: body.isNotEmpty
          ? body
          : '_No content written for this document yet._',
      selectable: true,
      styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
        h1: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          height: 1.5,
        ),
        h2: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          height: 1.5,
        ),
        h3: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 15,
          fontWeight: FontWeight.w600,
          height: 1.5,
        ),
        p: TextStyle(
          fontFamily: 'Outfit',
          fontSize: 15,
          height: 1.6,
          color: c.textPrimary,
        ),
        code: TextStyle(
          backgroundColor: c.surface,
          fontFamily: 'monospace',
          fontSize: 13,
          color: c.accent,
        ),
        codeblockDecoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.border.withAlpha(60)),
        ),
        blockquoteDecoration: BoxDecoration(
          color: c.accentSoft.withAlpha(30),
          borderRadius: BorderRadius.circular(6),
          border: Border(left: BorderSide(color: c.accent, width: 3)),
        ),
        listBullet: TextStyle(color: c.accent, fontSize: 15),
      ),
    );
  }
}
