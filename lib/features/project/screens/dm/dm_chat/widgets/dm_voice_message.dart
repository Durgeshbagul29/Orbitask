import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../../models/dm_message_model.dart';

/// WhatsApp-style Voice Message Player Bubble
class DmVoiceMessage extends StatefulWidget {
  final DmMessageModel message;
  final bool isMe;

  const DmVoiceMessage({
    super.key,
    required this.message,
    required this.isMe,
  });

  @override
  State<DmVoiceMessage> createState() => _DmVoiceMessageState();
}

class _DmVoiceMessageState extends State<DmVoiceMessage> {
  bool _isPlaying = false;
  double _progress = 0.0;

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _progress = 0.35;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isMe = widget.isMe;
    final duration = widget.message.voiceDuration;

    final primaryColor = isMe ? c.chatBubbleSendText : c.accent;
    final mutedColor = isMe
        ? c.chatBubbleSendText.withValues(alpha: 0.75)
        : c.textMuted;
    final trackColor = isMe
        ? c.chatBubbleSendText.withValues(alpha: 0.25)
        : c.border;

    return Container(
      constraints: const BoxConstraints(maxWidth: 240),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Play/Pause Button
          GestureDetector(
            onTap: _togglePlay,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isMe
                    ? primaryColor.withValues(alpha: 0.14)
                    : c.accentSoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: primaryColor.withValues(alpha: 0.28),
                  width: 1.2,
                ),
              ),
              child: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 20,
                color: primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Waveform bars simulation
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: List.generate(18, (index) {
                    final heights = [
                      12.0,
                      18.0,
                      8.0,
                      22.0,
                      16.0,
                      10.0,
                      24.0,
                      14.0,
                      8.0,
                      20.0,
                      12.0,
                      18.0,
                      26.0,
                      10.0,
                      14.0,
                      20.0,
                      12.0,
                      8.0
                    ];
                    final barHeight = heights[index % heights.length];
                    final isPlayed = (index / 18) <= _progress;

                    return Expanded(
                      child: Container(
                        height: barHeight,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: isPlayed ? primaryColor : trackColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      duration,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.mic_rounded,
                      size: 13,
                      color: mutedColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
