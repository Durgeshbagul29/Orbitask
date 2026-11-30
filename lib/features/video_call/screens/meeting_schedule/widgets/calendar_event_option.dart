import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Switch tile for creating a linked project calendar event.
class CalendarEventOption extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const CalendarEventOption({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeThumbColor: c.accent,
        title: Text(
          'Add to Project Calendar',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          ),
        ),
        subtitle: Text(
          'Creates a calendar event and notifies members',
          style: TextStyle(fontSize: 12, color: c.textMuted),
        ),
      ),
    );
  }
}
