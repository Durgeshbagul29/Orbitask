import 'package:flutter/material.dart';
import 'package:projectchat/data/widgets/avatar.dart';

/// Camera-off placeholder avatar for a video call participant tile.
class ParticipantAvatar extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final String? avatarColor;
  final double size;

  const ParticipantAvatar({
    super.key,
    required this.name,
    this.avatarUrl,
    this.avatarColor,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    return UserAvatar(
      name: name,
      avatarUrl: avatarUrl,
      avatarColor: avatarColor,
      size: size,
    );
  }
}
