import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Selectable accent colour theme card (Royal Purple #6D5BD0 / Electric Blue #2563EB).
class ColorThemeOptionTile extends StatelessWidget {
  const ColorThemeOptionTile({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
    this.isDefault = false,
  });

  final AppColorTheme option;
  final bool selected;
  final VoidCallback onTap;
  final bool isDefault;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? option.swatch.withValues(alpha: 0.10) : c.pageBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? option.swatch : c.border.withValues(alpha: 0.8),
            width: selected ? 1.8 : 1.0,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: option.swatch.withValues(alpha: 0.16),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: option.swatch,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.85),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: option.swatch.withValues(alpha: 0.30),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? option.swatch : c.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isDefault) ...[
                    const SizedBox(height: 1),
                    Text(
                      'Default',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? option.swatch : Colors.transparent,
                border: Border.all(
                  color: selected ? option.swatch : c.border,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
