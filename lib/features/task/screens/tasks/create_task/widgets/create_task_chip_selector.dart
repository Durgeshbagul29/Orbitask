import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

class CreateTaskChipSelector extends StatelessWidget {
  final String label;
  final List<Map<String, String>> options;
  final String selectedKey;
  final Color Function(String label) colorResolver;
  final ValueChanged<String> onSelected;
  final double runSpacing;

  const CreateTaskChipSelector({
    super.key,
    required this.label,
    required this.options,
    required this.selectedKey,
    required this.colorResolver,
    required this.onSelected,
    this.runSpacing = 0,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: c.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: runSpacing,
          children: options.map((opt) {
            final key = opt['key']!;
            final itemLabel = opt['label']!;
            final selected = key == selectedKey;
            final chipColor = colorResolver(itemLabel);
            return ChoiceChip(
              label: Text(itemLabel),
              selected: selected,
              selectedColor: chipColor.withAlpha(45),
              labelStyle: TextStyle(
                color: selected ? chipColor : c.textPrimary,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13,
              ),
              backgroundColor: c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: selected ? chipColor : c.border,
                ),
              ),
              onSelected: (val) {
                if (val) onSelected(key);
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
