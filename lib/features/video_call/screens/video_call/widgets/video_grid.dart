import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';

import '../../../controllers/video_call_controller.dart';
import 'participant_video_tile.dart';

/// Adaptive Google Meet-style participant video grid.
/// Supports full-screen, pinned spotlight + strip, 1 (full), 2 (split),
/// 3-4 (2x2), 5-6 (3x2 / 2x3), and 7+ (scrollable grid).
class VideoGrid extends StatelessWidget {
  final VideoCallController controller;

  const VideoGrid({super.key, required this.controller});

  Widget _buildTile(
    Participant p, {
    bool isPinned = false,
    bool isFullScreen = false,
    bool isCompact = false,
  }) {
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
      isPinned: isPinned,
      isFullScreen: isFullScreen,
      isCompact: isCompact,
      onTogglePin: () => controller.togglePinParticipant(p),
      onToggleFullScreen: () => controller.toggleFullScreen(p),
    );
  }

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

    // 1. Full-screen view takes priority
    final fullScreen = controller.fullScreenParticipant;
    if (fullScreen != null) {
      return _buildTile(
        fullScreen,
        isPinned: controller.isParticipantPinned(fullScreen),
        isFullScreen: true,
      );
    }

    // Keep local participant last when > 2 to avoid jittering when speakers switch
    if (participants.length > 2) {
      participants.sort((a, b) {
        if (a is LocalParticipant && b is! LocalParticipant) return 1;
        if (b is LocalParticipant && a is! LocalParticipant) return -1;
        return 0;
      });
    }

    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    // 2. Pinned participant spotlight + strip
    final pinned = controller.pinnedParticipant;
    if (pinned != null && participants.length > 1) {
      final others =
          participants.where((p) => p.identity != pinned.identity).toList();
      if (isLandscape) {
        return Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: _buildTile(pinned, isPinned: true),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 148,
                child: ListView.separated(
                  itemCount: others.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => SizedBox(
                    height: 112,
                    child: GestureDetector(
                      onTap: () => controller.togglePinParticipant(others[i]),
                      child: _buildTile(others[i], isCompact: true),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Expanded(
              child: _buildTile(pinned, isPinned: true),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 116,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: others.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => SizedBox(
                  width: 132,
                  child: GestureDetector(
                    onTap: () => controller.togglePinParticipant(others[i]),
                    child: _buildTile(others[i], isCompact: true),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // 3. 1 participant: large video view
    if (participants.length == 1) {
      return Padding(
        padding: const EdgeInsets.all(10),
        child: _buildTile(
          participants.first,
          isPinned: controller.isParticipantPinned(participants.first),
        ),
      );
    }

    // 4. 2 participants: balanced split
    if (participants.length == 2) {
      return Padding(
        padding: const EdgeInsets.all(10),
        child: isLandscape
            ? Row(
                children: [
                  Expanded(child: _buildTile(participants[0])),
                  const SizedBox(width: 8),
                  Expanded(child: _buildTile(participants[1])),
                ],
              )
            : Column(
                children: [
                  Expanded(child: _buildTile(participants[0])),
                  const SizedBox(height: 8),
                  Expanded(child: _buildTile(participants[1])),
                ],
              ),
      );
    }

    // 5. 3–6 participants: responsive non-scrolling grid fitted to viewport
    if (participants.length <= 6) {
      final crossAxisCount = isLandscape
          ? (participants.length <= 4 ? 2 : 3)
          : 2;
      final rows = (participants.length / crossAxisCount).ceil();

      return Padding(
        padding: const EdgeInsets.all(10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth =
                (constraints.maxWidth - (crossAxisCount - 1) * 8) /
                    crossAxisCount;
            final itemHeight =
                (constraints.maxHeight - (rows - 1) * 8) / rows;
            final aspectRatio =
                itemHeight > 0 ? itemWidth / itemHeight : 0.75;
            return GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: aspectRatio.clamp(0.45, 2.2),
              ),
              itemCount: participants.length,
              itemBuilder: (_, i) => _buildTile(participants[i]),
            );
          },
        ),
      );
    }

    // 6. 7+ participants: scrollable responsive grid
    return Padding(
      padding: const EdgeInsets.all(10),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isLandscape ? 3 : 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: isLandscape ? 1.25 : 0.78,
        ),
        itemCount: participants.length,
        itemBuilder: (_, i) => _buildTile(participants[i]),
      ),
    );
  }
}
