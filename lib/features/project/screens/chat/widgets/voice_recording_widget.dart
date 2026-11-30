import 'dart:async';
import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../services/audio_recording_service.dart';

/// WhatsApp-style recording bar shown at the bottom of the chat when recording.
///
/// Shows: 🗑 trash (cancel) | 🔴 Recording... | timer | ➤ send
///
/// Calls [onSend] with the recorded file path and duration string when the
/// user taps the send button. Calls [onCancel] on trash tap.
class VoiceRecordingWidget extends StatefulWidget {
  final VoidCallback onCancel;
  final void Function(String filePath, String duration) onSend;

  const VoiceRecordingWidget({
    super.key,
    required this.onCancel,
    required this.onSend,
  });

  @override
  State<VoiceRecordingWidget> createState() => _VoiceRecordingWidgetState();
}

class _VoiceRecordingWidgetState extends State<VoiceRecordingWidget>
    with SingleTickerProviderStateMixin {
  final AudioRecordingService _recorder = AudioRecordingService.instance;

  int _elapsedSeconds = 0;
  bool _isStopping = false;
  bool _startFailed = false;
  late AnimationController _dotController;
  late Animation<double> _dotAnim;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _dotAnim = CurvedAnimation(parent: _dotController, curve: Curves.easeInOut);

    _startRecording();
  }

  @override
  void dispose() {
    _dotController.dispose();
    _recorder.onTick = null;
    super.dispose();
  }

  Future<void> _startRecording() async {
    _recorder.onTick = (seconds) {
      if (mounted) setState(() => _elapsedSeconds = seconds);
    };

    final started = await _recorder.startRecording();
    if (!started && mounted) {
      setState(() => _startFailed = true);
      // Auto-cancel after a moment if permission denied
      Future.delayed(const Duration(milliseconds: 800), widget.onCancel);
    }
  }

  String get _timeLabel {
    final mm = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final ss = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  String get _durationLabel {
    final m = _elapsedSeconds ~/ 60;
    final s = _elapsedSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _handleCancel() async {
    _recorder.onTick = null;
    await _recorder.cancelRecording();
    widget.onCancel();
  }

  Future<void> _handleSend() async {
    if (_isStopping) return;
    setState(() => _isStopping = true);
    _recorder.onTick = null;

    final filePath = await _recorder.stopRecording();
    if (filePath == null || filePath.isEmpty) {
      widget.onCancel();
      return;
    }
    widget.onSend(filePath, _durationLabel);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (_startFailed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: c.dangerSoft,
          border: Border(top: BorderSide(color: c.border.withAlpha(60))),
        ),
        child: Row(
          children: [
            Icon(Icons.mic_off_rounded, color: c.danger, size: 18),
            const SizedBox(width: 8),
            Text(
              'Microphone permission required',
              style: TextStyle(color: c.danger, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border.withAlpha(80))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 6,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Cancel / Delete
            GestureDetector(
              onTap: _handleCancel,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: c.dangerSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.delete_outline_rounded,
                    color: c.danger, size: 20),
              ),
            ),
            const SizedBox(width: 12),

            // Recording indicator + timer
            Expanded(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: c.pageBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: c.border.withAlpha(100)),
                ),
                child: Row(
                  children: [
                    // Animated red dot
                    FadeTransition(
                      opacity: _dotAnim,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEF4444),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isStopping ? 'Processing...' : 'Recording...',
                      style: TextStyle(
                        color: c.textMuted,
                        fontSize: 13.5,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _timeLabel,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Send button
            GestureDetector(
              onTap: _isStopping ? null : _handleSend,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _isStopping ? c.accent.withAlpha(120) : c.accent,
                  shape: BoxShape.circle,
                ),
                child: _isStopping
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded,
                        color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
