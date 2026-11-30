import 'package:flutter/material.dart';

import '../../../controllers/call_connection_controller.dart';

/// Live connection quality/status pill for the meeting header.
class ConnectionStatusIndicator extends StatelessWidget {
  final CallConnectionStatus status;

  const ConnectionStatusIndicator({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case CallConnectionStatus.connected:
        color = const Color(0xFF10B981);
        label = 'Connected';
        break;
      case CallConnectionStatus.connecting:
        color = const Color(0xFFF59E0B);
        label = 'Connecting';
        break;
      case CallConnectionStatus.reconnecting:
        color = const Color(0xFFF59E0B);
        label = 'Reconnecting';
        break;
      case CallConnectionStatus.disconnected:
        color = const Color(0xFF94A3B8);
        label = 'Disconnected';
        break;
      case CallConnectionStatus.failed:
        color = const Color(0xFFEF4444);
        label = 'Failed';
        break;
      case CallConnectionStatus.idle:
        color = const Color(0xFF94A3B8);
        label = 'Idle';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
