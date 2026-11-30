import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../../../core/storage/auth_storage.dart';
import '../../../models/message_model.dart';
import '../../../models/media_download_state.dart';
import '../../../services/media_download_service.dart';
import '../../../services/media_storage_service.dart';

/// WhatsApp-style voice note bubble that streams and plays audio directly
/// using the backend file URL or cached local file.
class VoiceMessageWidget extends StatefulWidget {
  final ProjectMessage message;
  final bool isMe;

  const VoiceMessageWidget({
    super.key,
    required this.message,
    required this.isMe,
  });

  @override
  State<VoiceMessageWidget> createState() => _VoiceMessageWidgetState();
}

class _VoiceMessageWidgetState extends State<VoiceMessageWidget> {
  final AudioPlayer _player = AudioPlayer();
  final _downloader = MediaDownloadService();

  late final String _messageId;
  String? _localPath;

  // Playback state
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _hasError = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _audioSourceLoaded = false;

  @override
  void initState() {
    super.initState();
    _messageId = widget.message.id.toString();
    _checkLocalFile();
    _setupPlayerListeners();
  }

  @override
  void didUpdateWidget(covariant VoiceMessageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message.id != widget.message.id ||
        oldWidget.message.attachment?.url != widget.message.attachment?.url) {
      _checkLocalFile();
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _checkLocalFile() async {
    final attachment = widget.message.attachment;
    if (attachment == null) return;

    final existing = await _downloader.getLocalMediaPath(
      messageId: _messageId,
      type: MediaType.voice,
      originalFileName: attachment.fileName ?? attachment.name,
      mimeType: attachment.mimeType,
      url: attachment.url,
    );

    if (existing != null && mounted) {
      setState(() => _localPath = existing);
    }
  }

  void _setupPlayerListeners() {
    _player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying =
            state.playing && state.processingState != ProcessingState.completed;
        _isLoading = state.processingState == ProcessingState.loading ||
            state.processingState == ProcessingState.buffering;
        if (state.processingState == ProcessingState.completed) {
          _position = Duration.zero;
          _player.seek(Duration.zero);
          _player.pause();
        }
      });
    });

    _player.positionStream.listen((pos) {
      if (mounted) setState(() => _position = pos);
    });

    _player.durationStream.listen((dur) {
      if (dur != null && mounted) setState(() => _duration = dur);
    });
  }

  Future<void> _togglePlayback() async {
    if (_isPlaying) {
      await _player.pause();
      return;
    }

    final rawUrl = widget.message.attachment?.url;
    final hasValidLocal = MediaStorageService.isFileValid(_localPath);

    debugPrint(
        '[VoiceMessageWidget] Toggle playback for message $_messageId: local=$_localPath, url=$rawUrl');

    if (!_audioSourceLoaded) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      try {
        if (hasValidLocal) {
          debugPrint(
              '[VoiceMessageWidget] Playing from local file: $_localPath');
          await _player.setFilePath(_localPath!);
        } else if (rawUrl != null && rawUrl.isNotEmpty) {
          // Pre-fetch voice note to local storage for fast, reliable offline-ready playback
          String? local;
          try {
            local = await _downloader.downloadMedia(
              url: rawUrl,
              messageId: _messageId,
              type: MediaType.voice,
              originalFileName: widget.message.attachment?.fileName ??
                  widget.message.attachment?.name,
              mimeType: widget.message.attachment?.mimeType,
              openAfter: false,
            );
          } catch (e) {
            debugPrint(
                '[VoiceMessageWidget] Local download pre-fetch failed, falling back to stream: $e');
          }

          if (local != null && MediaStorageService.isFileValid(local)) {
            if (mounted) setState(() => _localPath = local);
            debugPrint(
                '[VoiceMessageWidget] Playing downloaded local file: $local');
            await _player.setFilePath(local);
          } else {
            debugPrint(
                '[VoiceMessageWidget] Playing directly from backend URL: $rawUrl');
            // Check if URL is public storage; omit custom headers if public to prevent local proxy overhead
            final isPublicStorage = rawUrl.contains('/storage/');
            final token = AuthStorage.getToken();
            final headers =
                (!isPublicStorage && token != null && token.isNotEmpty)
                    ? {'Authorization': 'Bearer $token'}
                    : null;
            await _player.setUrl(rawUrl, headers: headers);
            _cacheInBackground(rawUrl);
          }
        } else {
          setState(() {
            _isLoading = false;
            _hasError = true;
          });
          return;
        }

        _audioSourceLoaded = true;
      } catch (e) {
        debugPrint(
            '[VoiceMessageWidget] Audio load error for message $_messageId: $e');
        if (mounted) {
          setState(() {
            _isLoading = false;
            _hasError = true;
          });
        }
        return;
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
      await _player.play();
    }
  }

  void _cacheInBackground(String url) {
    _downloader
        .downloadMedia(
      url: url,
      messageId: _messageId,
      type: MediaType.voice,
      originalFileName: widget.message.attachment?.fileName ??
          widget.message.attachment?.name,
      mimeType: widget.message.attachment?.mimeType,
      openAfter: false,
    )
        .then((local) {
      if (local != null && mounted) {
        setState(() => _localPath = local);
        debugPrint(
            '[VoiceMessageWidget] Background cache completed for message $_messageId: $local');
      }
    }).catchError((_) {});
  }

  String _formatDuration(Duration d) {
    final mm = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  String get _bodyDuration {
    final body = widget.message.body;
    final match = RegExp(r'\((\d+:\d+)\)').firstMatch(body);
    return match?.group(1) ?? '0:00';
  }

  Duration _parseDurationString(String s) {
    final parts = s.split(':');
    if (parts.length == 2) {
      return Duration(
        minutes: int.tryParse(parts[0]) ?? 0,
        seconds: int.tryParse(parts[1]) ?? 0,
      );
    }
    return Duration.zero;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isMe = widget.isMe;

    final totalDuration = _duration > Duration.zero
        ? _duration
        : _parseDurationString(_bodyDuration);
    final progress = totalDuration.inMilliseconds > 0
        ? (_position.inMilliseconds / totalDuration.inMilliseconds)
            .clamp(0.0, 1.0)
        : 0.0;

    final waveColor =
        isMe ? (c.isDark ? Colors.white70 : const Color(0xFF047857)) : c.accent;
    final trackBg = isMe
        ? (c.isDark ? Colors.white24 : const Color(0xFF047857).withAlpha(40))
        : c.border;

    return SizedBox(
      width: 240,
      child: Row(
        children: [
          // ── Play / Pause Button ───────────────────────────────────────────
          GestureDetector(
            onTap: _togglePlayback,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: waveColor.withAlpha(20),
                border: Border.all(color: waveColor.withAlpha(80), width: 1.5),
              ),
              child: Center(
                child: _isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: waveColor,
                        ),
                      )
                    : _hasError
                        ? const Icon(
                            Icons.refresh_rounded,
                            color: Color(0xFFDC2626),
                            size: 20,
                          )
                        : Icon(
                            _isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: waveColor,
                            size: 24,
                          ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // ── Waveform and Duration ─────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildWaveform(waveColor, trackBg, progress.toDouble()),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.mic_rounded, size: 11, color: c.textMuted),
                        const SizedBox(width: 3),
                        Text(
                          _localPath != null ? 'Voice' : 'Voice',
                          style: TextStyle(fontSize: 10, color: c.textMuted),
                        ),
                      ],
                    ),
                    Text(
                      _duration > Duration.zero
                          ? _formatDuration(
                              _isPlaying || _position > Duration.zero
                                  ? _position
                                  : totalDuration,
                            )
                          : _bodyDuration,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: isMe
                            ? (c.isDark
                                ? Colors.white70
                                : const Color(0xFF047857))
                            : c.textMuted,
                      ),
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

  Widget _buildWaveform(
      Color activeColor, Color inactiveColor, double progress) {
    const bars = [
      0.3,
      0.6,
      0.9,
      0.4,
      0.7,
      1.0,
      0.5,
      0.8,
      0.3,
      0.9,
      0.6,
      0.4,
      0.8,
      0.5,
      1.0,
      0.7,
      0.3,
      0.6,
      0.8,
      0.4,
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(bars.length, (i) {
        final barProgress = i / bars.length;
        final isActive = barProgress <= progress;
        return Container(
          width: 2.5,
          height: 22 * bars[i],
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}
