import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import 'active_speaker_indicator.dart';
import 'participant_avatar.dart';

/// Individual participant video/avatar tile with speaker border, mute & hand-raise badges.
class ParticipantVideoTile extends StatelessWidget {
  final Participant participant;
  final String displayName;
  final String? avatarUrl;
  final String? avatarColor;
  final bool isSpeaking;
  final bool isHandRaised;
  final bool isScreenSharing;
  final bool isLocal;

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

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSpeaking ? c.accent : Colors.white.withValues(alpha: 0.1),
          width: isSpeaking ? 2.5 : 1,
        ),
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
            Center(
              child: ParticipantAvatar(
                name: displayName,
                avatarUrl: avatarUrl,
                avatarColor: avatarColor,
                size: 68,
              ),
            ),

          // Active speaker / Screen sharing badge (top-left)
          if (isSpeaking || isScreenSharing)
            Positioned(
              top: 10,
              left: 10,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ActiveSpeakerIndicator(
                    isSpeaking: isSpeaking,
                    compact: true,
                  ),
                  if (isScreenSharing) ...[
                    if (isSpeaking) const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.present_to_all_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),

          // Hand raised badge (top-right)
          if (isHandRaised)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.front_hand_rounded,
                        color: Colors.white, size: 13),
                    SizedBox(width: 4),
                    Text(
                      'Hand',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Name + Mute indicator (bottom-left)
          Positioned(
            left: 10,
            right: 10,
            bottom: 10,
            child: Row(
              children: [
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isMuted) ...[
                          const Icon(Icons.mic_off_rounded,
                              color: Color(0xFFEF4444), size: 13),
                          const SizedBox(width: 5),
                        ],
                        Flexible(
                          child: Text(
                            isLocal ? '$displayName (You)' : displayName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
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
    );
  }
}
