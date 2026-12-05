import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Large title text field for entering the wiki document's title.
class WikiPageTitleField extends StatelessWidget {
  final TextEditingController controller;

  const WikiPageTitleField({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border.withAlpha(50)),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(
            fontFamily: 'Sora', fontSize: 18, fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          hintText: 'Document Title...',
          hintStyle: TextStyle(
              color: c.textMuted, fontSize: 18, fontWeight: FontWeight.w700),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
