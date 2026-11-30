import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Duration chip selector for MeetingScheduleScreen.
class MeetingDurationSelector extends StatelessWidget {
  final int durationMinutes;
  final ValueChanged<int> onChanged;

  const MeetingDurationSelector({
    super.key,
    required this.durationMinutes,
    required this.onChanged,
  });

  static const _options = [15, 30, 45, 60, 90];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Duration',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _options.map((mins) {
            final selected = durationMinutes == mins;
            return ChoiceChip(
              label: Text('$mins min'),
              selected: selected,
              onSelected: (_) => onChanged(mins),
              selectedColor: c.accent,
              backgroundColor: c.surface,
              labelStyle: TextStyle(
                color: selected ? Colors.white : c.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              side: BorderSide(color: selected ? c.accent : c.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
