import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';

import '../../../controllers/meeting_controller.dart';
import '../../../models/meeting_model.dart';
import '../../meeting_lobby/meeting_lobby_screen.dart';

/// Quick bottom sheet to start an instant video meeting (or join a live one) directly from Project Chat.
class QuickStartMeetingSheet extends StatefulWidget {
  final dynamic projectId;
  final String projectName;

  const QuickStartMeetingSheet({
    super.key,
    required this.projectId,
    required this.projectName,
  });

  static Future<void> show(
    BuildContext context, {
    required dynamic projectId,
    required String projectName,
  }) {
    final c = context.colors;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: QuickStartMeetingSheet(
          projectId: projectId,
          projectName: projectName,
        ),
      ),
    );
  }

  @override
  State<QuickStartMeetingSheet> createState() => _QuickStartMeetingSheetState();
}

class _QuickStartMeetingSheetState extends State<QuickStartMeetingSheet> {
  late final MeetingController _controller;
  late final TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _controller = MeetingController(projectId: widget.projectId);
    _titleController = TextEditingController(
      text: '${widget.projectName} Meeting',
    );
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
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _startInstantMeeting() async {
    final title = _titleController.text.trim().isEmpty
        ? '${widget.projectName} Meeting'
        : _titleController.text.trim();

    try {
      final session = await _controller.startInstantMeeting(title: title);
      if (!mounted) return;
      final nav = Navigator.of(context);
      nav.pop();
      nav.push(
        MaterialPageRoute(
          builder: (_) => MeetingLobbyScreen(
            projectId: widget.projectId,
            projectName: widget.projectName,
            meeting: session.call,
            preloadedSession: session,
          ),
        ),
      );
    } catch (e) {
      AppToast.error(e.toString());
    }
  }

  void _joinActiveMeeting(MeetingModel meeting) {
    final nav = Navigator.of(context);
    nav.pop();
    nav.push(
      MaterialPageRoute(
        builder: (_) => MeetingLobbyScreen(
          projectId: widget.projectId,
          projectName: widget.projectName,
          meeting: meeting,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final active = _controller.activeMeetings;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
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
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: c.accentSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.video_call_rounded,
                      color: c.accentStrong, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Start Video Meeting',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        widget.projectName,
                        style: TextStyle(fontSize: 12.5, color: c.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (active.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.accentSoft.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.accent.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: c.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            active.first.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: c.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Live now · ${active.first.participantCount} in call',
                            style: TextStyle(
                              fontSize: 12,
                              color: c.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _joinActiveMeeting(active.first),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.accent,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text(
                        'Join',
                        style: TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _startInstantMeeting(),
              style: TextStyle(color: c.textPrimary, fontSize: 14.5),
              decoration: InputDecoration(
                labelText: 'Meeting Title',
                filled: true,
                fillColor: c.pageBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: c.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: c.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: c.accent, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed:
                    _controller.isSubmitting ? null : _startInstantMeeting,
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: _controller.isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.video_call_rounded, size: 22),
                label: Text(
                  _controller.isSubmitting
                      ? 'Starting Meeting...'
                      : 'Start Instant Meeting',
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
