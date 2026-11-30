import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import '../../../controllers/video_call_controller.dart';

/// More options bottom sheet (Audio output, Switch camera, Screen Share, End Call for All).
class MeetingMoreOptions {
  MeetingMoreOptions._();

  static void show(
    BuildContext context, {
    required VideoCallController controller,
    required VoidCallback onAudioOutput,
    required VoidCallback onToggleScreenShare,
    required VoidCallback onSwitchCamera,
    required VoidCallback onOpenSettings,
    required VoidCallback onEndForEveryone,
  }) {
    final c = context.colors;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.volume_up_rounded, color: c.accent),
                title: Text('Audio Output',
                    style: TextStyle(color: c.textPrimary)),
                onTap: () {
                  Navigator.pop(ctx);
                  onAudioOutput();
                },
              ),
              if (controller.cameraEnabled)
                ListTile(
                  leading: Icon(Icons.cameraswitch_rounded, color: c.accent),
                  title: Text('Switch Camera',
                      style: TextStyle(color: c.textPrimary)),
                  onTap: () {
                    Navigator.pop(ctx);
                    onSwitchCamera();
                  },
                ),
              ListTile(
                leading: Icon(
                  controller.screenShareEnabled
                      ? Icons.stop_screen_share_rounded
                      : Icons.screen_share_rounded,
                  color: controller.screenShareEnabled ? c.danger : c.accent,
                ),
                title: Text(
                  controller.screenShareEnabled
                      ? 'Stop Screen Share'
                      : 'Share Screen',
                  style: TextStyle(color: c.textPrimary),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  onToggleScreenShare();
                },
              ),
              ListTile(
                leading: Icon(Icons.tune_rounded, color: c.accent),
                title: Text('Meeting Settings',
                    style: TextStyle(color: c.textPrimary)),
                onTap: () {
                  Navigator.pop(ctx);
                  onOpenSettings();
                },
              ),
              if (controller.canEndForEveryone) ...[
                Divider(color: c.border.withValues(alpha: 0.6)),
                ListTile(
                  leading:
                      Icon(Icons.call_end_rounded, color: c.danger),
                  title: Text(
                    'End Meeting for Everyone',
                    style: TextStyle(
                      color: c.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    onEndForEveryone();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
