import 'package:flutter/material.dart';

/// Microphone toggle button for the Meeting Lobby.
class LobbyMicrophoneControl extends StatelessWidget {
  final bool enabled;
  final bool permissionGranted;
  final VoidCallback onToggle;

  const LobbyMicrophoneControl({
    super.key,
    required this.enabled,
    required this.permissionGranted,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = enabled ? const Color(0xFF1F2937) : const Color(0xFFDC2626);
    return Tooltip(
      message: enabled ? 'Mute microphone' : 'Unmute microphone',
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(32),
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: activeColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: enabled ? Colors.white24 : Colors.redAccent,
            ),
          ),
          child: Icon(
            enabled ? Icons.mic_rounded : Icons.mic_off_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}
