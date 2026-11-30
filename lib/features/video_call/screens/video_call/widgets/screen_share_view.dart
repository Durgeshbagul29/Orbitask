import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';

/// Prominent presentation view when a participant is sharing their screen.
class ScreenShareView extends StatelessWidget {
  final Participant presenter;
  final TrackPublication publication;
  final bool isLocalPresenter;
  final VoidCallback? onStopSharing;

  const ScreenShareView({
    super.key,
    required this.presenter,
    required this.publication,
    required this.isLocalPresenter,
    this.onStopSharing,
  });

  @override
  Widget build(BuildContext context) {
    final name = presenter.name.isNotEmpty ? presenter.name : 'Participant';
    final track = publication.track;

    return Container(
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (isLocalPresenter)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.screen_share_rounded,
                      color: Color(0xFF10B981), size: 52),
                  const SizedBox(height: 12),
                  const Text(
                    'You are sharing your screen',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (onStopSharing != null)
                    ElevatedButton.icon(
                      onPressed: onStopSharing,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      icon: const Icon(Icons.stop_screen_share_rounded,
                          size: 18),
                      label: const Text('Stop Sharing'),
                    ),
                ],
              ),
            )
          else if (track is VideoTrack)
            InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.0,
              child: VideoTrackRenderer(
                track,
              ),
            )
          else
            const Center(
              child: CircularProgressIndicator(color: Colors.white70),
            ),

          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.present_to_all_rounded,
                      color: Color(0xFF10B981), size: 15),
                  const SizedBox(width: 6),
                  Text(
                    isLocalPresenter
                        ? 'Your screen'
                        : '$name is presenting',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
