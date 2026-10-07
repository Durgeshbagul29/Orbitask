import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import '../controllers/calendar_controller.dart';
import '../widgets/calendar_event_card.dart';
import '../widgets/calendar_shimmer_loader.dart';
import '../widgets/create_edit_event_dialog.dart';
import '../widgets/month_calendar_widget.dart';

/// Complete, production-grade Calendar Screen powered by live OrbiTask APIs
class CalendarScreen extends StatefulWidget {
  final dynamic initialProjectId;
  final DateTime? initialDate;

  const CalendarScreen({
    super.key,
    this.initialProjectId,
    this.initialDate,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final CalendarController _controller;
  bool _isMonthView = true;

  static const List<Map<String, dynamic>> _typeFilters = [
    {
      'key': 'all',
      'label': 'All Types',
      'icon': Icons.calendar_view_day_rounded
    },
    {
      'key': 'task',
      'label': 'Tasks & Deadlines',
      'icon': Icons.check_circle_outline_rounded
    },
    {'key': 'meeting', 'label': 'Meetings', 'icon': Icons.videocam_rounded},
    {'key': 'milestone', 'label': 'Milestones', 'icon': Icons.flag_rounded},
    {
      'key': 'release',
      'label': 'Releases',
      'icon': Icons.rocket_launch_rounded
    },
  ];

  @override
  void initState() {
    super.initState();
    _controller = CalendarController(
      initialProjectId: widget.initialProjectId,
      initialDate: widget.initialDate,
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
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openCreateDialog({DateTime? date}) async {
    await CreateEditEventDialog.show(
      context,
      controller: _controller,
      defaultDate: date ?? _controller.selectedDate,
    );
  }

  String _formatDateHeader(DateTime d) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(d.year, d.month, d.day);

    if (target == today) {
      return 'Today · ${months[d.month - 1]} ${d.day}';
    } else if (target == today.add(const Duration(days: 1))) {
      return 'Tomorrow · ${months[d.month - 1]} ${d.day}';
    } else if (target == today.subtract(const Duration(days: 1))) {
      return 'Yesterday · ${months[d.month - 1]} ${d.day}';
    }
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final totalCount = _controller.totalEventsCount;

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        backgroundColor: c.surface,
        elevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded,
                    color: c.textPrimary, size: 18),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                'Calendar & Events',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: c.textPrimary,
                ),
              ),
            ),
            if (totalCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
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
          // View Mode Toggle (Month vs Agenda List)
          IconButton(
            icon: Icon(
              _isMonthView
                  ? Icons.calendar_month_rounded
                  : Icons.view_agenda_rounded,
              size: 22,
              color: c.textPrimary,
            ),
            tooltip:
                _isMonthView ? 'Switch to Agenda List' : 'Switch to Month Grid',
            onPressed: () => setState(() => _isMonthView = !_isMonthView),
          ),

          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 22),
            tooltip: 'Refresh Calendar',
            onPressed: () {
              _controller.fetchMonthEvents();
              _controller.fetchUpcomingEvents(isRefresh: true);
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateDialog(),
        icon: const Icon(Icons.add_rounded, size: 22),
        label: const Text(
          'Create Event',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
        ),
        backgroundColor: c.accent,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Projects Filter Chips Bar
          _buildProjectFilterBar(c),

          // 2. Event Type Filter Chips Bar
          _buildTypeFilterBar(c),

          // 3. Main Content
          Expanded(
            child: _buildBody(c),
          ),
        ],
      ),
    );
  }

  /// Horizontal scrolling project selector
  Widget _buildProjectFilterBar(AppColors c) {
    final projects = _controller.projects;
    final selectedId = _controller.selectedProjectId;

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.border.withAlpha(60))),
      ),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: projects.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          if (i == 0) {
            final isSelected = selectedId == null ||
                selectedId.toString().toLowerCase() == 'all';
            return _buildFilterChip(
              c,
              label: 'All Projects',
              isSelected: isSelected,
              onTap: () => _controller.selectProject('all'),
            );
          }

          final proj = projects[i - 1];
          final isSelected = selectedId?.toString() == proj.id.toString();
          return _buildFilterChip(
            c,
            label: proj.name,
            colorDot: _parseColor(proj.colorHex),
            isSelected: isSelected,
            onTap: () => _controller.selectProject(proj.id),
          );
        },
      ),
    );
  }

  /// Horizontal scrolling event type filter
  Widget _buildTypeFilterBar(AppColors c) {
    final selectedType = _controller.selectedType;

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.border.withAlpha(60))),
      ),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _typeFilters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final item = _typeFilters[i];
          final isSelected = selectedType == item['key'];

          return InkWell(
            onTap: () => _controller.selectType(item['key'] as String),
            borderRadius: BorderRadius.circular(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? c.accent.withAlpha(20) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? c.accent : c.border.withAlpha(70),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item['icon'] as IconData,
                    size: 14,
                    color: isSelected ? c.accent : c.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item['label'] as String,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? c.accent : c.textPrimary,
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

  Widget _buildFilterChip(
    AppColors c, {
    required String label,
    Color? colorDot,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? c.accent : c.pageBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? c.accent : c.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (colorDot != null) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : colorDot,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : c.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(AppColors c) {
    if (_controller.isLoading) {
      return const CalendarShimmerLoader();
    }

    if (_controller.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded,
                  size: 52, color: Colors.redAccent.withAlpha(180)),
              const SizedBox(height: 14),
              Text(
                'Failed to load calendar events',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                _controller.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textMuted),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () => _controller.initialize(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          _controller.fetchMonthEvents(),
          _controller.fetchUpcomingEvents(isRefresh: true),
        ]);
      },
      color: c.accent,
      backgroundColor: c.surface,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Row
            _buildStatsRow(c),
            const SizedBox(height: 14),

            // Month Grid View (if in month view mode)
            if (_isMonthView) ...[
              MonthCalendarWidget(
                controller: _controller,
                onAddEvent: () =>
                    _openCreateDialog(date: _controller.selectedDate),
              ),
              const SizedBox(height: 18),
            ],

            // Selected Date / Upcoming Header
            Row(
              children: [
                Icon(
                  _isMonthView
                      ? Icons.event_note_rounded
                      : Icons.schedule_rounded,
                  size: 19,
                  color: c.accent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _isMonthView
                        ? _formatDateHeader(_controller.selectedDate)
                        : 'Upcoming Schedule',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                if (_isMonthView) ...[
                  TextButton.icon(
                    onPressed: () =>
                        _openCreateDialog(date: _controller.selectedDate),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    style: TextButton.styleFrom(
                      foregroundColor: c.accent,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),

            // Events List
            _buildEventsList(c),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(AppColors c) {
    return Row(
      children: [
        _buildStatCard(c, 'Total', '${_controller.totalEventsCount}',
            Icons.event_rounded, c.textPrimary),
        const SizedBox(width: 8),
        _buildStatCard(c, 'Meetings', '${_controller.meetingsCount}',
            Icons.videocam_rounded, const Color(0xFF3B82F6)),
        const SizedBox(width: 8),
        _buildStatCard(c, 'Tasks', '${_controller.tasksCount}',
            Icons.alarm_rounded, const Color(0xFFF59E0B)),
        const SizedBox(width: 8),
        _buildStatCard(c, 'Milestones', '${_controller.milestonesCount}',
            Icons.rocket_launch_rounded, const Color(0xFF8B5CF6)),
      ],
    );
  }

  Widget _buildStatCard(
      AppColors c, String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.border.withAlpha(70)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const Spacer(),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: c.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventsList(AppColors c) {
    final events = _isMonthView
        ? _controller.eventsForSelectedDate
        : _controller.filteredUpcomingEvents;

    if (events.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border.withAlpha(70)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: c.accent.withAlpha(18),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.event_available_rounded,
                  size: 26, color: c.accent),
            ),
            const SizedBox(height: 12),
            Text(
              _isMonthView ? 'No events for this date' : 'No upcoming events',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _isMonthView
                  ? 'No tasks, meetings, or milestones scheduled for ${_formatDateHeader(_controller.selectedDate)}.'
                  : 'You are all caught up! No scheduled events found.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: c.textMuted),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () =>
                  _openCreateDialog(date: _controller.selectedDate),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Event',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: events.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) => CalendarEventCard(
        event: events[i],
        controller: _controller,
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      final clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) {
        return Color(int.parse('0xFF$clean'));
      }
      return const Color(0xFF209D77);
    } catch (_) {
      return const Color(0xFF209D77);
    }
  }
}
