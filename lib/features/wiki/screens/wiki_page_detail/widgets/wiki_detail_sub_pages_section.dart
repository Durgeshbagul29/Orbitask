import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/wiki_page_model.dart';
import '../wiki_page_detail_screen.dart';

/// Section listing child sub-pages of the current wiki document.
class WikiDetailSubPagesSection extends StatelessWidget {
  final List<WikiTreeNode> children;
  final dynamic projectId;

  const WikiDetailSubPagesSection({
    super.key,
    required this.children,
    required this.projectId,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 36),
        const Divider(height: 1),
        const SizedBox(height: 20),
        Row(
          children: [
            Icon(Icons.folder_open_rounded, size: 18, color: c.accent),
            const SizedBox(width: 8),
            Text(
              'Sub-pages (${children.length})',
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children.map((child) {
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WikiPageDetailScreen(
                    projectId: projectId,
                    wikiPageId: child.id,
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.border.withAlpha(40)),
              ),
              child: Row(
                children: [
                  Text(child.icon, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      child.title,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded,
                      size: 18, color: c.textMuted),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
