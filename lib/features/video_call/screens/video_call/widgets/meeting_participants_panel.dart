import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/data/widgets/avatar.dart';

import '../../../controllers/video_call_controller.dart';

/// Bottom sheet showing live participants, mic/cam/hand states, host badges, and kick action.
class MeetingParticipantsPanel extends StatelessWidget {
  final VideoCallController controller;

  const MeetingParticipantsPanel({super.key, required this.controller});

  static void show(BuildContext context, VideoCallController controller) {
    final c = context.colors;
    controller.refreshParticipants();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.88,
        builder: (_, scrollCtrl) => AnimatedBuilder(
          animation: controller,
          builder: (_, __) => MeetingParticipantsPanel(controller: controller),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final participants = controller.livekitParticipants;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: c.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: Row(
              children: [
                Text(
                  'Participants (${participants.length})',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: c.border.withValues(alpha: 0.6)),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: participants.length,
              itemBuilder: (ctx, index) {
                final p = participants[index];
                final meta = controller.backendMetaFor(p);
                final isLocal = p is LocalParticipant;
                final name =
                    meta?.name ?? (p.name.isNotEmpty ? p.name : 'Participant');
                final isHost = meta?.isHost == true ||
                    (controller.meeting?.hostId != null &&
                        meta?.userId == controller.meeting?.hostId);
                final isCoHost = meta?.isCoHost == true;
                final micOn = p.isMicrophoneEnabled();
                final camOn = p.isCameraEnabled();
                final sharing = controller.isParticipantScreenSharing(p);
                final handRaised = controller.isParticipantHandRaised(p);
                final isSpeaking = controller.isParticipantSpeaking(p);
                final isPinned = controller.isParticipantPinned(p);
                final canKick =
                    controller.canKickParticipants && !isLocal && !isHost && meta != null;

                return ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSpeaking
                            ? const Color(0xFF34D399)
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: UserAvatar(
                      name: name,
                      avatarUrl: meta?.avatarUrl,
                      avatarColor: meta?.avatarColor,
                      size: 40,
                    ),
                  ),
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(
                          isLocal ? '$name (You)' : name,
                          style: TextStyle(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isHost || isCoHost) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: c.accentSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            isHost ? 'Host' : 'Co-host',
                            style: TextStyle(
                              color: c.accentStrong,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isSpeaking)
                        const Padding(
                          padding: EdgeInsets.only(right: 6),
                          child: Icon(Icons.graphic_eq_rounded,
                              color: Color(0xFF34D399), size: 18),
                        ),
                      if (sharing)
                        const Padding(
                          padding: EdgeInsets.only(right: 6),
                          child: Icon(Icons.present_to_all_rounded,
                              color: Color(0xFF10B981), size: 18),
                        ),
                      if (handRaised)
                        const Padding(
                          padding: EdgeInsets.only(right: 6),
                          child: Icon(Icons.front_hand_rounded,
                              color: Color(0xFFF59E0B), size: 18),
                        ),
                      Icon(
                        micOn ? Icons.mic_rounded : Icons.mic_off_rounded,
                        size: 19,
                        color: micOn ? c.accent : c.danger,
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        camOn
                            ? Icons.videocam_rounded
                            : Icons.videocam_off_rounded,
                        size: 19,
                        color: camOn ? c.accent : c.textMuted,
                      ),
                      IconButton(
                        tooltip: isPinned ? 'Unpin' : 'Pin participant',
                        icon: Icon(
                          isPinned
                              ? Icons.push_pin_rounded
                              : Icons.push_pin_outlined,
                          size: 18,
                          color: isPinned ? c.accent : c.textMuted,
                        ),
                        onPressed: () {
                          controller.togglePinParticipant(p);
                        },
                      ),
                      if (canKick)
                        IconButton(
                          tooltip: 'Remove participant',
                          icon: Icon(Icons.person_remove_outlined,
                              size: 19, color: c.danger),
                          onPressed: () async {
                            try {
                              await controller.kickParticipant(meta.userId);
                              AppToast.success('$name removed from meeting.');
                            } catch (e) {
                              AppToast.error(e.toString());
                            }
                          },
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
