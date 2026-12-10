import 'package:flutter/material.dart';

import '../../../controllers/call_connection_controller.dart';
import 'call_timer.dart';
import 'connection_status_indicator.dart';

/// Top header bar displaying meeting title, status, timer, participant count, & connection status.
class MeetingTopBar extends StatelessWidget {
  final String title;
  final String? statusLabel;
  final Duration elapsed;
  final int participantCount;
  final CallConnectionStatus connectionStatus;
  final VoidCallback onAudioRouteTap;
  final VoidCallback? onSettingsTap;

  const MeetingTopBar({
    super.key,
    required this.title,
    this.statusLabel,
    required this.elapsed,
    required this.participantCount,
    required this.connectionStatus,
    required this.onAudioRouteTap,
    this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.72),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        children: [
          const Tooltip(
            message: 'Encrypted LiveKit Meeting',
            child: Icon(
              Icons.verified_user_rounded,
              color: Color(0xFF10B981),
              size: 18,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (statusLabel != null && statusLabel!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          statusLabel!,
                          style: const TextStyle(
                            color: Color(0xFF34D399),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    CallTimer(elapsed: elapsed),
                    ConnectionStatusIndicator(status: connectionStatus),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.people_outline_rounded,
                              color: Colors.white70, size: 13),
                          const SizedBox(width: 4),
                          Text(
                            '$participantCount',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Audio Output',
            onPressed: onAudioRouteTap,
            icon: const Icon(Icons.volume_up_rounded,
                color: Colors.white, size: 22),
          ),
          if (onSettingsTap != null)
            IconButton(
              tooltip: 'Meeting Settings',
              onPressed: onSettingsTap,
              icon: const Icon(Icons.tune_rounded,
                  color: Colors.white, size: 21),
            ),
        ],
      ),
    );
  }
}
