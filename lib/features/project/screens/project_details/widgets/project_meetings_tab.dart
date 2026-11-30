import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/video_call/controllers/meeting_controller.dart';
import 'package:projectchat/features/video_call/models/meeting_model.dart';
import 'package:projectchat/features/video_call/screens/meeting_history/meeting_history_screen.dart';
import 'package:projectchat/features/video_call/screens/meeting_history/widgets/meeting_history_card.dart';
import 'package:projectchat/features/video_call/screens/meeting_lobby/meeting_lobby_screen.dart';
import 'package:projectchat/features/video_call/screens/meeting_schedule/meeting_schedule_screen.dart';
import 'package:projectchat/features/video_call/screens/shared/widgets/meeting_empty_state.dart';
import 'package:projectchat/features/video_call/screens/shared/widgets/meeting_error_state.dart';
import 'package:projectchat/features/video_call/screens/shared/widgets/meeting_loading_shimmer.dart';

/// Embedded Video Meetings Tab inside ProjectDetailsScreen.
class ProjectMeetingsTab extends StatefulWidget {
  final dynamic projectId;
  final String projectName;

  const ProjectMeetingsTab({
    super.key,
    required this.projectId,
    required this.projectName,
  });

  @override
  State<ProjectMeetingsTab> createState() => _ProjectMeetingsTabState();
}

class _ProjectMeetingsTabState extends State<ProjectMeetingsTab> {
  late final MeetingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MeetingController(projectId: widget.projectId);
    _controller.addListener(_onUpdate);
    _controller.fetchMeetings();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onUpdate);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _startInstantMeeting() async {
    final titleCtrl = TextEditingController(
      text: '${widget.projectName} Standup',
    );
    final c = context.colors;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Start Instant Meeting',
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        content: TextField(
          controller: titleCtrl,
          autofocus: true,
          style: TextStyle(color: c.textPrimary),
          decoration: InputDecoration(
            labelText: 'Meeting Title',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: c.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: c.accent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Start'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final title = titleCtrl.text.trim().isEmpty
        ? '${widget.projectName} Meeting'
        : titleCtrl.text.trim();

    try {
      final session = await _controller.startInstantMeeting(title: title);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MeetingLobbyScreen(
            projectId: widget.projectId,
            projectName: widget.projectName,
            meeting: session.call,
            preloadedSession: session,
          ),
        ),
      ).then((_) => _controller.fetchMeetings(isRefresh: true));
    } catch (e) {
      AppToast.error(e.toString());
    }
  }

  void _openSchedule() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MeetingScheduleScreen(
          projectId: widget.projectId,
          projectName: widget.projectName,
          controller: _controller,
        ),
      ),
    ).then((created) {
      if (created == true) {
        _controller.fetchMeetings(isRefresh: true);
      }
    });
  }

  void _openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MeetingHistoryScreen(
          projectId: widget.projectId,
          projectName: widget.projectName,
        ),
      ),
    ).then((_) => _controller.fetchMeetings(isRefresh: true));
  }

  void _joinMeeting(MeetingModel meeting) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MeetingLobbyScreen(
          projectId: widget.projectId,
          projectName: widget.projectName,
          meeting: meeting,
        ),
      ),
    ).then((_) => _controller.fetchMeetings(isRefresh: true));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Action buttons row
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed:
                    _controller.isSubmitting ? null : _startInstantMeeting,
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: _controller.isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.video_call_rounded, size: 20),
                label: const Text(
                  'Start Meeting',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _openSchedule,
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.textPrimary,
                  side: BorderSide(color: c.border),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: Icon(Icons.event_available_rounded,
                    size: 18, color: c.accent),
                label: const Text(
                  'Schedule',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        if (_controller.isLoading)
          const MeetingLoadingShimmer(itemCount: 3, itemHeight: 96)
        else if (_controller.errorMessage != null && _controller.isEmpty)
          MeetingErrorState(
            message: _controller.errorMessage!,
            onRetry: () => _controller.fetchMeetings(),
          )
        else if (_controller.isEmpty)
          const MeetingEmptyState(
            title: 'No project meetings yet',
            subtitle:
                'Start an instant LiveKit call or schedule one for later.',
          )
        else ...[
          if (_controller.activeMeetings.isNotEmpty) ...[
            _header(c, 'Active Meetings'),
            ..._controller.activeMeetings.map(
              (m) => MeetingHistoryCard(
                meeting: m,
                onJoin: () => _joinMeeting(m),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (_controller.upcomingMeetings.isNotEmpty) ...[
            _header(c, 'Upcoming Meetings'),
            ..._controller.upcomingMeetings.map(
              (m) => MeetingHistoryCard(
                meeting: m,
                onJoin: () => _joinMeeting(m),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (_controller.historyMeetings.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _header(c, 'Recent History'),
                TextButton(
                  onPressed: _openHistory,
                  child: Text('View All', style: TextStyle(color: c.accent)),
                ),
              ],
            ),
            ..._controller.historyMeetings.take(3).map(
                  (m) => MeetingHistoryCard(meeting: m),
                ),
          ],
        ],
      ],
    );
  }

  Widget _header(AppColors c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Sora',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: c.textMuted,
        ),
      ),
    );
  }
}
