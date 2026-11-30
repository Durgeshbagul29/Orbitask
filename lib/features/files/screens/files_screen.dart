import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/files/controllers/files_controller.dart';
import 'package:projectchat/features/files/models/project_file_model.dart';
import 'package:projectchat/features/files/screens/widgets/file_card_grid.dart';
import 'package:projectchat/features/files/screens/widgets/file_card_list.dart';
import 'package:projectchat/features/files/screens/widgets/file_empty_state.dart';
import 'package:projectchat/features/files/screens/widgets/file_shimmer_loader.dart';
import 'package:projectchat/features/files/screens/widgets/file_upload_dialog.dart';

/// Professional Project Files Screen matching the Task Details design language.
/// Fetches live files from: GET {{baseUrl}}/files?project_id={{projectId}}
class FilesScreen extends StatefulWidget {
  final dynamic initialProjectId;

  const FilesScreen({
    super.key,
    this.initialProjectId,
  });

  @override
  State<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends State<FilesScreen> {
  late final FilesController _controller;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;

  static const List<Map<String, dynamic>> _categories = [
    {'key': 'all', 'label': 'All Files', 'icon': Icons.folder_rounded},
    {
      'key': 'document',
      'label': 'Documents',
      'icon': Icons.description_rounded
    },
    {'key': 'image', 'label': 'Images', 'icon': Icons.image_rounded},
    {'key': 'audio', 'label': 'Audio', 'icon': Icons.graphic_eq_rounded},
    {'key': 'video', 'label': 'Videos', 'icon': Icons.videocam_rounded},
    {'key': 'archive', 'label': 'Archives', 'icon': Icons.folder_zip_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _controller = FilesController(
      initialProjectId: widget.initialProjectId,
    );
    _controller.addListener(_onControllerChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.initialize();
      }
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _startSearch() {
    setState(() => _isSearching = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  void _stopSearch() {
    _searchController.clear();
    _controller.setSearchQuery('');
    _searchFocusNode.unfocus();
    setState(() => _isSearching = false);
  }

  Future<void> _openUploadDialog() async {
    final uploaded = await FileUploadDialog.show(
      context,
      controller: _controller,
      initialProjectId: _controller.selectedProjectId,
    );
    if (uploaded == true && mounted) {
      _controller.fetchFiles(isRefresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final filtered = _controller.filteredFiles;
    final totalCount = _controller.allFiles.length;

    return PopScope(
      canPop: !_isSearching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isSearching) {
          _stopSearch();
        }
      },
      child: Scaffold(
        backgroundColor: c.pageBg,
        appBar: _buildAppBar(c, totalCount),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openUploadDialog,
          icon: const Icon(Icons.upload_file_rounded, size: 20),
          label: const Text(
            'Upload File',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
          ),
          backgroundColor: c.accent,
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Projects Filter Bar
            _buildProjectFilterBar(c),

            // 2. Category Filter Chips Bar
            _buildCategoryFilterBar(c),

            // 3. Count & Sort Bar
            _buildSubHeaderBar(c, filtered.length),

            // 4. Main Content: Shimmer / Error / Empty / Grid / List
            Expanded(
              child: _buildBody(c, filtered),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(AppColors c, int totalCount) {
    if (_isSearching) {
      return AppBar(
        backgroundColor: c.surface,
        elevation: 0,
        leadingWidth: 42,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          tooltip: 'Back',
          splashRadius: 20,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          onPressed: _stopSearch,
        ),
        title: Container(
          height: 40,
          margin: const EdgeInsets.only(left: 4, right: 8),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: c.border,
              width: 1,
            ),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            textAlignVertical: TextAlignVertical.center,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: 'Search files, projects, or uploaders...',
              hintStyle: TextStyle(
                color: c.textMuted,
                fontSize: 13.5,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 19,
                color: c.textMuted,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      color: c.textMuted,
                      splashRadius: 18,
                      onPressed: () {
                        _searchController.clear();
                        _controller.setSearchQuery('');
                      },
                    )
                  : null,
            ),
            onChanged: (val) => _controller.setSearchQuery(val),
          ),
        ),
        actions: const [SizedBox(width: 8)],
      );
    }

    return AppBar(
      backgroundColor: c.surface,
      elevation: 0,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Flexible(
            child: Text(
              'Project Files',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ),
          if (totalCount > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: c.accent.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$totalCount',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: c.accent,
                ),
              ),
            ),
          ],
        ],
      ),
      actions: [
        // Search icon
        IconButton(
          icon: const Icon(Icons.search_rounded),
          tooltip: 'Search files',
          onPressed: _startSearch,
        ),

        // Grid / List toggle
        IconButton(
          icon: Icon(
            _controller.isGridView
                ? Icons.view_list_rounded
                : Icons.grid_view_rounded,
            size: 22,
          ),
          tooltip: _controller.isGridView ? 'List view' : 'Grid view',
          onPressed: () => _controller.toggleViewMode(),
        ),

        // Sort popup menu
        PopupMenuButton<String>(
          icon: const Icon(Icons.sort_rounded),
          tooltip: 'Sort by',
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: c.border),
          ),
          onSelected: (val) => _controller.setSortBy(val),
          itemBuilder: (ctx) => [
            _buildSortMenuItem(
                ctx, c, 'newest', 'Newest First', Icons.access_time_rounded),
            _buildSortMenuItem(
                ctx, c, 'oldest', 'Oldest First', Icons.history_rounded),
            _buildSortMenuItem(
                ctx, c, 'name', 'Name (A-Z)', Icons.sort_by_alpha_rounded),
            _buildSortMenuItem(
                ctx, c, 'size', 'Size (Largest)', Icons.data_usage_rounded),
          ],
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  PopupMenuItem<String> _buildSortMenuItem(
    BuildContext context,
    AppColors c,
    String value,
    String title,
    IconData icon,
  ) {
    final isSelected = _controller.sortBy == value;
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: isSelected ? c.accent : c.textMuted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: isSelected ? c.accent : c.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13.5,
              ),
            ),
          ),
          if (isSelected) Icon(Icons.check_rounded, size: 18, color: c.accent),
        ],
      ),
    );
  }

  /// Horizontal scrollable Project Filter chips
  Widget _buildProjectFilterBar(AppColors c) {
    final projects = _controller.projects;
    final isAll = _controller.selectedProjectId == null ||
        _controller.selectedProjectId.toString().toLowerCase() == 'all';

    return Container(
      color: c.surface,
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: SizedBox(
        height: 38,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            // "All Projects" Chip
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                avatar: Icon(
                  Icons.workspaces_outlined,
                  size: 16,
                  color: isAll ? Colors.white : c.textPrimary,
                ),
                label: const Text('All Projects'),
                selected: isAll,
                selectedColor: c.accent,
                checkmarkColor: Colors.white,
                backgroundColor: c.pageBg,
                side: BorderSide(
                  color: isAll ? c.accent : c.border.withAlpha(80),
                ),
                labelStyle: TextStyle(
                  color: isAll ? Colors.white : c.textPrimary,
                  fontWeight: isAll ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 12,
                ),
                onSelected: (_) => _controller.selectProject('all'),
              ),
            ),

            // Dynamic Projects from API
            ...projects.map((p) {
              final isSelected =
                  _controller.selectedProjectId?.toString() == p.id.toString();
              final projectColor = p.color;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  avatar: CircleAvatar(
                    radius: 7,
                    backgroundColor: isSelected ? Colors.white : projectColor,
                  ),
                  label: Text(p.name),
                  selected: isSelected,
                  selectedColor: c.accent,
                  checkmarkColor: Colors.white,
                  backgroundColor: c.pageBg,
                  side: BorderSide(
                    color: isSelected ? c.accent : c.border.withAlpha(80),
                  ),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : c.textPrimary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 12,
                  ),
                  onSelected: (_) => _controller.selectProject(p.id),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /// Horizontal scrollable Category Chips bar with count badges
  Widget _buildCategoryFilterBar(AppColors c) {
    return Container(
      color: c.surface,
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: _categories.map((cat) {
            final key = cat['key'] as String;
            final label = cat['label'] as String;
            final icon = cat['icon'] as IconData;
            final isSelected = _controller.selectedCategory == key;
            final count = _controller.countForCategory(key);

            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                avatar: Icon(
                  icon,
                  size: 14,
                  color: isSelected ? c.accent : c.textMuted,
                ),
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label),
                    if (count > 0) ...[
                      const SizedBox(width: 4),
                      Text(
                        '($count)',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? c.accent : c.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
                selected: isSelected,
                selectedColor: c.accent.withAlpha(25),
                backgroundColor: c.pageBg,
                side: BorderSide(
                  color: isSelected ? c.accent : c.border.withAlpha(70),
                  width: isSelected ? 1.2 : 0.8,
                ),
                labelStyle: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? c.accent : c.textPrimary,
                ),
                onSelected: (_) => _controller.selectCategory(key),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  /// Sub-header showing active filtered count and sort label
  Widget _buildSubHeaderBar(AppColors c, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$count file${count == 1 ? '' : 's'} found',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.textMuted,
            ),
          ),
          Text(
            'Sorted by: ${_getSortLabel(_controller.sortBy)}',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: c.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  String _getSortLabel(String sort) {
    switch (sort) {
      case 'oldest':
        return 'Oldest';
      case 'name':
        return 'Name (A-Z)';
      case 'size':
        return 'Size';
      case 'newest':
      default:
        return 'Newest';
    }
  }

  /// Main body containing states: Loading, Error, Empty, or Files
  Widget _buildBody(AppColors c, List<ProjectFileModel> files) {
    if (_controller.isLoading) {
      return FileShimmerLoader(isGrid: _controller.isGridView);
    }

    if (_controller.errorMessage != null) {
      return Center(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_rounded, size: 52, color: c.danger),
              const SizedBox(height: 14),
              Text(
                'Failed to load files',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _controller.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textMuted),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () => _controller.fetchFiles(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (files.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _controller.fetchFiles(isRefresh: true),
        color: c.accent,
        backgroundColor: c.surface,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: FileEmptyState(
              icon: _searchController.text.isNotEmpty
                  ? Icons.search_off_rounded
                  : Icons.folder_open_rounded,
              title: _searchController.text.isNotEmpty
                  ? 'No matching files'
                  : 'No files found',
              message: _searchController.text.isNotEmpty
                  ? 'No files matched "${_searchController.text}". Try another query or clear filters.'
                  : 'No files have been uploaded yet for this project.',
              actionLabel: _searchController.text.isNotEmpty
                  ? 'Clear Search'
                  : 'Upload File',
              onAction: _searchController.text.isNotEmpty
                  ? _stopSearch
                  : _openUploadDialog,
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _controller.fetchFiles(isRefresh: true),
      color: c.accent,
      backgroundColor: c.surface,
      child: _controller.isGridView
          ? GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.84,
              ),
              itemCount: files.length,
              itemBuilder: (context, i) => FileCardGrid(
                file: files[i],
                controller: _controller,
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
              itemCount: files.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) => FileCardList(
                file: files[i],
                controller: _controller,
              ),
            ),
    );
  }
}
