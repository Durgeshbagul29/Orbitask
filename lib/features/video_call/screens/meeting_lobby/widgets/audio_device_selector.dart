import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import '../../../services/call_audio_service.dart';

/// Audio output device selector button + bottom sheet for the Meeting Lobby.
class AudioDeviceSelector extends StatelessWidget {
  final CallAudioService audioService;

  const AudioDeviceSelector({
    super.key,
    required this.audioService,
  });

  IconData _iconForRoute(CallAudioRoute route) {
    switch (route) {
      case CallAudioRoute.bluetooth:
        return Icons.bluetooth_audio_rounded;
      case CallAudioRoute.wiredHeadset:
        return Icons.headset_rounded;
      case CallAudioRoute.earpiece:
        return Icons.hearing_rounded;
      case CallAudioRoute.speaker:
        return Icons.volume_up_rounded;
    }
  }

  String _labelForRoute(CallAudioRoute route) {
    switch (route) {
      case CallAudioRoute.bluetooth:
        return 'Bluetooth';
      case CallAudioRoute.wiredHeadset:
        return 'Headset';
      case CallAudioRoute.earpiece:
        return 'Phone';
      case CallAudioRoute.speaker:
        return 'Speaker';
    }
  }

  void _openSelector(BuildContext context) {
    final c = context.colors;
    audioService.refreshDevices();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => AnimatedBuilder(
        animation: audioService,
        builder: (_, __) {
          final devices = audioService.audioOutputs;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Audio Output',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (devices.isEmpty) ...[
                    ListTile(
                      leading: Icon(Icons.volume_up_rounded, color: c.accent),
                      title: const Text('Speakerphone'),
                      trailing: audioService.isSpeakerOn
                          ? Icon(Icons.check_rounded, color: c.accent)
                          : null,
                      onTap: () {
                        audioService.setSpeakerphone(true);
                        Navigator.pop(ctx);
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.hearing_rounded, color: c.textMuted),
                      title: const Text('Phone Earpiece'),
                      trailing: !audioService.isSpeakerOn
                          ? Icon(Icons.check_rounded, color: c.accent)
                          : null,
                      onTap: () {
                        audioService.setSpeakerphone(false);
                        Navigator.pop(ctx);
                      },
                    ),
                  ] else
                    ...devices.map((MediaDevice device) {
                      final isSelected =
                          audioService.selectedOutput?.deviceId ==
                              device.deviceId;
                      return ListTile(
                        leading: Icon(
                          device.label.toLowerCase().contains('bluetooth')
                              ? Icons.bluetooth_audio_rounded
                              : Icons.volume_up_rounded,
                          color: isSelected ? c.accent : c.textMuted,
                        ),
                        title: Text(
                          device.label.isNotEmpty
                              ? device.label
                              : 'Audio Device',
                          style: TextStyle(
                            color: c.textPrimary,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(Icons.check_rounded, color: c.accent)
                            : null,
                        onTap: () {
                          audioService.selectAudioOutput(device);
                          Navigator.pop(ctx);
                        },
                      );
                    }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedBuilder(
      animation: audioService,
      builder: (_, __) {
        final route = audioService.currentRoute;
        return OutlinedButton.icon(
          onPressed: () => _openSelector(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: c.textPrimary,
            side: BorderSide(color: c.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
          icon: Icon(_iconForRoute(route), size: 18, color: c.accent),
          label: Text(
            _labelForRoute(route),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        );
      },
    );
  }
}
