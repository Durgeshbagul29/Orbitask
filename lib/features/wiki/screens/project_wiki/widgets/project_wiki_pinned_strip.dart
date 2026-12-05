import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/wiki_page_model.dart';

/// Horizontal scrollable strip of pinned wiki pages.
class ProjectWikiPinnedStrip extends StatelessWidget {
  final List<WikiPageSummary> pinned;
  final ValueChanged<int> onPageTap;

  const ProjectWikiPinnedStrip({
    super.key,
    required this.pinned,
    required this.onPageTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: pinned.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = pinned[index];
          return InkWell(
            onTap: () => onPageTap(item.id),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 160,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.border.withAlpha(50)),
              ),
              child: Row(
                children: [
                  Text(item.icon, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
