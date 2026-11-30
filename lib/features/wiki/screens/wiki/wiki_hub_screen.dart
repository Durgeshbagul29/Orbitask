import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/wiki/screens/project_wiki/project_wiki_screen.dart';
import 'package:projectchat/features/wiki/screens/wiki_page_detail/wiki_page_detail_screen.dart';
import 'package:projectchat/features/wiki/screens/wiki_page_edit/widgets/wiki_color_picker_widget.dart';
import '../../../../data/widgets/shimmer_loading.dart';
import '../../controllers/wiki_hub_controller.dart';
import '../../models/wiki_hub_model.dart';
import '../../models/wiki_page_model.dart';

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
      return _buildLoadingState();
    }

    if (_controller.errorMessage != null && _controller.hubData == null) {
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
                    backgroundColor: c.accent, foregroundColor: Colors.white),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try Again'),
                onPressed: () => _controller.fetchHubData(),
              ),
            ],
          ),
        ),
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
              hintText: 'Search documentation & projects...',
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

        // Quick Stats Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                c.accent,
                c.accent.withAlpha(200),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: c.accent.withAlpha(50),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Team Knowledge Base',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Explore architecture specs, user guides, and project wikis.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withAlpha(220),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(40),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withAlpha(60)),
                ),
                child: Column(
                  children: [
                    Text(
                      '${_controller.totalDocuments}',
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Docs',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withAlpha(220),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Pinned Pages Across Projects (if available)
        if (pinned.isNotEmpty && _searchController.text.isEmpty) ...[
          _buildSectionHeader(c, 'Pinned Documents', Icons.push_pin_rounded),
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
                return _buildPinnedCard(c, page);
              },
            ),
          ),
          const SizedBox(height: 20),
        ],

        // Projects Wiki Section
        _buildSectionHeader(
          c,
          'Project Knowledge Trees (${projects.length})',
          Icons.workspaces_outlined,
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
              return _buildProjectWikiCard(c, project);
            },
          ),
        const SizedBox(height: 20),

        // Recent Pages section (if available)
        if (recent.isNotEmpty) ...[
          _buildSectionHeader(c, 'Recently Updated', Icons.update_rounded),
          const SizedBox(height: 10),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recent.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = recent[index];
              return _buildRecentItemTile(c, item);
            },
          ),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(AppColors c, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: c.accent),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildPinnedCard(AppColors c, WikiPageSummary page) {
    final coverColor =
        WikiColorPickerWidget.parseHex(page.coverColor, fallback: c.accent);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WikiPageDetailScreen(
              projectId: page.projectId,
              wikiPageId: page.id,
            ),
          ),
        ).then((_) => _controller.fetchHubData(isRefresh: true));
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border.withAlpha(50)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: coverColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  alignment: Alignment.center,
                  child: Text(page.icon, style: const TextStyle(fontSize: 14)),
                ),
                const Spacer(),
                Icon(Icons.push_pin_rounded, size: 14, color: c.accent),
              ],
            ),
            Text(
              page.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectWikiCard(AppColors c, WikiProjectHubItem project) {
    final projectColor =
        WikiColorPickerWidget.parseHex(project.color, fallback: c.accent);

    return InkWell(
      onTap: () {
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
      },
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
            // Project initial or icon badge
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

            // Name & Description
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

            // Wiki pages badge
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

  Widget _buildRecentItemTile(AppColors c, WikiPageSummary item) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WikiPageDetailScreen(
              projectId: item.projectId,
              wikiPageId: item.id,
            ),
          ),
        ).then((_) => _controller.fetchHubData(isRefresh: true));
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.border.withAlpha(40)),
        ),
        child: Row(
          children: [
            Text(item.icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (item.projectName != null)
                    Text(
                      item.projectName!,
                      style: TextStyle(fontSize: 11, color: c.textMuted),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 18, color: c.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ShimmerBox(
              width: double.infinity, height: 48, borderRadius: 12),
          const SizedBox(height: 16),
          const ShimmerBox(
              width: double.infinity, height: 100, borderRadius: 16),
          const SizedBox(height: 24),
          ...List.generate(
            4,
            (i) => const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: ShimmerBox(
                width: double.infinity,
                height: 64,
                borderRadius: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
