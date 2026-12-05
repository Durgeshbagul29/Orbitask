import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Optional revision summary text field shown when editing an existing document.
class WikiPageRevisionSummaryField extends StatelessWidget {
  final TextEditingController controller;

  const WikiPageRevisionSummaryField({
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
        decoration: InputDecoration(
          labelText: 'Revision Summary (Optional)',
          labelStyle: TextStyle(color: c.textMuted, fontSize: 13),
          hintText: 'e.g., Updated API endpoints and setup guide',
          hintStyle: TextStyle(color: c.textMuted, fontSize: 12),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }
}
