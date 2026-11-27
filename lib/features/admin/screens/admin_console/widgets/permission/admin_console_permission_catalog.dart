import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/features/admin/controllers/permission_catalog_controller.dart';
import '../admin_console_header.dart';
import '../admin_console_stats_card.dart';
import 'admin_console_permission_category.dart';
import '../admin_console_loading.dart';
import '../admin_console_empty_state.dart';

/// Permission Catalog tab content component
class AdminConsolePermissionCatalog extends StatefulWidget {
  const AdminConsolePermissionCatalog({super.key});

  @override
  State<AdminConsolePermissionCatalog> createState() =>
      _AdminConsolePermissionCatalogState();
}

class _AdminConsolePermissionCatalogState
    extends State<AdminConsolePermissionCatalog> {
  final PermissionCatalogController _controller =
      PermissionCatalogController.instance;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = _controller.searchQuery;
    // Initial fetch if data not yet loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.hasData && !_controller.isLoading) {
        _controller.fetchPermissions();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _controller.setSearchQuery(val);
  }

  void _clearSearch() {
    _searchCtrl.clear();
    _controller.setSearchQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isLoading && !_controller.isRefreshing) {
          return Column(
            children: [
              AdminConsoleHeader(
                title: 'Permission Catalog',
                subtitle:
                    'Explore and manage the permission definitions available across your workspace.',
                countBadge: _controller.totalPermissions > 0
                    ? _controller.totalPermissions
                    : null,
                badgeLabel: 'Permissions',
              ),
              const Expanded(
                child: AdminConsoleLoading(showStats: true, categoryCount: 4),
              ),
            ],
          );
        }

        if (_controller.hasError && !_controller.hasData) {
          return Column(
            children: [
              const AdminConsoleHeader(
                title: 'Permission Catalog',
                subtitle:
                    'Explore and manage the permission definitions available across your workspace.',
              ),
              Expanded(
                child: AdminConsoleEmptyState.error(
                  message: _controller.errorMessage ??
                      'An unexpected error occurred while loading permissions.',
                  onRetry: () => _controller.fetchPermissions(),
                ),
              ),
            ],
          );
        }

        if (!_controller.hasData) {
          return Column(
            children: [
              const AdminConsoleHeader(
                title: 'Permission Catalog',
                subtitle:
                    'Explore and manage the permission definitions available across your workspace.',
              ),
              Expanded(
                child: AdminConsoleEmptyState.noPermissions(
                  onRefresh: () => _controller.fetchPermissions(),
                ),
              ),
            ],
          );
        }

        final filteredGrouped = _controller.filteredPermissionsByCategory;
        final hasResults = filteredGrouped.isNotEmpty;

        return RefreshIndicator(
          onRefresh: () => _controller.fetchPermissions(isRefresh: true),
          color: c.accent,
          backgroundColor: c.surface,
          child: ListView(
            padding: EdgeInsets.zero,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              // Page Header
              AdminConsoleHeader(
                title: 'Permission Catalog',
                subtitle:
                    'Explore and manage the permission definitions available across your workspace.',
                countBadge: _controller.totalPermissions,
                badgeLabel: 'Permissions',
                trailing: IconButton(
                  tooltip: 'Refresh Permissions',
                  icon: Icon(Icons.refresh_rounded, color: c.accent, size: 20),
                  onPressed: () =>
                      _controller.fetchPermissions(isRefresh: true),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Statistics Cards Grid
                    _buildStatsGrid(context),

                    const SizedBox(height: 16),

                    // Search & Filters Card
                    _buildSearchAndFilters(context),

                    const SizedBox(height: 16),

                    // Header for Categories with Expand/Collapse All
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Categories & Permissions (${_controller.filteredPermissions.length})',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        if (hasResults)
                          Row(
                            children: [
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () =>
                                    _controller.expandAllCategories(),
                                icon: const Icon(Icons.unfold_more_rounded,
                                    size: 15),
                                label: const Text('Expand All',
                                    style: TextStyle(fontSize: 11)),
                              ),
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () =>
                                    _controller.collapseAllCategories(),
                                icon: const Icon(Icons.unfold_less_rounded,
                                    size: 15),
                                label: const Text('Collapse All',
                                    style: TextStyle(fontSize: 11)),
                              ),
                            ],
                          ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Categories List or Empty Filter Results
                    if (!hasResults)
                      AdminConsoleEmptyState.noResults(
                        onClearFilters: () {
                          _searchCtrl.clear();
                          _controller.clearFilters();
                        },
                      )
                    else
                      for (final entry in filteredGrouped.entries)
                        AdminConsolePermissionCategory(
                          category: entry.key,
                          permissions: entry.value,
                          isExpanded: _controller.isCategoryExpanded(entry.key),
                          onToggle: () =>
                              _controller.toggleCategoryExpanded(entry.key),
                        ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 550;

        if (isWide) {
          return Row(
            children: [
              Expanded(
                child: AdminConsoleStatsCard(
                  title: 'Total Permissions',
                  value: '${_controller.totalPermissions}',
                  icon: Icons.vpn_key_rounded,
                  color: const Color(0xFF6366F1), // Indigo
                  subtitle: 'in system',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AdminConsoleStatsCard(
                  title: 'Total Categories',
                  value: '${_controller.totalCategories}',
                  icon: Icons.category_rounded,
                  color: const Color(0xFF0EA5E9), // Sky blue
                  subtitle: 'modules',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AdminConsoleStatsCard(
                  title: 'System Scope',
                  value: '${_controller.systemScopeCount}',
                  icon: Icons.settings_suggest_rounded,
                  color: const Color(0xFF8B5CF6), // Purple
                  subtitle: 'system-only',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AdminConsoleStatsCard(
                  title: 'Project Scope',
                  value: '${_controller.projectScopeCount}',
                  icon: Icons.folder_shared_rounded,
                  color: const Color(0xFF10B981), // Emerald
                  subtitle: 'project-only',
                ),
              ),
            ],
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: AdminConsoleStatsCard(
                    title: 'Total Permissions',
                    value: '${_controller.totalPermissions}',
                    icon: Icons.vpn_key_rounded,
                    color: const Color(0xFF6366F1),
                    subtitle: 'in catalog',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AdminConsoleStatsCard(
                    title: 'Total Categories',
                    value: '${_controller.totalCategories}',
                    icon: Icons.category_rounded,
                    color: const Color(0xFF0EA5E9),
                    subtitle: 'categories',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AdminConsoleStatsCard(
                    title: 'System Scope',
                    value: '${_controller.systemScopeCount}',
                    icon: Icons.settings_suggest_rounded,
                    color: const Color(0xFF8B5CF6),
                    subtitle: 'system-only',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AdminConsoleStatsCard(
                    title: 'Project Scope',
                    value: '${_controller.projectScopeCount}',
                    icon: Icons.folder_shared_rounded,
                    color: const Color(0xFF10B981),
                    subtitle: 'project-only',
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchAndFilters(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          TextField(
            controller: _searchCtrl,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search by name, key (e.g. chat.send), description...',
              hintStyle: TextStyle(fontSize: 12.5, color: c.textMuted),
              prefixIcon: Icon(Icons.search_rounded, size: 20, color: c.textMuted),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: _clearSearch,
                    )
                  : null,
              filled: true,
              fillColor: c.pageBg,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: c.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: c.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: c.accent, width: 1.5),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Scope Filters
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Scope:',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(
                        label: 'All Scopes',
                        isSelected: _controller.selectedScope == 'all',
                        onSelected: () => _controller.setSelectedScope('all'),
                      ),
                      const SizedBox(width: 6),
                      _buildFilterChip(
                        label: 'System',
                        isSelected: _controller.selectedScope == 'system',
                        onSelected: () =>
                            _controller.setSelectedScope('system'),
                      ),
                      const SizedBox(width: 6),
                      _buildFilterChip(
                        label: 'Project',
                        isSelected: _controller.selectedScope == 'project',
                        onSelected: () =>
                            _controller.setSelectedScope('project'),
                      ),
                      const SizedBox(width: 6),
                      _buildFilterChip(
                        label: 'Both',
                        isSelected: _controller.selectedScope == 'both',
                        onSelected: () => _controller.setSelectedScope('both'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Dynamic Category Filters
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Category:',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(
                        label: 'All Categories',
                        isSelected: _controller.selectedCategory == 'all',
                        onSelected: () =>
                            _controller.setSelectedCategory('all'),
                      ),
                      for (final cat in _controller.availableCategories) ...[
                        const SizedBox(width: 6),
                        _buildFilterChip(
                          label: AdminConsolePermissionCategory.getCategoryTitle(
                              cat),
                          isSelected: _controller.selectedCategory == cat,
                          onSelected: () =>
                              _controller.setSelectedCategory(cat),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          if (_controller.hasActiveFilters) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  visualDensity: VisualDensity.compact,
                  foregroundColor: c.danger,
                ),
                onPressed: () {
                  _searchCtrl.clear();
                  _controller.clearFilters();
                },
                icon: const Icon(Icons.filter_alt_off_rounded, size: 15),
                label: const Text(
                  'Clear Filters',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onSelected,
  }) {
    final c = context.colors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected ? c.accent : c.pageBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? c.accent : c.border,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? Colors.white : c.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
