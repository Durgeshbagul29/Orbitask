import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';

import '../../../controllers/video_call_controller.dart';
import 'participant_video_tile.dart';

/// Adaptive Google Meet-style participant video grid.
/// Supports 1 (full), 2 (split), 3-4 (2x2), and 5+ (scrollable grid) with active-speaker priority.
class VideoGrid extends StatelessWidget {
  final VideoCallController controller;

  const VideoGrid({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final participants = List<Participant>.from(controller.livekitParticipants);
    if (participants.isEmpty) {
      return const Center(
        child: Text(
          'Waiting for participants...',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      );
    }

    // Prioritize active speakers first (keeping local last if > 2)
    participants.sort((a, b) {
      final aSpeak = controller.isParticipantSpeaking(a) ? 1 : 0;
      final bSpeak = controller.isParticipantSpeaking(b) ? 1 : 0;
      if (aSpeak != bSpeak) return bSpeak.compareTo(aSpeak);
      if (participants.length > 2) {
        if (a is LocalParticipant && b is! LocalParticipant) return 1;
        if (b is LocalParticipant && a is! LocalParticipant) return -1;
      }
      return 0;
    });

    Widget buildTile(Participant p) {
      final meta = controller.backendMetaFor(p);
      final name = meta?.name ?? (p.name.isNotEmpty ? p.name : 'Participant');
      return ParticipantVideoTile(
        key: ValueKey('tile_${p.sid}_${p.identity}'),
        participant: p,
        displayName: name,
        avatarUrl: meta?.avatarUrl,
        avatarColor: meta?.avatarColor,
        isSpeaking: controller.isParticipantSpeaking(p),
        isHandRaised: controller.isParticipantHandRaised(p),
        isScreenSharing: controller.isParticipantScreenSharing(p),
        isLocal: p is LocalParticipant,
      );
    }

    if (participants.length == 1) {
      return Padding(
        padding: const EdgeInsets.all(10),
        child: buildTile(participants.first),
      );
    }

    if (participants.length == 2) {
      final isLandscape =
          MediaQuery.of(context).orientation == Orientation.landscape;
      return Padding(
        padding: const EdgeInsets.all(10),
        child: isLandscape
            ? Row(
                children: [
                  Expanded(child: buildTile(participants[0])),
                  const SizedBox(width: 8),
                  Expanded(child: buildTile(participants[1])),
                ],
              )
            : Column(
                children: [
                  Expanded(child: buildTile(participants[0])),
                  const SizedBox(height: 8),
                  Expanded(child: buildTile(participants[1])),
                ],
              ),
      );
    }

    if (participants.length <= 4) {
      return Padding(
        padding: const EdgeInsets.all(10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - 8) / 2;
            final itemHeight = (constraints.maxHeight - 8) / 2;
            final aspectRatio =
                itemHeight > 0 ? itemWidth / itemHeight : 0.75;
            return GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: aspectRatio.clamp(0.5, 2.0),
              ),
              itemCount: participants.length,
              itemBuilder: (_, i) => buildTile(participants[i]),
            );
          },
        ),
      );
    }

    // 5+ participants: scrollable 2-column responsive grid
    return Padding(
      padding: const EdgeInsets.all(10),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.78,
        ),
        itemCount: participants.length,
        itemBuilder: (_, i) => buildTile(participants[i]),
      ),
    );
  }
}
