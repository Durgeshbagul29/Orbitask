import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/avatar.dart';

/// Local camera preview widget for the Meeting Lobby.
class LobbyCameraPreview extends StatelessWidget {
  final LocalVideoTrack? videoTrack;
  final bool cameraEnabled;
  final bool cameraPermissionGranted;
  final String userName;
  final String? avatarUrl;
  final String? avatarColor;
  final VoidCallback? onRequestPermission;

  const LobbyCameraPreview({
    super.key,
    required this.videoTrack,
    required this.cameraEnabled,
    required this.cameraPermissionGranted,
    required this.userName,
    this.avatarUrl,
    this.avatarColor,
    this.onRequestPermission,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.border.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (cameraEnabled && videoTrack != null)
            VideoTrackRenderer(
              videoTrack!,
            )
          else
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                UserAvatar(
                  name: userName,
                  avatarUrl: avatarUrl,
                  avatarColor: avatarColor,
                  size: 84,
                ),
                const SizedBox(height: 14),
                Text(
                  cameraPermissionGranted
                      ? 'Camera is off'
                      : 'Camera permission needed for video',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (!cameraPermissionGranted && onRequestPermission != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: OutlinedButton.icon(
                      onPressed: onRequestPermission,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white38),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      icon: const Icon(Icons.videocam_outlined, size: 18),
                      label: const Text('Allow Camera'),
                    ),
                  ),
              ],
            ),
          Positioned(
            left: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                userName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
