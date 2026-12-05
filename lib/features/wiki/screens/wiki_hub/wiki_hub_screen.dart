import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../controllers/wiki_hub_controller.dart';
import '../../models/wiki_hub_model.dart';
import '../project_wiki/project_wiki_screen.dart';
import '../wiki_page_detail/wiki_page_detail_screen.dart';
import 'widgets/wiki_hub_error_view.dart';
import 'widgets/wiki_hub_loading_view.dart';
import 'widgets/wiki_hub_pinned_card.dart';
import 'widgets/wiki_hub_project_card.dart';
import 'widgets/wiki_hub_recent_item_tile.dart';
import 'widgets/wiki_hub_search_bar.dart';
import 'widgets/wiki_hub_section_header.dart';
import 'widgets/wiki_hub_stats_banner.dart';

/// Global Knowledge Base & Wiki Hub Screen (GET /wiki)
class WikiHubScreen extends StatefulWidget {
  const WikiHubScreen({super.key});

  @override
  State<WikiHubScreen> createState() => _WikiHubScreenState();
}

class _WikiHubScreenState extends State<WikiHubScreen> {
  final WikiHubController _controller = WikiHubController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onUpdate);
    _controller.fetchHubData();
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

  void _openWikiPage(int projectId, int wikiPageId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WikiPageDetailScreen(
          projectId: projectId,
          wikiPageId: wikiPageId,
        ),
      ),
    ).then((_) => _controller.fetchHubData(isRefresh: true));
  }

  void _openProjectWiki(WikiProjectHubItem project) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProjectWikiScreen(
          projectId: project.id,
          projectName: project.name,
          projectColor: project.color,
        ),
      ),
    ).then((_) => _controller.fetchHubData(isRefresh: true));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_stories_rounded, size: 22),
            SizedBox(width: 8),
            Text(
              'Knowledge & Wiki',
              style: TextStyle(
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _controller.fetchHubData(isRefresh: true),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: c.accent,
        onRefresh: () => _controller.fetchHubData(isRefresh: true),
        child: _buildBody(c),
      ),
    );
  }

  Widget _buildBody(AppColors c) {
    if (_controller.isLoading && _controller.hubData == null) {
      return const WikiHubLoadingView();
    }

    if (_controller.errorMessage != null && _controller.hubData == null) {
      return WikiHubErrorView(
        message: _controller.errorMessage!,
        onRetry: () => _controller.fetchHubData(),
      );
    }

    final projects = _controller.filteredProjects;
    final pinned = _controller.pinnedPages;
    final recent = _controller.filteredRecentPages;

    return ListView(
      physics:
          const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        WikiHubSearchBar(
          controller: _searchController,
          onChanged: _controller.setSearchQuery,
          onClear: () {
            _searchController.clear();
            _controller.setSearchQuery('');
          },
        ),
        const SizedBox(height: 16),
        WikiHubStatsBanner(totalDocuments: _controller.totalDocuments),
        const SizedBox(height: 20),
        if (pinned.isNotEmpty && _searchController.text.isEmpty) ...[
          const WikiHubSectionHeader(
            title: 'Pinned Documents',
            icon: Icons.push_pin_rounded,
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: pinned.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final page = pinned[index];
                return WikiHubPinnedCard(
                  page: page,
                  onTap: () => _openWikiPage(page.projectId, page.id),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
        WikiHubSectionHeader(
          title: 'Project Knowledge Trees (${projects.length})',
          icon: Icons.workspaces_outlined,
        ),
        const SizedBox(height: 10),
        if (projects.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Column(
              children: [
                Icon(Icons.search_off_rounded, size: 36, color: c.textMuted),
                const SizedBox(height: 8),
                Text(
                  'No matching projects found',
                  style: TextStyle(fontSize: 13, color: c.textMuted),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: projects.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final project = projects[index];
              return WikiHubProjectCard(
                project: project,
                onTap: () => _openProjectWiki(project),
              );
            },
          ),
        const SizedBox(height: 20),
        if (recent.isNotEmpty) ...[
          const WikiHubSectionHeader(
            title: 'Recently Updated',
            icon: Icons.update_rounded,
          ),
          const SizedBox(height: 10),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recent.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = recent[index];
              return WikiHubRecentItemTile(
                item: item,
                onTap: () => _openWikiPage(item.projectId, item.id),
              );
            },
          ),
        ],
      ],
    );
  }
}
