import 'package:flutter/material.dart';

/// Preset cover color chips for Wiki documents
class WikiColorPickerWidget extends StatelessWidget {
  final String selectedColorHex;
  final ValueChanged<String> onColorSelected;

  const WikiColorPickerWidget({
    super.key,
    required this.selectedColorHex,
    required this.onColorSelected,
  });

  static const List<String> presetColors = [
    '#6D5BD0', // Primary Brand Purple
    '#3B82F6', // Blue
    '#0EA5E9', // Sky Blue
    '#10B981', // Emerald
    '#00B8A9', // Teal
    '#F59E0B', // Amber
    '#F97316', // Orange
    '#EF4444', // Red
    '#EC4899', // Pink
    '#8B5CF6', // Violet
    '#64748B', // Slate
    '#1E293B', // Charcoal
  ];

  static Color parseHex(String hex, {Color fallback = const Color(0xFF6D5BD0)}) {
    try {
      final clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) {
        return Color(int.parse('FF$clean', radix: 16));
      } else if (clean.length == 8) {
        return Color(int.parse(clean, radix: 16));
      }
    } catch (_) {}
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: presetColors.map((hex) {
        final isSelected =
            hex.toLowerCase() == selectedColorHex.toLowerCase();
        final color = parseHex(hex);

        return GestureDetector(
          onTap: () => onColorSelected(hex),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.white : Colors.transparent,
                width: 2.5,
              ),
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                    color: color.withAlpha(120),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: isSelected
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                : null,
          ),
        );
      }).toList(),
    );
  }
}
