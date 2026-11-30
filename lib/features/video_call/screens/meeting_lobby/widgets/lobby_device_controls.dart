import 'package:flutter/material.dart';

import '../../../services/call_audio_service.dart';
import 'audio_device_selector.dart';
import 'camera_switch_button.dart';
import 'lobby_camera_control.dart';
import 'lobby_microphone_control.dart';

/// Groups microphone, camera, camera switch, and audio device controls in the Lobby.
class LobbyDeviceControls extends StatelessWidget {
  final bool micEnabled;
  final bool cameraEnabled;
  final bool micPermissionGranted;
  final bool cameraPermissionGranted;
  final CallAudioService audioService;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleCamera;
  final VoidCallback onSwitchCamera;

  const LobbyDeviceControls({
    super.key,
    required this.micEnabled,
    required this.cameraEnabled,
    required this.micPermissionGranted,
    required this.cameraPermissionGranted,
    required this.audioService,
    required this.onToggleMic,
    required this.onToggleCamera,
    required this.onSwitchCamera,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LobbyMicrophoneControl(
              enabled: micEnabled,
              permissionGranted: micPermissionGranted,
              onToggle: onToggleMic,
            ),
            const SizedBox(width: 18),
            LobbyCameraControl(
              enabled: cameraEnabled,
              permissionGranted: cameraPermissionGranted,
              onToggle: onToggleCamera,
            ),
            const SizedBox(width: 18),
            CameraSwitchButton(
              enabled: cameraEnabled,
              onSwitch: onSwitchCamera,
            ),
          ],
        ),
        const SizedBox(height: 14),
        AudioDeviceSelector(audioService: audioService),
      ],
    );
  }
}
