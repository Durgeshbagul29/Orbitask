import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';

import '../../../controllers/video_call_controller.dart';
import '../../../services/call_audio_service.dart';
import '../../../services/livekit_service.dart';

/// Interactive Meeting Settings sheet exposing real SDK/device controls:
/// camera selection, microphone selection, audio output, video quality,
/// screen-sharing status, and participant/connection info.
class MeetingSettingsPanel extends StatelessWidget {
  final VideoCallController controller;
  final VoidCallback onToggleScreenShare;

  const MeetingSettingsPanel({
    super.key,
    required this.controller,
    required this.onToggleScreenShare,
  });

  static Future<void> show(
    BuildContext context, {
    required VideoCallController controller,
    required VoidCallback onToggleScreenShare,
  }) {
    final c = context.colors;
    CallAudioService.instance.refreshDevices();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.9,
        builder: (_, scrollCtrl) => AnimatedBuilder(
          animation: Listenable.merge([
            controller,
            CallAudioService.instance,
          ]),
          builder: (_, __) => MeetingSettingsPanel(
            controller: controller,
            onToggleScreenShare: onToggleScreenShare,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final audioService = CallAudioService.instance;
    final cameras = audioService.videoInputs;
    final microphones = audioService.audioInputs;
    final audioOutputs = audioService.audioOutputs;
    final screenShare = controller.activeScreenShare;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: c.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, color: c.accent, size: 22),
                const SizedBox(width: 10),
                Text(
                  'Meeting Settings',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: c.textMuted),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: c.border.withValues(alpha: 0.6)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                // Meeting Info summary
                _sectionTitle(c, 'Meeting & Participants'),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.pageBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.border.withValues(alpha: 0.6)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.meeting?.title ?? controller.projectName,
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Host: ${controller.meeting?.hostName ?? 'Team Member'} · ${controller.participantCount} participant(s)',
                        style: TextStyle(color: c.textMuted, fontSize: 12.5),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.screen_share_rounded,
                            size: 16,
                            color: screenShare != null
                                ? const Color(0xFF10B981)
                                : c.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              screenShare != null
                                  ? (screenShare.participant is LocalParticipant
                                      ? 'You are currently sharing your screen'
                                      : '${controller.participantController.displayNameFor(screenShare.participant)} is sharing')
                                  : 'Screen sharing is off',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: c.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              onToggleScreenShare();
                            },
                            child: Text(
                              controller.screenShareEnabled ? 'Stop' : 'Share',
                              style: TextStyle(
                                color: controller.screenShareEnabled
                                    ? c.danger
                                    : c.accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),
                _sectionTitle(c, 'Video Quality'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: CallVideoQuality.values.map((q) {
                    final selected = controller.videoQuality == q;
                    return ChoiceChip(
                      label: Text(q.label),
                      selected: selected,
                      selectedColor: c.accentSoft,
                      labelStyle: TextStyle(
                        color: selected ? c.accentStrong : c.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 12.5,
                      ),
                      onSelected: (val) async {
                        if (!val || selected) return;
                        try {
                          await controller.setVideoQuality(q);
                          AppToast.info('Video quality set to ${q.label}.');
                        } catch (_) {
                          AppToast.error('Could not change video quality.');
                        }
                      },
                    );
                  }).toList(),
                ),

                if (cameras.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _sectionTitle(c, 'Camera Selection'),
                  ...cameras.map((cam) {
                    final selected =
                        controller.selectedVideoDeviceId == cam.deviceId;
                    return _deviceTile(
                      c: c,
                      icon: Icons.videocam_rounded,
                      label: cam.label.isNotEmpty ? cam.label : 'Camera',
                      selected: selected,
                      onTap: () async {
                        try {
                          await controller.selectVideoInput(cam);
                        } catch (_) {
                          AppToast.error('Unable to switch camera.');
                        }
                      },
                    );
                  }),
                ],

                if (microphones.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _sectionTitle(c, 'Microphone Selection'),
                  ...microphones.map((mic) {
                    final selected =
                        audioService.selectedInput?.deviceId == mic.deviceId;
                    return _deviceTile(
                      c: c,
                      icon: Icons.mic_rounded,
                      label: mic.label.isNotEmpty ? mic.label : 'Microphone',
                      selected: selected,
                      onTap: () async {
                        try {
                          await controller.selectAudioInput(mic);
                        } catch (_) {
                          AppToast.error('Unable to switch microphone.');
                        }
                      },
                    );
                  }),
                ],

                const SizedBox(height: 18),
                _sectionTitle(c, 'Audio Output'),
                if (audioOutputs.isEmpty) ...[
                  _deviceTile(
                    c: c,
                    icon: Icons.volume_up_rounded,
                    label: 'Speakerphone',
                    selected: audioService.isSpeakerOn,
                    onTap: () => audioService.setSpeakerphone(true),
                  ),
                  _deviceTile(
                    c: c,
                    icon: Icons.hearing_rounded,
                    label: 'Phone Earpiece',
                    selected: !audioService.isSpeakerOn,
                    onTap: () => audioService.setSpeakerphone(false),
                  ),
                ] else
                  ...audioOutputs.map((out) {
                    final selected =
                        audioService.selectedOutput?.deviceId == out.deviceId;
                    return _deviceTile(
                      c: c,
                      icon: out.label.toLowerCase().contains('bluetooth')
                          ? Icons.bluetooth_audio_rounded
                          : Icons.volume_up_rounded,
                      label: out.label.isNotEmpty ? out.label : 'Audio Output',
                      selected: selected,
                      onTap: () => audioService.selectAudioOutput(out),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(AppColors c, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Sora',
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: c.textMuted,
        ),
      ),
    );
  }

  Widget _deviceTile({
    required AppColors c,
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: selected ? c.accentSoft.withValues(alpha: 0.45) : c.pageBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? c.accent : c.border.withValues(alpha: 0.5),
        ),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(icon, color: selected ? c.accent : c.textMuted, size: 20),
        title: Text(
          label,
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        trailing: selected
            ? Icon(Icons.check_circle_rounded, color: c.accent, size: 19)
            : null,
        onTap: onTap,
      ),
    );
  }
}
