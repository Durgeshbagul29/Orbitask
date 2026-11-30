import 'package:flutter/material.dart';

/// Caller name, meeting title, and live connection status for the incoming call overlay.
class IncomingCallDetails extends StatelessWidget {
  final String title;
  final String hostName;
  final String? statusText;

  const IncomingCallDetails({
    super.key,
    required this.title,
    required this.hostName,
    this.statusText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          hostName,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Sora',
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          statusText ?? 'Inviting you to join the meeting',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
