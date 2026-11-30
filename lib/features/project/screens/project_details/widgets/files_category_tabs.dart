import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// WhatsApp-style segmented category switcher for Files (Images vs Other Files)
class FilesCategoryTabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final int imageCount;
  final int otherFilesCount;

  const FilesCategoryTabs({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    this.imageCount = 0,
    this.otherFilesCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.pageBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              context: context,
              index: 0,
              icon: Icons.photo_library_outlined,
              activeIcon: Icons.photo_library_rounded,
              label: 'Images',
              count: imageCount,
              isSelected: selectedIndex == 0,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildTabButton(
              context: context,
              index: 1,
              icon: Icons.folder_outlined,
              activeIcon: Icons.folder_rounded,
              label: 'Other Files',
              count: otherFilesCount,
              isSelected: selectedIndex == 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required BuildContext context,
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int count,
    required bool isSelected,
  }) {
    final c = context.colors;

    return InkWell(
      onTap: () => onTabSelected(index),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? c.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              size: 16,
              color: isSelected ? c.accentStrong : c.textMuted,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? c.textPrimary : c.textMuted,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: isSelected
                    ? c.accentSoft
                    : c.surface.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? c.accentStrong : c.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
