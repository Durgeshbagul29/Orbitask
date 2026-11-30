import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/wiki/controllers/project_wiki_controller.dart';
import 'package:projectchat/features/wiki/models/wiki_page_model.dart';
import 'package:projectchat/features/wiki/screens/project_wiki/widgets/wiki_tree_item_widget.dart';
import 'package:projectchat/features/wiki/screens/project_wiki/project_wiki_screen.dart';
import 'package:projectchat/features/wiki/screens/wiki_page_detail/wiki_page_detail_screen.dart';
import 'package:projectchat/features/wiki/screens/wiki_page_edit/wiki_page_edit_screen.dart';

import '../../../../../data/widgets/shimmer_loading.dart';

/// Embedded Project Wiki Tab inside ProjectDetailsScreen
class ProjectWikiTab extends StatefulWidget {
  final dynamic projectId;
  final String projectName;
  final dynamic projectColor;

  const ProjectWikiTab({
    super.key,
    required this.projectId,
    required this.projectName,
    this.projectColor,
  });

  @override
  State<ProjectWikiTab> createState() => _ProjectWikiTabState();
}

class _ProjectWikiTabState extends State<ProjectWikiTab> {
  late final ProjectWikiController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ProjectWikiController(projectId: widget.projectId);
    _controller.addListener(_onUpdate);
    _controller.fetchWikiTree();
  }

  @override
  void dispose() {
    _controller.removeListener(_onUpdate);
    _controller.dispose();
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  void _openCreatePage({int? parentId}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WikiPageEditScreen(
          projectId: widget.projectId,
          parentId: parentId,
          treeNodes: _controller.tree,
        ),
      ),
    ).then((created) {
      if (created == true) {
        _controller.fetchWikiTree(isRefresh: true);
      }
    });
  }

  void _openPageDetails(int pageId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WikiPageDetailScreen(
          projectId: widget.projectId,
          wikiPageId: pageId,
        ),
      ),
    ).then((_) {
      _controller.fetchWikiTree(isRefresh: true);
    });
  }

  void _confirmDelete(WikiTreeNode node) {
    final c = context.colors;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Delete Document?',
          style: TextStyle(
              fontFamily: 'Sora', fontWeight: FontWeight.w700, fontSize: 16),
        ),
        content: Text(
          'Are you sure you want to delete "${node.title}"?',
          style: TextStyle(color: c.textMuted, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: c.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: c.danger, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await _controller.deletePage(node.id);
                AppToast.success('Document deleted');
              } catch (e) {
                AppToast.error('Failed to delete: $e');
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (_controller.isLoading && _controller.wikiResponse == null) {
      return const AppShimmer(
        child: Column(
          children: [
            ShimmerBox(width: double.infinity, height: 48, borderRadius: 12),
            SizedBox(height: 12),
            ShimmerBox(width: double.infinity, height: 120, borderRadius: 14),
          ],
        ),
      );
    }

    if (_controller.errorMessage != null && _controller.wikiResponse == null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(Icons.error_outline_rounded, color: c.danger, size: 36),
            const SizedBox(height: 8),
            Text(_controller.errorMessage!,
                style: TextStyle(color: c.danger, fontSize: 13)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _controller.fetchWikiTree(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final tree = _controller.tree;
    final pinned = _controller.pinnedPages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Action header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.auto_stories_rounded, size: 18, color: c.accent),
                const SizedBox(width: 8),
                Text(
                  'Documentation (${_controller.totalPages})',
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: c.accent,
                  ),
                  icon: const Icon(Icons.fullscreen_rounded, size: 18),
                  label: const Text('Explorer', style: TextStyle(fontSize: 12)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProjectWikiScreen(
                          projectId: widget.projectId,
                          projectName: widget.projectName,
                          projectColor: widget.projectColor,
                        ),
                      ),
                    ).then((_) => _controller.fetchWikiTree(isRefresh: true));
                  },
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    visualDensity: VisualDensity.compact,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Add Page', style: TextStyle(fontSize: 12)),
                  onPressed: () => _openCreatePage(),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Pinned horizontal cards (if any)
        if (pinned.isNotEmpty) ...[
          SizedBox(
            height: 74,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: pinned.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final page = pinned[index];
                return InkWell(
                  onTap: () => _openPageDetails(page.id),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 150,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.border.withAlpha(50)),
                    ),
                    child: Row(
                      children: [
                        Text(page.icon, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            page.title,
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
          ),
          const SizedBox(height: 14),
        ],

        // Hierarchy Tree or Empty state
        if (tree.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.border.withAlpha(40)),
            ),
            alignment: Alignment.center,
            child: Column(
              children: [
                Icon(Icons.menu_book_rounded,
                    size: 40, color: c.textMuted.withAlpha(120)),
                const SizedBox(height: 8),
                const Text(
                  'No Wiki Pages Yet',
                  style: TextStyle(
                      fontFamily: 'Sora',
                      fontWeight: FontWeight.w700,
                      fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  'Start documenting this project by creating the first page.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Create Page'),
                  onPressed: () => _openCreatePage(),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.border.withAlpha(40)),
            ),
            child: Column(
              children: tree.map((node) {
                return WikiTreeItemWidget(
                  node: node,
                  level: 0,
                  isExpanded: _controller.isNodeExpanded(node.id),
                  onToggleExpand: (id) => _controller.toggleNodeExpanded(id),
                  onSelectNode: (n) => _openPageDetails(n.id),
                  onAddSubPage: (n) => _openCreatePage(parentId: n.id),
                  onTogglePin: (n) async {
                    try {
                      final isPinned = await _controller.togglePin(n.id);
                      AppToast.success(
                          isPinned ? 'Document pinned' : 'Document unpinned');
                    } catch (e) {
                      AppToast.error('Failed to toggle pin: $e');
                    }
                  },
                  onToggleLock: (n) async {
                    try {
                      final isLocked = await _controller.toggleLock(n.id);
                      AppToast.success(
                          isLocked ? 'Document locked' : 'Document unlocked');
                    } catch (e) {
                      AppToast.error('Failed to toggle lock: $e');
                    }
                  },
                  onDelete: (n) => _confirmDelete(n),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
