import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/wiki_hub_model.dart';
import '../../wiki_page_edit/widgets/wiki_color_picker_widget.dart';

/// Card representing a project's knowledge tree with its page count badge.
class WikiHubProjectCard extends StatelessWidget {
  final WikiProjectHubItem project;
  final VoidCallback onTap;

  const WikiHubProjectCard({
    super.key,
    required this.project,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final projectColor =
        WikiColorPickerWidget.parseHex(project.color, fallback: c.accent);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border.withAlpha(50)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: projectColor.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: projectColor.withAlpha(60)),
              ),
              alignment: Alignment.center,
              child: Text(
                project.name.isNotEmpty ? project.name[0].toUpperCase() : 'P',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: projectColor,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    project.description.isNotEmpty
                        ? project.description
                        : 'No description provided',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: c.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: c.accentSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.description_outlined, size: 14, color: c.accent),
                  const SizedBox(width: 4),
                  Text(
                    '${project.wikiPagesCount} docs',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: c.accent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: c.textMuted),
          ],
        ),
      ),
    );
  }
}
