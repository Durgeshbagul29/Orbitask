import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Responsive Google Meet-style bottom control bar.
/// Keeps essential controls visible and groups secondary actions into More Options on narrow screens.
class MeetingControlBar extends StatelessWidget {
  final bool micEnabled;
  final bool cameraEnabled;
  final bool screenShareEnabled;
  final bool handRaised;
  final int participantCount;
  final bool canEndForEveryone;
  final bool isLeaving;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleCamera;
  final VoidCallback onSwitchCamera;
  final VoidCallback onToggleScreenShare;
  final VoidCallback onToggleHandRaise;
  final VoidCallback onOpenReactions;
  final VoidCallback onOpenParticipants;
  final VoidCallback onOpenChat;
  final VoidCallback onOpenMore;
  final VoidCallback onLeave;
  final VoidCallback? onEndForEveryone;

  const MeetingControlBar({
    super.key,
    required this.micEnabled,
    required this.cameraEnabled,
    required this.screenShareEnabled,
    required this.handRaised,
    required this.participantCount,
    this.canEndForEveryone = false,
    this.isLeaving = false,
    required this.onToggleMic,
    required this.onToggleCamera,
    required this.onSwitchCamera,
    required this.onToggleScreenShare,
    required this.onToggleHandRaise,
    required this.onOpenReactions,
    required this.onOpenParticipants,
    required this.onOpenChat,
    required this.onOpenMore,
    required this.onLeave,
    this.onEndForEveryone,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final width = MediaQuery.of(context).size.width;
    final isCompact = width < 400;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827).withValues(alpha: 0.94),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Distinct Leave button
              _ControlBtn(
                tooltip: 'Leave meeting',
                icon: Icons.call_end_rounded,
                bgColor: const Color(0xFFDC2626),
                iconColor: Colors.white,
                onTap: isLeaving ? () {} : onLeave,
                width: 54,
              ),
              if (canEndForEveryone && onEndForEveryone != null) ...[
                const SizedBox(width: 8),
                _ControlBtn(
                  tooltip: 'End meeting for everyone',
                  icon: Icons.power_settings_new_rounded,
                  bgColor: const Color(0xFF7F1D1D),
                  iconColor: const Color(0xFFFCA5A5),
                  onTap: isLeaving ? () {} : onEndForEveryone!,
                ),
              ],
              const SizedBox(width: 10),
              _ControlBtn(
                tooltip: micEnabled ? 'Mute microphone' : 'Unmute microphone',
                icon: micEnabled ? Icons.mic_rounded : Icons.mic_off_rounded,
                bgColor: micEnabled
                    ? const Color(0xFF1F2937)
                    : const Color(0xFFDC2626).withValues(alpha: 0.25),
                iconColor: micEnabled ? Colors.white : const Color(0xFFFCA5A5),
                onTap: onToggleMic,
              ),
              const SizedBox(width: 10),
              _ControlBtn(
                tooltip: cameraEnabled ? 'Turn off camera' : 'Turn on camera',
                icon: cameraEnabled
                    ? Icons.videocam_rounded
                    : Icons.videocam_off_rounded,
                bgColor: cameraEnabled
                    ? const Color(0xFF1F2937)
                    : const Color(0xFFDC2626).withValues(alpha: 0.25),
                iconColor:
                    cameraEnabled ? Colors.white : const Color(0xFFFCA5A5),
                onTap: onToggleCamera,
              ),
              const SizedBox(width: 10),
              if (!isCompact) ...[
                _ControlBtn(
                  tooltip: 'Switch camera',
                  icon: Icons.cameraswitch_rounded,
                  bgColor: const Color(0xFF1F2937),
                  iconColor: cameraEnabled ? Colors.white : Colors.white38,
                  onTap: cameraEnabled ? onSwitchCamera : () {},
                ),
                const SizedBox(width: 10),
                _ControlBtn(
                  tooltip:
                      screenShareEnabled ? 'Stop sharing' : 'Share screen',
                  icon: screenShareEnabled
                      ? Icons.stop_screen_share_rounded
                      : Icons.screen_share_rounded,
                  bgColor: screenShareEnabled
                      ? c.accent
                      : const Color(0xFF1F2937),
                  iconColor: Colors.white,
                  onTap: onToggleScreenShare,
                ),
                const SizedBox(width: 10),
              ],
              _ControlBtn(
                tooltip: handRaised ? 'Lower hand' : 'Raise hand',
                icon: Icons.front_hand_rounded,
                bgColor: handRaised
                    ? const Color(0xFFF59E0B)
                    : const Color(0xFF1F2937),
                iconColor: Colors.white,
                onTap: onToggleHandRaise,
              ),
              const SizedBox(width: 10),
              _ControlBtn(
                tooltip: 'Reactions',
                icon: Icons.emoji_emotions_outlined,
                bgColor: const Color(0xFF1F2937),
                iconColor: Colors.white,
                onTap: onOpenReactions,
              ),
              const SizedBox(width: 10),
              _ControlBtn(
                tooltip: 'Participants ($participantCount)',
                icon: Icons.people_outline_rounded,
                bgColor: const Color(0xFF1F2937),
                iconColor: Colors.white,
                onTap: onOpenParticipants,
              ),
              const SizedBox(width: 10),
              _ControlBtn(
                tooltip: 'In-call chat',
                icon: Icons.chat_bubble_outline_rounded,
                bgColor: const Color(0xFF1F2937),
                iconColor: Colors.white,
                onTap: onOpenChat,
              ),
              const SizedBox(width: 10),
              _ControlBtn(
                tooltip: 'More options',
                icon: Icons.more_vert_rounded,
                bgColor: const Color(0xFF1F2937),
                iconColor: Colors.white,
                onTap: onOpenMore,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ControlBtn extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;
  final double width;

  const _ControlBtn({
    required this.tooltip,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.onTap,
    this.width = 46,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: width,
          height: 46,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(24),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
  }
}
