import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../../../data/widgets/shimmer_loading.dart';
import '../../controllers/wiki_page_detail_controller.dart';
import '../../models/wiki_page_model.dart';
import '../wiki_page_edit/widgets/wiki_color_picker_widget.dart';
import 'widgets/wiki_revisions_sheet.dart';
import '../wiki_page_edit/wiki_page_edit_screen.dart';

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
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.format_list_bulleted_rounded, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Table of Contents',
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...toc.map((item) {
                return Padding(
                  padding: EdgeInsets.only(
                    left: ((item.level - 1) * 16.0).clamp(0, 48),
                    top: 6,
                    bottom: 6,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_right_rounded,
                          size: 18, color: c.accent),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 13,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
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
        body: _buildLoadingState(),
      );
    }

    if (_controller.errorMessage != null && page == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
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
                      backgroundColor: c.accent, foregroundColor: Colors.white),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Try Again'),
                  onPressed: () => _controller.fetchDetails(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (page == null) return const SizedBox.shrink();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // App Bar with Cover Banner & Actions
        SliverAppBar(
          expandedHeight: 180.0,
          pinned: true,
          backgroundColor: coverColor,
          elevation: 0,
          leading: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(80),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_rounded,
                  color: Colors.white, size: 18),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            // TOC button
            if (page.tableOfContents.isNotEmpty)
              IconButton(
                tooltip: 'Table of Contents',
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(80),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.format_list_bulleted_rounded,
                      color: Colors.white, size: 18),
                ),
                onPressed: () => _showTableOfContents(page.tableOfContents, c),
              ),

            // Pin Toggle Action
            IconButton(
              tooltip: page.isPinned ? 'Unpin' : 'Pin',
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(80),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  page.isPinned
                      ? Icons.push_pin_rounded
                      : Icons.push_pin_outlined,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              onPressed: () async {
                try {
                  final isPinned = await _controller.togglePin();
                  AppToast.success(
                      isPinned ? 'Document pinned' : 'Document unpinned');
                } catch (e) {
                  AppToast.error('Failed to toggle pin: $e');
                }
              },
            ),

            // Lock Toggle Action
            IconButton(
              tooltip: page.isLocked ? 'Unlock' : 'Lock',
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(80),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  page.isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              onPressed: () async {
                try {
                  final isLocked = await _controller.toggleLock();
                  AppToast.success(
                      isLocked ? 'Document locked' : 'Document unlocked');
                } catch (e) {
                  AppToast.error('Failed to toggle lock: $e');
                }
              },
            ),

            // Revision History Button
            IconButton(
              tooltip: 'Revisions',
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(80),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.history_rounded,
                    color: Colors.white, size: 18),
              ),
              onPressed: _openRevisionsSheet,
            ),

            // Edit Document Button
            IconButton(
              tooltip: 'Edit Document',
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(80),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.edit_rounded,
                    color: Colors.white, size: 18),
              ),
              onPressed: () => _openEditScreen(page),
            ),

            // 3-dot More (Delete)
            PopupMenuButton<String>(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(80),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.more_vert_rounded,
                    color: Colors.white, size: 18),
              ),
              color: c.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onSelected: (val) {
                if (val == 'delete') _confirmDelete();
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
                  colors: [
                    coverColor,
                    coverColor.withAlpha(200),
                  ],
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
        ),

        // Document Content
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
                      border: Border.all(
                          color: coverColor.withAlpha(80), width: 1.5),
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
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      // Author
                      if (page.updatedBy != null || page.createdBy != null) ...[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: coverColor,
                              child: Text(
                                (page.updatedBy?.initials ??
                                    page.createdBy?.initials ??
                                    'U'),
                                style: const TextStyle(
                                    fontSize: 9,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              page.updatedBy?.name ??
                                  page.createdBy?.name ??
                                  'Admin',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],

                      // Reading time
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.schedule_rounded,
                              size: 14, color: c.textMuted),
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
                          Icon(Icons.calendar_today_rounded,
                              size: 13, color: c.textMuted),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(page.updatedAt ?? page.createdAt),
                            style: TextStyle(fontSize: 12, color: c.textMuted),
                          ),
                        ],
                      ),

                      // Status Pills
                      if (page.isPinned)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: c.accentSoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.push_pin_rounded,
                                  size: 12, color: c.accent),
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

                      if (page.isLocked)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: c.secondary.withAlpha(25),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock_rounded,
                                  size: 12, color: c.secondary),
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
                  ),
                  const SizedBox(height: 20),
                  const Divider(height: 1),
                  const SizedBox(height: 20),

                  // Markdown Body Viewer
                  MarkdownBody(
                    data: page.body.isNotEmpty
                        ? page.body
                        : '_No content written for this document yet._',
                    selectable: true,
                    styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                        .copyWith(
                      h1: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        height: 1.5,
                      ),
                      h2: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        height: 1.5,
                      ),
                      h3: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                      p: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 15,
                        height: 1.6,
                        color: c.textPrimary,
                      ),
                      code: TextStyle(
                        backgroundColor: c.surface,
                        fontFamily: 'monospace',
                        fontSize: 13,
                        color: c.accent,
                      ),
                      codeblockDecoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: c.border.withAlpha(60)),
                      ),
                      blockquoteDecoration: BoxDecoration(
                        color: c.accentSoft.withAlpha(30),
                        borderRadius: BorderRadius.circular(6),
                        border:
                            Border(left: BorderSide(color: c.accent, width: 3)),
                      ),
                      listBullet: TextStyle(color: c.accent, fontSize: 15),
                    ),
                  ),

                  // Sub-documents section if available
                  if (page.children.isNotEmpty) ...[
                    const SizedBox(height: 36),
                    const Divider(height: 1),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Icon(Icons.folder_open_rounded,
                            size: 18, color: c.accent),
                        const SizedBox(width: 8),
                        Text(
                          'Sub-pages (${page.children.length})',
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...page.children.map((child) {
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => WikiPageDetailScreen(
                                projectId: widget.projectId,
                                wikiPageId: child.id,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: c.border.withAlpha(40)),
                          ),
                          child: Row(
                            children: [
                              Text(child.icon,
                                  style: const TextStyle(fontSize: 16)),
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
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const ShimmerBox(width: 60, height: 60, borderRadius: 16),
          const SizedBox(height: 20),
          const ShimmerBox(width: double.infinity, height: 28, borderRadius: 6),
          const SizedBox(height: 8),
          const ShimmerBox(width: 200, height: 20, borderRadius: 6),
          const SizedBox(height: 24),
          ...List.generate(
            4,
            (i) => const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: ShimmerBox(
                  width: double.infinity, height: 50, borderRadius: 8),
            ),
          ),
        ],
      ),
    );
  }
}
