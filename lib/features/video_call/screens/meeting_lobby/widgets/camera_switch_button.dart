import 'package:flutter/material.dart';

/// Camera front/rear switch button for the Meeting Lobby.
class CameraSwitchButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onSwitch;

  const CameraSwitchButton({
    super.key,
    required this.enabled,
    required this.onSwitch,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Switch camera',
      child: InkWell(
        onTap: enabled ? onSwitch : null,
        borderRadius: BorderRadius.circular(32),
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: enabled ? const Color(0xFF1F2937) : const Color(0xFF1F2937).withValues(alpha: 0.4),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24),
          ),
          child: Icon(
            Icons.cameraswitch_rounded,
            color: enabled ? Colors.white : Colors.white38,
            size: 23,
          ),
        ),
      ),
    );
  }
}
