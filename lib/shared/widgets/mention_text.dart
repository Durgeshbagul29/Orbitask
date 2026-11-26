import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Renders message or comment text with WhatsApp/Slack-style highlighted @mentions.
class MentionText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextStyle? mentionStyle;
  final bool selectable;
  final void Function(String mention)? onMentionTap;
  final int? maxLines;
  final TextOverflow? overflow;

  const MentionText(
    this.text, {
    super.key,
    this.style,
    this.mentionStyle,
    this.selectable = false,
    this.onMentionTap,
    this.maxLines,
    this.overflow,
  });

  /// Regex matching @mentions (e.g., @john_doe, @sarah123, @alex)
  static final RegExp mentionRegex =
      RegExp(r'(?:^|[\s\(\[\{])@([a-zA-Z0-9_\.\-]+)');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final defaultStyle = style ?? TextStyle(fontSize: 14, color: c.textPrimary);
    final highlightStyle = mentionStyle ??
        defaultStyle.copyWith(
          color: c.accent,
          fontWeight: FontWeight.w700,
        );

    final spans = _buildSpans(text, defaultStyle, highlightStyle);

    if (selectable) {
      return SelectableText.rich(
        TextSpan(children: spans),
        style: defaultStyle,
        maxLines: maxLines,
      );
    }

    return Text.rich(
      TextSpan(children: spans),
      style: defaultStyle,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
    );
  }

  List<InlineSpan> _buildSpans(
    String fullText,
    TextStyle baseStyle,
    TextStyle mentionHighlightStyle,
  ) {
    final List<InlineSpan> spans = [];
    if (fullText.isEmpty) return spans;

    final matches = mentionRegex.allMatches(fullText);
    int currentIndex = 0;

    for (final match in matches) {
      // Find where '@' starts in the match (since regex may have captured a leading space)
      final matchStr = match.group(0)!;
      final atRelativeIndex = matchStr.indexOf('@');
      final atActualIndex = match.start + atRelativeIndex;

      // Add preceding plain text before '@'
      if (atActualIndex > currentIndex) {
        spans.add(
          TextSpan(
            text: fullText.substring(currentIndex, atActualIndex),
            style: baseStyle,
          ),
        );
      }

      // The mention token including '@'
      final mentionToken = fullText.substring(atActualIndex, match.end);

      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: GestureDetector(
            onTap: onMentionTap != null
                ? () => onMentionTap!(mentionToken)
                : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: mentionHighlightStyle.color?.withValues(alpha: 0.12) ??
                    const Color(0xFF2563EB).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                mentionToken,
                style: mentionHighlightStyle.copyWith(
                  height: 1.2,
                ),
              ),
            ),
          ),
        ),
      );

      currentIndex = match.end;
    }

    // Trailing text after the last match
    if (currentIndex < fullText.length) {
      spans.add(
        TextSpan(
          text: fullText.substring(currentIndex),
          style: baseStyle,
        ),
      );
    }

    return spans;
  }
}
