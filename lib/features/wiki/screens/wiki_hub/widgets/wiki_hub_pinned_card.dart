import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/wiki_page_model.dart';
import '../../wiki_page_edit/widgets/wiki_color_picker_widget.dart';

/// Compact horizontal card representing a pinned Wiki document.
class WikiHubPinnedCard extends StatelessWidget {
  final WikiPageSummary page;
  final VoidCallback onTap;

  const WikiHubPinnedCard({
    super.key,
    required this.page,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final coverColor =
        WikiColorPickerWidget.parseHex(page.coverColor, fallback: c.accent);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border.withAlpha(50)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: coverColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  alignment: Alignment.center,
                  child: Text(page.icon, style: const TextStyle(fontSize: 14)),
                ),
                const Spacer(),
                Icon(Icons.push_pin_rounded, size: 14, color: c.accent),
              ],
            ),
            Text(
              page.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
