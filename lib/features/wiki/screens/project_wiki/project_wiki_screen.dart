import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../controllers/project_wiki_controller.dart';
import '../../models/wiki_page_model.dart';
import '../wiki_page_edit/widgets/wiki_color_picker_widget.dart';
import '../wiki_page_detail/wiki_page_detail_screen.dart';
import '../wiki_page_edit/wiki_page_edit_screen.dart';
import 'widgets/project_wiki_empty_state.dart';
import 'widgets/project_wiki_error_view.dart';
import 'widgets/project_wiki_loading_view.dart';
import 'widgets/project_wiki_pinned_strip.dart';
import 'widgets/project_wiki_search_bar.dart';
import 'widgets/project_wiki_section_header.dart';
import 'widgets/project_wiki_tree_panel.dart';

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

  Color _resolveProjectColor(AppColors c) {
    if (widget.projectColor is Color) return widget.projectColor as Color;
    if (widget.projectColor is String) {
      return WikiColorPickerWidget.parseHex(
          widget.projectColor as String,
          fallback: c.accent);
    }
    return c.accent;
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
    ).then((_) => _controller.fetchWikiTree(isRefresh: true));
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
    final projColor = _resolveProjectColor(c);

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
      return const ProjectWikiLoadingView();
    }

    if (_controller.errorMessage != null && _controller.wikiResponse == null) {
      return ProjectWikiErrorView(
        message: _controller.errorMessage!,
        projColor: projColor,
        onRetry: () => _controller.fetchWikiTree(),
      );
    }

    final tree = _controller.filteredTree;
    final pinned = _controller.pinnedPages;

    return ListView(
      physics:
          const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      children: [
        ProjectWikiSearchBar(
          controller: _searchController,
          onChanged: _controller.setSearchQuery,
          onClear: () {
            _searchController.clear();
            _controller.setSearchQuery('');
          },
        ),
        const SizedBox(height: 16),

        // Pinned strip (hidden when searching)
        if (pinned.isNotEmpty && _searchController.text.isEmpty) ...[
          ProjectWikiSectionHeader(
            title: 'Pinned Pages',
            icon: Icons.push_pin_rounded,
            color: projColor,
          ),
          const SizedBox(height: 10),
          ProjectWikiPinnedStrip(
            pinned: pinned,
            onPageTap: _openPageDetails,
          ),
          const SizedBox(height: 16),
        ],

        // Document hierarchy header
        ProjectWikiSectionHeader(
          title: 'Document Hierarchy',
          icon: Icons.account_tree_outlined,
          color: projColor,
        ),
        const SizedBox(height: 8),

        // Tree or empty state
        if (tree.isEmpty)
          ProjectWikiEmptyState(
            projColor: projColor,
            onCreateFirstPage: () => _openCreatePage(),
          )
        else
          ProjectWikiTreePanel(
            tree: tree,
            isExpanded: _controller.isNodeExpanded,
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
          ),
      ],
    );
  }
}
