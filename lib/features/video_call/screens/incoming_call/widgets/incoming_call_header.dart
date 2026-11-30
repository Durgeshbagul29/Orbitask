import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Top header badge displaying call type and project name on the incoming call overlay.
class IncomingCallHeader extends StatelessWidget {
  final String projectName;
  final String callType;

  const IncomingCallHeader({
    super.key,
    required this.projectName,
    this.callType = 'Video Call',
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: c.accent.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: c.accent.withValues(alpha: 0.45),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                callType.toLowerCase().contains('audio')
                    ? Icons.call_rounded
                    : Icons.videocam_rounded,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 7),
              Text(
                'Incoming $callType',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.workspaces_outline,
                color: Colors.white70,
                size: 14,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  projectName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
