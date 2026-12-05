import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../controllers/wiki_page_detail_controller.dart';
import '../../models/wiki_page_model.dart';
import '../wiki_page_edit/widgets/wiki_color_picker_widget.dart';
import '../wiki_page_edit/wiki_page_edit_screen.dart';
import 'widgets/wiki_detail_cover_app_bar.dart';
import 'widgets/wiki_detail_error_view.dart';
import 'widgets/wiki_detail_loading_view.dart';
import 'widgets/wiki_detail_markdown_body.dart';
import 'widgets/wiki_detail_meta_bar.dart';
import 'widgets/wiki_detail_sub_pages_section.dart';
import 'widgets/wiki_revisions_sheet.dart';
import 'widgets/wiki_toc_bottom_sheet.dart';

/// Single Wiki Page Detail & Markdown Reader (GET /projects/:projectId/wiki/:wikiPageId)
class WikiPageDetailScreen extends StatefulWidget {
  final dynamic projectId;
  final dynamic wikiPageId;

  const WikiPageDetailScreen({
    super.key,
    required this.projectId,
    required this.wikiPageId,
  });

  @override
  State<WikiPageDetailScreen> createState() => _WikiPageDetailScreenState();
}

class _WikiPageDetailScreenState extends State<WikiPageDetailScreen> {
  late final WikiPageDetailController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WikiPageDetailController(
      projectId: widget.projectId,
      wikiPageId: widget.wikiPageId,
    );
    _controller.addListener(_onUpdate);
    _controller.fetchDetails();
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

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  void _openEditScreen(WikiPageDetail page) {
    if (page.isLocked) {
      AppToast.warning('This document is locked. Unlock it to edit.');
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WikiPageEditScreen(
          projectId: widget.projectId,
          existingPage: page,
        ),
      ),
    ).then((updated) {
      if (updated == true) {
        _controller.fetchDetails(isRefresh: true);
      }
    });
  }

  void _openRevisionsSheet() {
    _controller.fetchRevisions();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AnimatedBuilder(
        animation: _controller,
        builder: (ctx, __) => WikiRevisionsSheet(
          revisions: _controller.revisions,
          isLoading: _controller.isLoadingRevisions,
          errorMessage: _controller.revisionsError,
          onRestore: (rev) async {
            try {
              await _controller.restoreRevision(rev.id);
              AppToast.success('Restored to revision #${rev.id}');
            } catch (e) {
              AppToast.error('Failed to restore revision: $e');
            }
          },
        ),
      ),
    );
  }

  void _showTableOfContents(List<WikiTocItem> toc, AppColors c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => WikiTocBottomSheet(toc: toc),
    );
  }

  void _confirmDelete() {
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
        content: const Text(
          'Are you sure you want to delete this document? This action cannot be undone.',
          style: TextStyle(fontSize: 13, height: 1.4),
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
                await _controller.deletePage();
                AppToast.success('Document deleted');
                if (mounted) Navigator.pop(context);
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
    final page = _controller.pageDetail;
    final coverColor = page != null
        ? WikiColorPickerWidget.parseHex(page.coverColor, fallback: c.accent)
        : c.accent;

    return Scaffold(
      backgroundColor: c.pageBg,
      body: _buildBody(c, coverColor, page),
    );
  }

  Widget _buildBody(AppColors c, Color coverColor, WikiPageDetail? page) {
    if (_controller.isLoading && page == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading Document...')),
        body: const WikiDetailLoadingView(),
      );
    }

    if (_controller.errorMessage != null && page == null) {
      return Scaffold(
        appBar: AppBar(),
        body: WikiDetailErrorView(
          message: _controller.errorMessage!,
          onRetry: () => _controller.fetchDetails(),
        ),
      );
    }

    if (page == null) return const SizedBox.shrink();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        WikiDetailCoverAppBar(
          page: page,
          coverColor: coverColor,
          onBack: () => Navigator.pop(context),
          onShowToc: () => _showTableOfContents(page.tableOfContents, c),
          onTogglePin: () async {
            try {
              final isPinned = await _controller.togglePin();
              AppToast.success(
                  isPinned ? 'Document pinned' : 'Document unpinned');
            } catch (e) {
              AppToast.error('Failed to toggle pin: $e');
            }
          },
          onToggleLock: () async {
            try {
              final isLocked = await _controller.toggleLock();
              AppToast.success(
                  isLocked ? 'Document locked' : 'Document unlocked');
            } catch (e) {
              AppToast.error('Failed to toggle lock: $e');
            }
          },
          onOpenRevisions: _openRevisionsSheet,
          onEdit: () => _openEditScreen(page),
          onDelete: _confirmDelete,
        ),

        SliverToBoxAdapter(
          child: Transform.translate(
            offset: const Offset(0, -28),
            child: Container(
              decoration: BoxDecoration(
                color: c.pageBg,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon avatar
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: coverColor.withAlpha(30),
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: coverColor.withAlpha(80), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: coverColor.withAlpha(40),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child:
                        Text(page.icon, style: const TextStyle(fontSize: 30)),
                  ),
                  const SizedBox(height: 16),

                  // Title
                  Text(
                    page.title,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Metadata bar
                  WikiDetailMetaBar(
                    page: page,
                    coverColor: coverColor,
                    formatDate: _formatDate,
                  ),
                  const SizedBox(height: 20),
                  const Divider(height: 1),
                  const SizedBox(height: 20),

                  // Markdown body
                  WikiDetailMarkdownBody(body: page.body),

                  // Sub-pages section
                  if (page.children.isNotEmpty)
                    WikiDetailSubPagesSection(
                      children: page.children,
                      projectId: widget.projectId,
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
