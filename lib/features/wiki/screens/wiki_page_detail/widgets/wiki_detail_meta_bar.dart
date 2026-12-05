import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/wiki_page_model.dart';

/// Metadata bar showing author, reading time, updated date, and status pills.
class WikiDetailMetaBar extends StatelessWidget {
  final WikiPageDetail page;
  final Color coverColor;
  final String Function(DateTime?) formatDate;

  const WikiDetailMetaBar({
    super.key,
    required this.page,
    required this.coverColor,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        // Author
        if (page.updatedBy != null || page.createdBy != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 10,
                backgroundColor: coverColor,
                child: Text(
                  page.updatedBy?.initials ??
                      page.createdBy?.initials ??
                      'U',
                  style: const TextStyle(
                      fontSize: 9,
                      color: Colors.white,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                page.updatedBy?.name ?? page.createdBy?.name ?? 'Admin',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: c.textMuted,
                ),
              ),
            ],
          ),

        // Reading time
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.schedule_rounded, size: 14, color: c.textMuted),
            const SizedBox(width: 4),
            Text(
              '${page.readingTime} min read',
              style: TextStyle(fontSize: 12, color: c.textMuted),
            ),
          ],
        ),

        // Updated date
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_today_rounded, size: 13, color: c.textMuted),
            const SizedBox(width: 4),
            Text(
              formatDate(page.updatedAt ?? page.createdAt),
              style: TextStyle(fontSize: 12, color: c.textMuted),
            ),
          ],
        ),

        // Pinned pill
        if (page.isPinned)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
            decoration: BoxDecoration(
              color: c.accentSoft,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.push_pin_rounded, size: 12, color: c.accent),
                const SizedBox(width: 4),
                Text(
                  'Pinned',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: c.accent),
                ),
              ],
            ),
          ),

        // Locked pill
        if (page.isLocked)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
            decoration: BoxDecoration(
              color: c.secondary.withAlpha(25),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_rounded, size: 12, color: c.secondary),
                const SizedBox(width: 4),
                Text(
                  'Locked',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: c.secondary),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
