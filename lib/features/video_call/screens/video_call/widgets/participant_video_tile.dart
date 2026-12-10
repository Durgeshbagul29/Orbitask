import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import 'active_speaker_indicator.dart';
import 'participant_avatar.dart';

/// Individual participant video/avatar tile with speaker border, mute, pin, full-screen & hand-raise badges.
class ParticipantVideoTile extends StatelessWidget {
  final Participant participant;
  final String displayName;
  final String? avatarUrl;
  final String? avatarColor;
  final bool isSpeaking;
  final bool isHandRaised;
  final bool isScreenSharing;
  final bool isLocal;
  final bool isPinned;
  final bool isFullScreen;
  final bool isCompact;
  final VoidCallback? onTogglePin;
  final VoidCallback? onToggleFullScreen;

  const ParticipantVideoTile({
    super.key,
    required this.participant,
    required this.displayName,
    this.avatarUrl,
    this.avatarColor,
    this.isSpeaking = false,
    this.isHandRaised = false,
    this.isScreenSharing = false,
    this.isLocal = false,
    this.isPinned = false,
    this.isFullScreen = false,
    this.isCompact = false,
    this.onTogglePin,
    this.onToggleFullScreen,
  });

  TrackPublication? get _cameraPublication {
    for (final pub in participant.videoTrackPublications) {
      if (pub.source == TrackSource.camera) return pub;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final camPub = _cameraPublication;
    final hasVideo = camPub != null && camPub.track != null && !camPub.muted;
    final isMuted = !participant.isMicrophoneEnabled();

    final borderColor = isSpeaking
        ? const Color(0xFF34D399)
        : isPinned
            ? c.accent
            : Colors.white.withValues(alpha: 0.12);

    return GestureDetector(
      onDoubleTap: onToggleFullScreen,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(isFullScreen ? 0 : 18),
          border: isFullScreen
              ? null
              : Border.all(
                  color: borderColor,
                  width: isSpeaking ? 2.5 : (isPinned ? 2.0 : 1),
                ),
          boxShadow: isSpeaking && !isFullScreen
              ? [
                  BoxShadow(
                    color: const Color(0xFF34D399).withValues(alpha: 0.28),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasVideo)
              VideoTrackRenderer(
                camPub.track as VideoTrack,
              )
            else
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                  ),
                ),
                child: Center(
                  child: ParticipantAvatar(
                    name: displayName,
                    avatarUrl: avatarUrl,
                    avatarColor: avatarColor,
                    size: isCompact ? 46 : (isFullScreen ? 96 : 68),
                  ),
                ),
              ),

            // Active speaker / Screen sharing / Pinned badge (top-left)
            if (isSpeaking || isScreenSharing || isPinned)
              Positioned(
                top: isCompact ? 6 : 10,
                left: isCompact ? 6 : 10,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSpeaking)
                      ActiveSpeakerIndicator(
                        isSpeaking: isSpeaking,
                        compact: true,
                      ),
                    if (isPinned) ...[
                      if (isSpeaking) const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: c.accent.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.push_pin_rounded,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ],
                    if (isScreenSharing) ...[
                      if (isSpeaking || isPinned) const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF10B981).withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.present_to_all_rounded,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

            // Top-right action buttons (Hand raised + Pin + Full Screen)
            Positioned(
              top: isCompact ? 6 : 10,
              right: isCompact ? 6 : 10,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isHandRaised) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.front_hand_rounded,
                              color: Colors.white, size: 12),
                          if (!isCompact) ...[
                            const SizedBox(width: 4),
                            const Text(
                              'Hand',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (!isCompact && onTogglePin != null)
                    _TileActionIcon(
                      tooltip: isPinned ? 'Unpin participant' : 'Pin participant',
                      icon: isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      active: isPinned,
                      activeColor: c.accent,
                      onTap: onTogglePin!,
                    ),
                  if (!isCompact &&
                      onTogglePin != null &&
                      onToggleFullScreen != null)
                    const SizedBox(width: 6),
                  if (!isCompact && onToggleFullScreen != null)
                    _TileActionIcon(
                      tooltip: isFullScreen
                          ? 'Exit full screen'
                          : 'View full screen',
                      icon: isFullScreen
                          ? Icons.fullscreen_exit_rounded
                          : Icons.fullscreen_rounded,
                      active: isFullScreen,
                      activeColor: c.accent,
                      onTap: onToggleFullScreen!,
                    ),
                ],
              ),
            ),

            // Name + Mute indicator (bottom-left)
            Positioned(
              left: isCompact ? 6 : 10,
              right: isCompact ? 6 : 10,
              bottom: isCompact ? 6 : 10,
              child: Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 7 : 9,
                        vertical: isCompact ? 3 : 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isMuted) ...[
                            Icon(Icons.mic_off_rounded,
                                color: const Color(0xFFEF4444),
                                size: isCompact ? 11 : 13),
                            const SizedBox(width: 4),
                          ],
                          Flexible(
                            child: Text(
                              isLocal ? '$displayName (You)' : displayName,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isCompact ? 10.5 : 12,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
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
}

class _TileActionIcon extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _TileActionIcon({
    required this.tooltip,
    required this.icon,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active
            ? activeColor.withValues(alpha: 0.9)
            : Colors.black.withValues(alpha: 0.55),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, color: Colors.white, size: 15),
          ),
        ),
      ),
    );
  }
}
