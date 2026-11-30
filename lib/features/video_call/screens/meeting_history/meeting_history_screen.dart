import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import '../../controllers/meeting_controller.dart';
import '../../models/meeting_model.dart';
import '../meeting_lobby/meeting_lobby_screen.dart';
import '../meeting_schedule/meeting_schedule_screen.dart';
import '../shared/widgets/meeting_empty_state.dart';
import '../shared/widgets/meeting_error_state.dart';
import '../shared/widgets/meeting_loading_shimmer.dart';
import 'widgets/meeting_history_card.dart';

/// Full screen listing active, upcoming, and past meetings for a project.
class MeetingHistoryScreen extends StatefulWidget {
  final dynamic projectId;
  final String projectName;

  const MeetingHistoryScreen({
    super.key,
    required this.projectId,
    required this.projectName,
  });

  @override
  State<MeetingHistoryScreen> createState() => _MeetingHistoryScreenState();
}

class _MeetingHistoryScreenState extends State<MeetingHistoryScreen> {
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

  void _openLobby(MeetingModel meeting) {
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

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        backgroundColor: c.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: c.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Meeting History',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            Text(
              widget.projectName,
              style: TextStyle(fontSize: 12, color: c.textMuted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Schedule Meeting',
            icon: Icon(Icons.event_available_rounded, color: c.accent),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MeetingScheduleScreen(
                    projectId: widget.projectId,
                    projectName: widget.projectName,
                    controller: _controller,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => _controller.fetchMeetings(isRefresh: true),
          color: c.accent,
          child: _buildBody(c),
        ),
      ),
    );
  }

  Widget _buildBody(AppColors c) {
    if (_controller.isLoading) {
      return const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: MeetingLoadingShimmer(itemCount: 5, itemHeight: 108),
      );
    }

    if (_controller.errorMessage != null && _controller.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 60),
          MeetingErrorState(
            message: _controller.errorMessage!,
            onRetry: () => _controller.fetchMeetings(),
          ),
        ],
      );
    }

    if (_controller.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          SizedBox(height: 80),
          MeetingEmptyState(
            title: 'No meetings yet',
            subtitle:
                'Start an instant call or schedule a meeting for this project.',
            icon: Icons.videocam_off_outlined,
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_controller.activeMeetings.isNotEmpty) ...[
          _sectionHeader(c, 'Active Now'),
          ..._controller.activeMeetings.map(
            (m) => MeetingHistoryCard(
              meeting: m,
              onJoin: () => _openLobby(m),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (_controller.upcomingMeetings.isNotEmpty) ...[
          _sectionHeader(c, 'Upcoming'),
          ..._controller.upcomingMeetings.map(
            (m) => MeetingHistoryCard(
              meeting: m,
              onJoin: () => _openLobby(m),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (_controller.historyMeetings.isNotEmpty) ...[
          _sectionHeader(c, 'Previous Meetings'),
          ..._controller.historyMeetings.map(
            (m) => MeetingHistoryCard(meeting: m),
          ),
        ],
      ],
    );
  }

  Widget _sectionHeader(AppColors c, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Sora',
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: c.textMuted,
        ),
      ),
    );
  }
}
