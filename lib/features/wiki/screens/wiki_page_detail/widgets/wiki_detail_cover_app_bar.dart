import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/wiki_page_model.dart';

/// SliverAppBar with gradient cover banner and all document action buttons.
class WikiDetailCoverAppBar extends StatelessWidget {
  final WikiPageDetail page;
  final Color coverColor;
  final VoidCallback onBack;
  final VoidCallback onShowToc;
  final VoidCallback onTogglePin;
  final VoidCallback onToggleLock;
  final VoidCallback onOpenRevisions;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const WikiDetailCoverAppBar({
    super.key,
    required this.page,
    required this.coverColor,
    required this.onBack,
    required this.onShowToc,
    required this.onTogglePin,
    required this.onToggleLock,
    required this.onOpenRevisions,
    required this.onEdit,
    required this.onDelete,
  });

  Widget _circleAction(Widget child) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(80),
        shape: BoxShape.circle,
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SliverAppBar(
      expandedHeight: 180.0,
      pinned: true,
      backgroundColor: coverColor,
      elevation: 0,
      leading: IconButton(
        icon: _circleAction(const Icon(Icons.arrow_back_rounded,
            color: Colors.white, size: 18)),
        onPressed: onBack,
      ),
      actions: [
        // TOC button
        if (page.tableOfContents.isNotEmpty)
          IconButton(
            tooltip: 'Table of Contents',
            icon: _circleAction(const Icon(Icons.format_list_bulleted_rounded,
                color: Colors.white, size: 18)),
            onPressed: onShowToc,
          ),

        // Pin Toggle
        IconButton(
          tooltip: page.isPinned ? 'Unpin' : 'Pin',
          icon: _circleAction(Icon(
            page.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
            color: Colors.white,
            size: 18,
          )),
          onPressed: onTogglePin,
        ),

        // Lock Toggle
        IconButton(
          tooltip: page.isLocked ? 'Unlock' : 'Lock',
          icon: _circleAction(Icon(
            page.isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
            color: Colors.white,
            size: 18,
          )),
          onPressed: onToggleLock,
        ),

        // Revision History
        IconButton(
          tooltip: 'Revisions',
          icon: _circleAction(const Icon(Icons.history_rounded,
              color: Colors.white, size: 18)),
          onPressed: onOpenRevisions,
        ),

        // Edit Document
        IconButton(
          tooltip: 'Edit Document',
          icon: _circleAction(const Icon(Icons.edit_rounded,
              color: Colors.white, size: 18)),
          onPressed: onEdit,
        ),

        // 3-dot More (Delete)
        PopupMenuButton<String>(
          icon: _circleAction(const Icon(Icons.more_vert_rounded,
              color: Colors.white, size: 18)),
          color: c.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onSelected: (val) {
            if (val == 'delete') onDelete();
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline_rounded,
                      color: c.danger, size: 18),
                  const SizedBox(width: 8),
                  Text('Delete Document',
                      style: TextStyle(color: c.danger, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [coverColor, coverColor.withAlpha(200)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                bottom: -20,
                child: Opacity(
                  opacity: 0.15,
                  child: Text(
                    page.icon,
                    style: const TextStyle(fontSize: 140),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
