import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Accept and Decline action buttons for the Incoming Call overlay.
class IncomingCallActions extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final bool isAccepting;
  final bool isBusy;

  const IncomingCallActions({
    super.key,
    required this.onAccept,
    required this.onDecline,
    this.isAccepting = false,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        GestureDetector(
          onTap: isBusy ? null : onDecline,
          behavior: HitTestBehavior.opaque,
          child: Column(
            children: [
              AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: isBusy ? 0.45 : 1.0,
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC2626),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFDC2626).withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.call_end_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Decline',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: isBusy ? null : onAccept,
          behavior: HitTestBehavior.opaque,
          child: Column(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: c.accent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: c.accent.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: isAccepting
                    ? const SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.videocam_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
              ),
              const SizedBox(height: 10),
              Text(
                isAccepting ? 'Joining...' : 'Accept',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
