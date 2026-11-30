import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../../../data/widgets/shimmer_loading.dart';
import '../../controllers/project_wiki_controller.dart';
import '../../models/wiki_page_model.dart';
import '../wiki_page_edit/widgets/wiki_color_picker_widget.dart';
import 'widgets/wiki_tree_item_widget.dart';
import '../wiki_page_detail/wiki_page_detail_screen.dart';
import '../wiki_page_edit/wiki_page_edit_screen.dart';

/// Project Wiki Explorer Screen (GET /projects/:projectId/wiki)
class ProjectWikiScreen extends StatefulWidget {
  final dynamic projectId;
  final String projectName;
  final dynamic projectColor;

  const ProjectWikiScreen({
    super.key,
    required this.projectId,
    required this.projectName,
    this.projectColor,
  });

  @override
  State<ProjectWikiScreen> createState() => _ProjectWikiScreenState();
}

class _ProjectWikiScreenState extends State<ProjectWikiScreen> {
  late final ProjectWikiController _controller;
  final TextEditingController _searchController = TextEditingController();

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
    _searchController.dispose();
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
          'Are you sure you want to delete "${node.title}"? Any sub-pages under it will also be deleted.',
          style: TextStyle(color: c.textMuted, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: c.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: c.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await _controller.deletePage(node.id);
                AppToast.success('Document deleted');
              } catch (e) {
                AppToast.error('Failed to delete document: $e');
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
    final Color projColor;
    if (widget.projectColor is Color) {
      projColor = widget.projectColor as Color;
    } else if (widget.projectColor is String) {
      projColor = WikiColorPickerWidget.parseHex(widget.projectColor as String,
          fallback: c.accent);
    } else {
      projColor = c.accent;
    }

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.projectName} Wiki',
              style: const TextStyle(
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            Text(
              '${_controller.totalPages} documentation pages',
              style: TextStyle(fontSize: 11, color: c.textMuted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Expand all',
            icon: const Icon(Icons.unfold_more_rounded),
            onPressed: () => _controller.expandAll(),
          ),
          IconButton(
            tooltip: 'Collapse all',
            icon: const Icon(Icons.unfold_less_rounded),
            onPressed: () => _controller.collapseAll(),
          ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _controller.fetchWikiTree(isRefresh: true),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: projColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Page',
          style: TextStyle(fontFamily: 'Sora', fontWeight: FontWeight.w600),
        ),
        onPressed: () => _openCreatePage(),
      ),
      body: RefreshIndicator(
        color: projColor,
        onRefresh: () => _controller.fetchWikiTree(isRefresh: true),
        child: _buildBody(c, projColor),
      ),
    );
  }

  Widget _buildBody(AppColors c, Color projColor) {
    if (_controller.isLoading && _controller.wikiResponse == null) {
      return _buildLoadingState();
    }

    if (_controller.errorMessage != null && _controller.wikiResponse == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded, color: c.danger, size: 48),
              const SizedBox(height: 12),
              Text(
                _controller.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.danger, fontSize: 14),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: projColor, foregroundColor: Colors.white),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try Again'),
                onPressed: () => _controller.fetchWikiTree(),
              ),
            ],
          ),
        ),
      );
    }

    final tree = _controller.filteredTree;
    final pinned = _controller.pinnedPages;

    return ListView(
      physics:
          const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      children: [
        // Search bar
        Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border.withAlpha(50)),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => _controller.setSearchQuery(val),
            decoration: InputDecoration(
              hintText: 'Search in project wiki...',
              hintStyle: TextStyle(color: c.textMuted, fontSize: 13),
              prefixIcon:
                  Icon(Icons.search_rounded, color: c.textMuted, size: 20),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _controller.setSearchQuery('');
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Pinned Section (if any and not searching)
        if (pinned.isNotEmpty && _searchController.text.isEmpty) ...[
          Row(
            children: [
              Icon(Icons.push_pin_rounded, size: 16, color: projColor),
              const SizedBox(width: 6),
              const Text(
                'Pinned Pages',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: pinned.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = pinned[index];
                return InkWell(
                  onTap: () => _openPageDetails(item.id),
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
          ),
          const SizedBox(height: 16),
        ],

        // Document Hierarchy Section Header
        Row(
          children: [
            Icon(Icons.account_tree_outlined, size: 16, color: projColor),
            const SizedBox(width: 6),
            const Text(
              'Document Hierarchy',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (tree.isEmpty)
          Container(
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

  Widget _buildLoadingState() {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ShimmerBox(
              width: double.infinity, height: 44, borderRadius: 12),
          const SizedBox(height: 16),
          const ShimmerBox(
              width: double.infinity, height: 80, borderRadius: 12),
          const SizedBox(height: 20),
          ...List.generate(
            5,
            (i) => const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: ShimmerBox(
                width: double.infinity,
                height: 48,
                borderRadius: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
