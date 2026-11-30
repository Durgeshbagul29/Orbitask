import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Animated active speaker badge shown on speaking participant tiles or header stage.
class ActiveSpeakerIndicator extends StatefulWidget {
  final bool isSpeaking;
  final String? speakerName;
  final bool compact;

  const ActiveSpeakerIndicator({
    super.key,
    required this.isSpeaking,
    this.speakerName,
    this.compact = false,
  });

  @override
  State<ActiveSpeakerIndicator> createState() => _ActiveSpeakerIndicatorState();
}

class _ActiveSpeakerIndicatorState extends State<ActiveSpeakerIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.isSpeaking) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant ActiveSpeakerIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSpeaking && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.isSpeaking && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isSpeaking) return const SizedBox.shrink();
    final c = context.colors;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) {
        final scale = 0.85 + (_pulse.value * 0.25);
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 7 : 10,
            vertical: widget.compact ? 4 : 5,
          ),
          decoration: BoxDecoration(
            color: c.accent.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: c.accent.withValues(alpha: 0.35),
                blurRadius: 8,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.scale(
                scale: scale,
                child: const Icon(
                  Icons.graphic_eq_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
              if (!widget.compact &&
                  widget.speakerName != null &&
                  widget.speakerName!.isNotEmpty) ...[
                const SizedBox(width: 5),
                Text(
                  widget.speakerName!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
