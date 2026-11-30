import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/avatar.dart';

/// Multi-ring pulsing radar animation around the caller avatar.
class IncomingCallAvatar extends StatefulWidget {
  final String hostName;
  final String? hostAvatarUrl;
  final String? hostAvatarColor;

  const IncomingCallAvatar({
    super.key,
    required this.hostName,
    this.hostAvatarUrl,
    this.hostAvatarColor,
  });

  @override
  State<IncomingCallAvatar> createState() => _IncomingCallAvatarState();
}

class _IncomingCallAvatarState extends State<IncomingCallAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Widget _buildRippleRing(double progress, Color color) {
    final scale = 1.0 + (progress * 0.55);
    final opacity = (1.0 - progress).clamp(0.0, 1.0) * 0.42;
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 122,
        height: 122,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: color.withValues(alpha: opacity),
            width: 2.2,
          ),
          color: color.withValues(alpha: opacity * 0.25),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.accent;

    return SizedBox(
      width: 186,
      height: 186,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, __) {
              final p1 = _pulse.value;
              final p2 = (_pulse.value + 0.5) % 1.0;
              return Stack(
                alignment: Alignment.center,
                children: [
                  _buildRippleRing(p1, accent),
                  _buildRippleRing(p2, accent),
                ],
              );
            },
          ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.14),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.28),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: UserAvatar(
              name: widget.hostName,
              avatarUrl: widget.hostAvatarUrl,
              avatarColor: widget.hostAvatarColor,
              size: 108,
            ),
          ),
        ],
      ),
    );
  }
}
