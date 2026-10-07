import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Service for voice note recording.
/// Uses the `record` package. Call [startRecording] / [stopRecording].
/// The recorded file is saved to a temp path and returned by [stopRecording].
class AudioRecordingService {
  AudioRecordingService._();
  static final AudioRecordingService instance = AudioRecordingService._();

  final AudioRecorder _recorder = AudioRecorder();

  bool _isRecording = false;
  DateTime? _startTime;
  Timer? _elapsedTimer;

  /// Whether a recording is currently active
  bool get isRecording => _isRecording;

  /// Elapsed seconds since recording started
  int get elapsedSeconds {
    if (_startTime == null) return 0;
    return DateTime.now().difference(_startTime!).inSeconds;
  }

  /// Human-readable duration string mm:ss
  String get elapsedFormatted {
    final s = elapsedSeconds;
    final mm = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  /// Callback fired every second while recording
  void Function(int seconds)? onTick;

  /// Starts a new recording.
  /// Returns false if permission is denied or already recording.
  Future<bool> startRecording() async {
    if (_isRecording) return false;

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      debugPrint('[AudioRecordingService] Microphone permission denied');
      return false;
    }

    try {
      final dir = await getTemporaryDirectory();

      // Prefer Opus in WebM container for voice notes (.webm)
      final supportsOpus =
          await _recorder.isEncoderSupported(AudioEncoder.opus);
      final encoder = supportsOpus ? AudioEncoder.opus : AudioEncoder.aacLc;
      final ext = supportsOpus ? 'webm' : 'm4a';
      final sampleRate = supportsOpus ? 48000 : 44100;
      final filePath =
          '${dir.path}/voice_note_${DateTime.now().millisecondsSinceEpoch}.$ext';

      await _recorder.start(
        RecordConfig(
          encoder: encoder,
          bitRate: 128000,
          sampleRate: sampleRate,
          numChannels: 1,
        ),
        path: filePath,
      );

      _isRecording = true;
      _startTime = DateTime.now();

      _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        onTick?.call(elapsedSeconds);
      });

      debugPrint(
          '[AudioRecordingService] Recording started: $filePath (encoder: $encoder)');
      return true;
    } catch (e) {
      debugPrint('[AudioRecordingService] Start error: $e');
      return false;
    }
  }

  /// Stops the recording and returns the file path, or null on failure.
  Future<String?> stopRecording() async {
    if (!_isRecording) return null;

    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _isRecording = false;

    try {
      final path = await _recorder.stop();
      _startTime = null;
      debugPrint('[AudioRecordingService] Recording stopped: $path');
      return path;
    } catch (e) {
      debugPrint('[AudioRecordingService] Stop error: $e');
      _startTime = null;
      return null;
    }
  }

  /// Cancels the recording and deletes the temp file.
  Future<void> cancelRecording() async {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _isRecording = false;

    try {
      final path = await _recorder.stop();
      if (path != null) {
        final file = File(path);
        if (await file.exists()) await file.delete();
      }
    } catch (_) {}

    _startTime = null;
    debugPrint('[AudioRecordingService] Recording cancelled');
  }

  void dispose() {
    _elapsedTimer?.cancel();
    _recorder.dispose();
  }
}
