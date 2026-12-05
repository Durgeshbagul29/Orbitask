import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Empty state shown when a project has no wiki documents yet.
class ProjectWikiEmptyState extends StatelessWidget {
  final Color projColor;
  final VoidCallback onCreateFirstPage;

  const ProjectWikiEmptyState({
    super.key,
    required this.projColor,
    required this.onCreateFirstPage,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withAlpha(40)),
      ),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.auto_stories_outlined,
              size: 48, color: c.textMuted.withAlpha(120)),
          const SizedBox(height: 12),
          const Text(
            'No Documentation Yet',
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Create the first page to document architecture, specs, or onboarding.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: c.textMuted),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: projColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Create First Page'),
            onPressed: onCreateFirstPage,
          ),
        ],
      ),
    );
  }
}
