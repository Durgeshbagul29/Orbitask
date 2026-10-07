import 'package:flutter/material.dart';
import 'package:sarachat/core/error/app_exception.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/app/app.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/shared/widgets/avatar.dart';
import 'package:sarachat/shared/widgets/shimmer_loading.dart';
import 'package:sarachat/features/issues/models/issue_model.dart';
import 'package:sarachat/features/issues/controllers/issue_controller.dart';
import 'package:sarachat/features/issues/screens/issue_details_screen.dart';
import 'package:sarachat/features/issues/screens/report_issue_screen.dart';
import 'package:sarachat/features/projects/controllers/project_controller.dart';
import 'package:sarachat/features/projects/models/project_model.dart';

class IssuesScreen extends StatefulWidget {
  const IssuesScreen({super.key});

  /// Allows external navigation (e.g. RootShell bottom nav) to close active search
  static VoidCallback? closeActiveSearch;

  /// Allows external navigation (e.g. RootShell bottom nav) to reset bulk selection
  static VoidCallback? resetSelection;

  @override
  State<IssuesScreen> createState() => _IssuesScreenState();
}

class _IssuesScreenState extends State<IssuesScreen> with RouteAware {
  final IssueController _controller = IssueController.instance;
  final ProjectController _projectController = ProjectController.instance;

  // Search State matching tasks_screen.dart
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    IssuesScreen.closeActiveSearch = _stopSearch;
    IssuesScreen.resetSelection = () => _controller.exitSelectionMode();
    _controller.addListener(_onControllerUpdate);
    _projectController.addListener(_onControllerUpdate);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.issues.isEmpty && !_controller.isLoading) {
        _controller.fetchIssues();
      }
      if (_projectController.projects.isEmpty &&
          !_projectController.isLoading) {
        _projectController.fetchProjects();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute != null) {
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void didPushNext() {
    // Automatically close active search and reset selection when navigating to another screen
    _stopSearch();
    _controller.exitSelectionMode();
    super.didPushNext();
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    if (IssuesScreen.closeActiveSearch == _stopSearch) {
      IssuesScreen.closeActiveSearch = null;
    }
    IssuesScreen.resetSelection = null;
    _controller.exitSelectionMode();
    _controller.removeListener(_onControllerUpdate);
    _projectController.removeListener(_onControllerUpdate);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _startSearch() {
    setState(() => _isSearching = true);
    _searchFocusNode.requestFocus();
  }

  void _stopSearch() {
    if (!_isSearching && _searchController.text.isEmpty) return;
    _searchFocusNode.unfocus();
    _searchController.clear();
    _controller.clearSearch();
    setState(() => _isSearching = false);
  }

  void _openReportIssueScreen() {
    _stopSearch();
    _controller.exitSelectionMode();
    Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ReportIssueScreen(
          initialProjectId: _controller.selectedProjectId,
        ),
      ),
    ).then((val) {
      if (val == true && mounted) {
        _controller.fetchIssues(isRefresh: true);
      }
    });
  }

  /// Filter Bottom Sheet keeping ONLY: Quick Filter (critical, mine, triage, resolved), Project ID, and Sort By (Ascending/Descending)
  void _openFilterBottomSheet() {
    _controller.exitSelectionMode();
    dynamic tempProjectId = _controller.selectedProjectId;
    String tempQuickFilter = _controller.selectedQuickFilter;
    String tempSortOrder = _controller.sortOrder;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final c = context.colors;
          final projects = _projectController.projects;

          return Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag Handle & Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                    child: Column(
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4.5,
                            decoration: BoxDecoration(
                              color: c.border,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.tune_rounded,
                                    color: c.accent, size: 22),
                                const SizedBox(width: 8),
                                const Text(
                                  'Filter & Sort Issues',
                                  style: TextStyle(
                                    fontFamily: 'Sora',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: () {
                                setModalState(() {
                                  tempProjectId = null;
                                  tempQuickFilter = '';
                                  tempSortOrder = 'desc';
                                });
                              },
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // Filter Content
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Quick Filters: critical, mine, triage, resolved
                          _buildFilterSectionTitle(
                              'Quick Filter', Icons.bolt_rounded, c),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildChoiceChip(
                                label: 'All Issues',
                                isSelected: tempQuickFilter.isEmpty,
                                c: c,
                                onSelected: () =>
                                    setModalState(() => tempQuickFilter = ''),
                              ),
                              _buildChoiceChip(
                                label: 'Critical',
                                isSelected: tempQuickFilter == 'critical',
                                c: c,
                                chipColor: const Color(0xFFEF4444),
                                onSelected: () => setModalState(
                                    () => tempQuickFilter = 'critical'),
                              ),
                              _buildChoiceChip(
                                label: 'Assigned to Me',
                                isSelected: tempQuickFilter == 'mine',
                                c: c,
                                chipColor: const Color(0xFF6366F1),
                                onSelected: () => setModalState(
                                    () => tempQuickFilter = 'mine'),
                              ),
                              _buildChoiceChip(
                                label: 'Triage',
                                isSelected: tempQuickFilter == 'triage',
                                c: c,
                                chipColor: const Color(0xFF8B5CF6),
                                onSelected: () => setModalState(
                                    () => tempQuickFilter = 'triage'),
                              ),
                              _buildChoiceChip(
                                label: 'Resolved',
                                isSelected: tempQuickFilter == 'resolved',
                                c: c,
                                chipColor: const Color(0xFF10B981),
                                onSelected: () => setModalState(
                                    () => tempQuickFilter = 'resolved'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // 2. Project Filter
                          _buildFilterSectionTitle(
                              'Project', Icons.folder_outlined, c),
                          DropdownButtonFormField<dynamic>(
                            initialValue: tempProjectId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: c.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: c.border),
                              ),
                            ),
                            items: [
                              const DropdownMenuItem<dynamic>(
                                value: null,
                                child: Text('All Projects',
                                    style: TextStyle(fontSize: 13.5)),
                              ),
                              ...projects.map((p) => DropdownMenuItem<dynamic>(
                                    value: p.id,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 9,
                                          height: 9,
                                          decoration: BoxDecoration(
                                            color: p.color,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            p.name,
                                            style:
                                                const TextStyle(fontSize: 13.5),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                            ],
                            onChanged: (val) =>
                                setModalState(() => tempProjectId = val),
                          ),
                          const SizedBox(height: 20),

                          // 3. Sort Order: Ascending / Descending
                          _buildFilterSectionTitle(
                              'Sort By', Icons.sort_rounded, c),
                          Row(
                            children: [
                              Expanded(
                                child: _buildSortCard(
                                  label: 'Descending',
                                  subtitle: 'Newest First',
                                  isSelected: tempSortOrder == 'desc',
                                  icon: Icons.arrow_downward_rounded,
                                  c: c,
                                  onTap: () => setModalState(
                                      () => tempSortOrder = 'desc'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildSortCard(
                                  label: 'Ascending',
                                  subtitle: 'Oldest First',
                                  isSelected: tempSortOrder == 'asc',
                                  icon: Icons.arrow_upward_rounded,
                                  c: c,
                                  onTap: () => setModalState(
                                      () => tempSortOrder = 'asc'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Apply Button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          if (_controller.selectedProjectId != tempProjectId) {
                            _controller.setProjectFilter(tempProjectId);
                          }
                          if (_controller.selectedQuickFilter !=
                              tempQuickFilter) {
                            _controller.setQuickFilter(tempQuickFilter);
                          }
                          if (_controller.sortOrder != tempSortOrder) {
                            _controller.setSortOrder(tempSortOrder);
                          }
                          AppToast.info('Filters applied');
                        },
                        child: const Text(
                          'Apply Filters',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterSectionTitle(String title, IconData icon, AppColors c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: c.accent),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool isSelected,
    required AppColors c,
    required VoidCallback onSelected,
    Color? chipColor,
  }) {
    final activeColor = chipColor ?? c.accent;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: activeColor.withAlpha(35),
      labelStyle: TextStyle(
        color: isSelected ? activeColor : c.textPrimary,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12.5,
      ),
      backgroundColor: c.pageBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? activeColor : c.border,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      onSelected: (_) => onSelected(),
    );
  }

  Widget _buildSortCard({
    required String label,
    required String subtitle,
    required bool isSelected,
    required IconData icon,
    required AppColors c,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? c.accent.withAlpha(25) : c.pageBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? c.accent : c.border,
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isSelected ? c.accent : c.textMuted),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? c.accent : c.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isSelected ? c.accent.withAlpha(180) : c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Active filter chips bar
  Widget _buildActiveFiltersBar(AppColors c) {
    final projectName = _controller.selectedProjectId != null
        ? _projectController.projects
            .firstWhere(
              (p) =>
                  p.id.toString() == _controller.selectedProjectId.toString(),
              orElse: () => ProjectModel(
                  id: 0, name: 'Project #${_controller.selectedProjectId}'),
            )
            .name
        : '';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Text(
              'Active Filters:',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: c.textMuted),
            ),
            const SizedBox(width: 8),
            if (_controller.selectedQuickFilter.isNotEmpty) ...[
              _ActiveFilterChip(
                label:
                    'Quick: ${_controller.selectedQuickFilter.toUpperCase()}',
                onDeleted: () => _controller.setQuickFilter(''),
              ),
              const SizedBox(width: 6),
            ],
            if (_controller.selectedProjectId != null) ...[
              _ActiveFilterChip(
                label: 'Project: $projectName',
                onDeleted: () => _controller.setProjectFilter(null),
              ),
              const SizedBox(width: 6),
            ],
            if (_controller.sortOrder == 'asc') ...[
              _ActiveFilterChip(
                label: 'Sort: Ascending',
                onDeleted: () => _controller.setSortOrder('desc'),
              ),
              const SizedBox(width: 6),
            ],
            ActionChip(
              label: const Text('Reset All',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
              onPressed: () => _controller.clearAllFilters(),
              backgroundColor: c.danger.withAlpha(20),
              labelStyle: TextStyle(color: c.danger),
              side: BorderSide(color: c.danger.withAlpha(60)),
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
          ],
        ),
      ),
    );
  }

  /// Proper Shimmer Loading Skeleton
  Widget _buildLoadingSkeleton(AppColors c) {
    return AppShimmer(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        itemCount: 6,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      ShimmerBox(width: 44, height: 18, borderRadius: 5),
                      SizedBox(width: 8),
                      ShimmerBox(width: 100, height: 14, borderRadius: 4),
                    ],
                  ),
                  Row(
                    children: [
                      ShimmerBox(width: 60, height: 18, borderRadius: 8),
                      SizedBox(width: 6),
                      ShimmerBox(width: 60, height: 18, borderRadius: 8),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 12),
              ShimmerBox(width: 250, height: 16, borderRadius: 4),
              SizedBox(height: 8),
              ShimmerBox(width: 310, height: 12, borderRadius: 4),
              SizedBox(height: 4),
              ShimmerBox(width: 180, height: 12, borderRadius: 4),
              SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      ShimmerBox(width: 22, height: 22, borderRadius: 11),
                      SizedBox(width: 8),
                      ShimmerBox(width: 90, height: 12, borderRadius: 4),
                    ],
                  ),
                  ShimmerBox(width: 80, height: 12, borderRadius: 4),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Empty state
  Widget _buildEmptyState(AppColors c) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bug_report_outlined, size: 56, color: c.textMuted),
            const SizedBox(height: 14),
            Text(
              'No issues found',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _controller.hasActiveFilters || _controller.isSearching
                  ? 'No issues match your current filters or search query.'
                  : 'There are currently no issues reported.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: c.textMuted),
            ),
            const SizedBox(height: 18),
            if (_controller.hasActiveFilters || _controller.isSearching)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  _searchController.clear();
                  _controller.clearAllFilters();
                  _isSearching = false;
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Reset All Filters'),
              )
            else
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: _openReportIssueScreen,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Report New Issue'),
              ),
          ],
        ),
      ),
    );
  }

  /// Error state
  Widget _buildErrorState(AppColors c, String message) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded, size: 52, color: c.danger),
            const SizedBox(height: 14),
            Text(
              'Unable to load issues',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: c.textMuted),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => _controller.fetchIssues(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  void _openIssueDetails(IssueModel issue) {
    if (_controller.isSelectionMode) {
      _controller.toggleIssueSelection(issue.id);
      return;
    }
    _stopSearch();
    _controller.exitSelectionMode();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => IssueDetailsScreen(
          issueId: issue.id,
          initialIssue: issue,
        ),
      ),
    ).then((_) {
      _controller.exitSelectionMode();
      if (mounted) {
        _controller.fetchIssues();
      }
    });
  }

  void _showBulkUpdateSheet() {
    final c = context.colors;
    final selectedIds = _controller.selectedIssueIds.toList();
    String? selectedStatus;
    String? selectedPriority;
    bool isUpdating = false;

    final statusOptions = [
      {'key': 'open', 'label': 'Open', 'color': const Color(0xFF3B82F6)},
      {
        'key': 'triaging',
        'label': 'Triaging',
        'color': const Color(0xFF8B5CF6)
      },
      {
        'key': 'in_progress',
        'label': 'In Progress',
        'color': const Color(0xFFF59E0B)
      },
      {
        'key': 'resolved',
        'label': 'Resolved',
        'color': const Color(0xFF10B981)
      },
      {'key': 'closed', 'label': 'Closed', 'color': const Color(0xFF6B7280)},
    ];

    final priorityOptions = [
      {'key': 'low', 'label': 'Low', 'color': const Color(0xFF3A7BD5)},
      {'key': 'medium', 'label': 'Medium', 'color': const Color(0xFFE08A2E)},
      {'key': 'high', 'label': 'High', 'color': const Color(0xFFEA580C)},
      {
        'key': 'critical',
        'label': 'Critical',
        'color': const Color(0xFFEF4444)
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final isEnabled =
                (selectedStatus != null || selectedPriority != null) &&
                    !isUpdating;

            return PopScope(
              canPop: !isUpdating,
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.85,
                ),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(22)),
                ),
                child: SafeArea(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: c.border,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: c.accent.withAlpha(25),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                  Icons.drive_file_rename_outline_rounded,
                                  color: c.accent,
                                  size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bulk Update (${_controller.selectedCount} Issues)',
                                    style: TextStyle(
                                      color: c.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 17,
                                    ),
                                  ),
                                  Text(
                                    'Select status and/or priority to apply',
                                    style: TextStyle(
                                        color: c.textMuted, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: 20),
                              onPressed:
                                  isUpdating ? null : () => Navigator.pop(ctx),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Status Selection
                        Text(
                          'Update Status',
                          style: TextStyle(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: statusOptions.map((opt) {
                            final key = opt['key'] as String;
                            final label = opt['label'] as String;
                            final color = opt['color'] as Color;
                            final isSel = selectedStatus == key;

                            return ChoiceChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                        color: color, shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(label),
                                ],
                              ),
                              selected: isSel,
                              selectedColor: color.withAlpha(35),
                              backgroundColor: c.pageBg,
                              labelStyle: TextStyle(
                                color: isSel ? color : c.textPrimary,
                                fontWeight:
                                    isSel ? FontWeight.w700 : FontWeight.w500,
                                fontSize: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(
                                  color: isSel ? color : c.border,
                                  width: isSel ? 1.5 : 1,
                                ),
                              ),
                              onSelected: isUpdating
                                  ? null
                                  : (val) {
                                      setSheetState(() {
                                        selectedStatus = val ? key : null;
                                      });
                                    },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),

                        // Priority Selection
                        Text(
                          'Update Priority',
                          style: TextStyle(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: priorityOptions.map((opt) {
                            final key = opt['key'] as String;
                            final label = opt['label'] as String;
                            final color = opt['color'] as Color;
                            final isSel = selectedPriority == key;

                            return ChoiceChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                        color: color, shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(label),
                                ],
                              ),
                              selected: isSel,
                              selectedColor: color.withAlpha(35),
                              backgroundColor: c.pageBg,
                              labelStyle: TextStyle(
                                color: isSel ? color : c.textPrimary,
                                fontWeight:
                                    isSel ? FontWeight.w700 : FontWeight.w500,
                                fontSize: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(
                                  color: isSel ? color : c.border,
                                  width: isSel ? 1.5 : 1,
                                ),
                              ),
                              onSelected: isUpdating
                                  ? null
                                  : (val) {
                                      setSheetState(() {
                                        selectedPriority = val ? key : null;
                                      });
                                    },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: !isEnabled
                                ? null
                                : () async {
                                    setSheetState(() => isUpdating = true);
                                    try {
                                      final res =
                                          await _controller.bulkUpdateIssues(
                                        ids: selectedIds,
                                        status: selectedStatus,
                                        priority: selectedPriority,
                                      );
                                      if (ctx.mounted) Navigator.pop(ctx);
                                      final updatedCount = (res['data'] is Map)
                                          ? res['data']['updated_count']
                                          : null;
                                      final msg = res['message']?.toString() ??
                                          (updatedCount != null
                                              ? 'Bulk updated $updatedCount issues'
                                              : 'Bulk updated issues successfully');
                                      AppToast.success(msg);
                                    } catch (e) {
                                      if (ctx.mounted) Navigator.pop(ctx);
                                      final errorMsg = e is AppException
                                          ? e.message
                                          : 'Failed to bulk update issues';
                                      AppToast.error(errorMsg);
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: c.accent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: isUpdating
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Apply Changes',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showBulkDeleteDialog() {
    final c = context.colors;
    final selectedIds = _controller.selectedIssueIds.toList();
    final count =
        selectedIds.isNotEmpty ? selectedIds.length : _controller.selectedCount;
    bool isDeleting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return PopScope(
              canPop: !isDeleting,
              child: AlertDialog(
                backgroundColor: c.surface,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                title: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.delete_outline_rounded,
                          color: Color(0xFFEF4444), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Delete $count Issues?',
                        style: TextStyle(
                          color: c.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
                content: Text(
                  'Are you sure you want to delete $count selected issues? This action cannot be undone.',
                  style: TextStyle(color: c.textMuted, fontSize: 14),
                ),
                actions: [
                  TextButton(
                    onPressed: isDeleting ? null : () => Navigator.pop(ctx),
                    child: Text('Cancel', style: TextStyle(color: c.textMuted)),
                  ),
                  ElevatedButton(
                    onPressed: isDeleting
                        ? null
                        : () async {
                            setDialogState(() => isDeleting = true);
                            try {
                              final res = await _controller.bulkDeleteIssues(
                                ids: selectedIds,
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                              final deletedCount = (res['data'] is Map)
                                  ? res['data']['deleted_count']
                                  : null;
                              final msg = res['message']?.toString() ??
                                  (deletedCount != null
                                      ? 'Bulk deleted $deletedCount issues'
                                      : 'Bulk deleted issues successfully');
                              AppToast.success(msg);
                            } catch (e) {
                              if (ctx.mounted) Navigator.pop(ctx);
                              final errorMsg = e is AppException
                                  ? e.message
                                  : 'Failed to bulk delete issues';
                              AppToast.error(errorMsg);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                    ),
                    child: isDeleting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Delete',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final filteredIssues = _controller.filteredIssues;

    return PopScope(
      canPop: !_isSearching && !_controller.isSelectionMode,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          if (_controller.isSelectionMode) {
            _controller.exitSelectionMode();
          } else if (_isSearching) {
            _stopSearch();
          }
        }
      },
      child: Scaffold(
        backgroundColor: c.pageBg,
        appBar: AppBar(
          toolbarHeight: _controller.isSelectionMode ? 54 : null,
          leadingWidth:
              (_isSearching || _controller.isSelectionMode) ? 42 : null,
          titleSpacing: (_isSearching || _controller.isSelectionMode)
              ? 0
              : NavigationToolbar.kMiddleSpacing,
          leading: _controller.isSelectionMode
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 22),
                  tooltip: 'Exit Selection',
                  onPressed: () => _controller.exitSelectionMode(),
                )
              : (_isSearching
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 18),
                      tooltip: 'Back',
                      splashRadius: 20,
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 40, minHeight: 40),
                      onPressed: _stopSearch,
                    )
                  : null),
          title: _controller.isSelectionMode
              ? Text(
                  '${_controller.selectedCount} selected',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 18),
                )
              : (_isSearching
                  ? Container(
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
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 0),
                          hintText: 'Search issues or projects...',
                          hintStyle: TextStyle(
                            color: c.textMuted.withAlpha(170),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                          ),
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          prefixIcon: Icon(Icons.search_rounded,
                              size: 19, color: c.textMuted),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 36, minHeight: 36),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? GestureDetector(
                                  onTap: () {
                                    _searchController.clear();
                                    _controller.clearSearch();
                                    setState(() {});
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(9.0),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: c.textMuted,
                                    ),
                                  ),
                                )
                              : null,
                          suffixIconConstraints:
                              const BoxConstraints(minWidth: 34, minHeight: 34),
                        ),
                        onChanged: (val) {
                          _controller.setSearchQuery(val);
                          setState(() {});
                        },
                      ),
                    )
                  : const Text(
                      'Issues',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                    )),
          actions: [
            if (_controller.isSelectionMode) ...[
              // Select All / Deselect All
              IconButton(
                icon: Icon(
                  filteredIssues.isNotEmpty &&
                          filteredIssues
                              .every((i) => _controller.isIssueSelected(i.id))
                      ? Icons.deselect_rounded
                      : Icons.select_all_rounded,
                  size: 22,
                ),
                tooltip: filteredIssues.isNotEmpty &&
                        filteredIssues
                            .every((i) => _controller.isIssueSelected(i.id))
                    ? 'Deselect All'
                    : 'Select All',
                onPressed: () => _controller.toggleSelectAll(),
              ),

              // Bulk Update Action
              IconButton(
                icon: const Icon(Icons.drive_file_rename_outline_rounded,
                    size: 22),
                tooltip: 'Bulk Update',
                onPressed: _controller.selectedCount == 0 ||
                        _controller.isBulkActionLoading
                    ? null
                    : _showBulkUpdateSheet,
              ),

              // Bulk Delete Action
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    size: 22, color: Color(0xFFEF4444)),
                tooltip: 'Bulk Delete',
                onPressed: _controller.selectedCount == 0 ||
                        _controller.isBulkActionLoading
                    ? null
                    : _showBulkDeleteDialog,
              ),
            ] else if (!_isSearching) ...[
              // 1. Search Icon Button
              IconButton(
                icon: const Icon(Icons.search_rounded),
                tooltip: 'Search Issues',
                onPressed: _startSearch,
              ),

              // 2. Multi-Select Checklist Button
              IconButton(
                icon: const Icon(Icons.checklist_rounded),
                tooltip: 'Select Issues',
                onPressed: () => _controller.enterSelectionMode(),
              ),

              // 3. Filter Icon Button (with dot badge if filters active)
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.tune_rounded),
                    tooltip: 'Filter Issues',
                    onPressed: _openFilterBottomSheet,
                  ),
                  if (_controller.hasActiveFilters)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: c.accent,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.surface, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),

              // 4. New Issue Action Button in AppBar (No Floating Button)
              IconButton(
                icon: const Icon(Icons.add_rounded),
                tooltip: 'New Issue',
                onPressed: _openReportIssueScreen,
              ),
            ] else ...[
              // Filter Icon available while searching
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.tune_rounded),
                    tooltip: 'Filter Issues',
                    onPressed: _openFilterBottomSheet,
                  ),
                  if (_controller.hasActiveFilters)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: c.accent,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.surface, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(width: 4),
          ],
        ),
        bottomNavigationBar: _controller.isSelectionMode
            ? Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border(top: BorderSide(color: c.border)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _controller.selectedCount == 0 ||
                                  _controller.isBulkActionLoading
                              ? null
                              : _showBulkUpdateSheet,
                          icon: const Icon(
                              Icons.drive_file_rename_outline_rounded,
                              size: 18),
                          label: const Text('Bulk Update',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _controller.selectedCount == 0 ||
                                  _controller.isBulkActionLoading
                              ? null
                              : _showBulkDeleteDialog,
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18),
                          label: const Text('Bulk Delete',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF4444),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : null,
        body: RefreshIndicator(
          onRefresh: () => _controller.fetchIssues(isRefresh: true),
          color: c.accent,
          child: Column(
            children: [
              // Active filters indicator bar (if filters applied)
              if (_controller.hasActiveFilters) _buildActiveFiltersBar(c),

              // Issues List Body
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (_controller.isLoading && !_controller.isRefreshing) {
                      return _buildLoadingSkeleton(c);
                    }

                    if (_controller.errorMessage != null &&
                        _controller.issues.isEmpty) {
                      return _buildErrorState(c, _controller.errorMessage!);
                    }

                    if (filteredIssues.isEmpty) {
                      return _buildEmptyState(c);
                    }

                    return ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics()),
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                      itemCount: filteredIssues.length,
                      itemBuilder: (context, index) {
                        final issue = filteredIssues[index];
                        final isSelected =
                            _controller.isIssueSelected(issue.id);
                        return _IssueCard(
                          issue: issue,
                          inSelectionMode: _controller.isSelectionMode,
                          isSelected: isSelected,
                          onTap: () => _openIssueDetails(issue),
                          onLongPress: () {
                            if (!_controller.isSelectionMode) {
                              _controller.enterSelectionMode(issue.id);
                            } else {
                              _controller.toggleIssueSelection(issue.id);
                            }
                          },
                          onSelectionChanged: (_) =>
                              _controller.toggleIssueSelection(issue.id),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Active Filter Chip
class _ActiveFilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onDeleted;

  const _ActiveFilterChip({required this.label, required this.onDeleted});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Chip(
      label: Text(label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      deleteIcon: const Icon(Icons.close_rounded, size: 14),
      onDeleted: onDeleted,
      backgroundColor: c.accent.withAlpha(20),
      side: BorderSide(color: c.accent.withAlpha(60)),
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}

/// Clean Issue Card Tile
class _IssueCard extends StatelessWidget {
  final IssueModel issue;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool inSelectionMode;
  final bool isSelected;
  final ValueChanged<bool?>? onSelectionChanged;

  const _IssueCard({
    required this.issue,
    required this.onTap,
    this.onLongPress,
    this.inSelectionMode = false,
    this.isSelected = false,
    this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final project = issue.project;
    final assignee = issue.assignee;
    final reporter = issue.reporter;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isSelected ? c.accent.withAlpha(22) : c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected ? c.accent : c.border,
          width: isSelected ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (inSelectionMode) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 10, top: 2),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        value: isSelected,
                        activeColor: c.accent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                        onChanged: onSelectionChanged,
                      ),
                    ),
                  ),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top row: ID, Project, Priority & Status
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: c.border.withAlpha(120),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              '#${issue.id}',
                              style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: c.textMuted,
                              ),
                            ),
                          ),
                          if (project != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: project.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                project.name,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: c.textMuted,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                          const Spacer(),
                          _buildPill(
                            label: issue.priorityLabel,
                            color: issue.priorityColor,
                          ),
                          const SizedBox(width: 6),
                          _buildPill(
                            label: issue.statusLabel,
                            color: issue.statusColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Issue Title
                      Text(
                        issue.title,
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                          color: c.textPrimary,
                          height: 1.25,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      // Description Snippet
                      if (issue.description.trim().isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          issue.description.trim(),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textMuted,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 12),

                      // Footer: Assignee & Reporter/Time
                      Row(
                        children: [
                          // Assignee
                          if (assignee != null) ...[
                            UserAvatar(
                              name: assignee.name,
                              initials: assignee.initials,
                              avatarUrl: assignee.avatarUrl,
                              avatarColor: assignee.avatarColor,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              assignee.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                          ] else ...[
                            Icon(Icons.person_outline_rounded,
                                size: 16, color: c.textMuted),
                            const SizedBox(width: 4),
                            Text(
                              'Unassigned',
                              style: TextStyle(
                                fontSize: 12,
                                color: c.textMuted,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                          const Spacer(),

                          // Time and Reporter
                          Icon(Icons.access_time_rounded,
                              size: 12, color: c.textFaint),
                          const SizedBox(width: 4),
                          Text(
                            reporter != null && reporter.name.isNotEmpty
                                ? '${reporter.name.split(' ').first} · ${issue.timeAgo}'
                                : issue.timeAgo,
                            style: TextStyle(fontSize: 11, color: c.textFaint),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPill({required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(70), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 10.5,
        ),
      ),
    );
  }
}
