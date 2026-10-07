import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:sarachat/core/storage/auth_storage.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/chat/models/media_download_state.dart';
import 'package:sarachat/features/chat/services/media_download_service.dart';
import 'package:sarachat/features/chat/services/media_storage_service.dart';
import 'package:sarachat/features/projects/models/project_details_model.dart';

/// WhatsApp-style inline audio player card for voice messages and audio files.
class VoiceFileCard extends StatefulWidget {
  final ProjectFileDetailModel file;
  final dynamic projectId;

  const VoiceFileCard({
    super.key,
    required this.file,
    this.projectId,
  });

  @override
  State<VoiceFileCard> createState() => _VoiceFileCardState();
}

class _VoiceFileCardState extends State<VoiceFileCard> {
  final _downloader = MediaDownloadService();
  late final AudioPlayer _player;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _hasError = false;
  bool _sourceLoaded = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _localPath;
  StreamSubscription? _playerStateSub;
  StreamSubscription? _positionSub;
  StreamSubscription? _durationSub;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _checkLocalCache();
    _initAudioListeners();
  }

  Future<void> _checkLocalCache() async {
    final path = await _downloader.getLocalMediaPath(
      messageId: 'file_${widget.file.id}',
      type: MediaType.voice,
      originalFileName: widget.file.name,
      mimeType: widget.file.mimeType,
      url: widget.file.resolvedUrl,
    );
    if (mounted && path != null) {
      setState(() => _localPath = path);
    }
  }

  void _initAudioListeners() {
    _playerStateSub = _player.playerStateStream.listen((state) {
      if (!mounted) return;
      final playing = state.playing;
      final processingState = state.processingState;

      setState(() {
        _isPlaying = playing && processingState != ProcessingState.completed;
        _isLoading = processingState == ProcessingState.buffering ||
            processingState == ProcessingState.loading;
      });

      if (processingState == ProcessingState.completed) {
        _player.seek(Duration.zero);
        _player.pause();
      }
    });

    _positionSub = _player.positionStream.listen((pos) {
      if (mounted) setState(() => _position = pos);
    });

    _durationSub = _player.durationStream.listen((dur) {
      if (dur != null && mounted) setState(() => _duration = dur);
    });
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlayback() async {
    if (_isPlaying) {
      await _player.pause();
      return;
    }

    final hasValidLocal = MediaStorageService.isFileValid(_localPath);
    final rawUrl = widget.file.resolvedUrl;

    if (!_sourceLoaded) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      try {
        if (hasValidLocal) {
          await _player.setFilePath(_localPath!);
        } else if (rawUrl.isNotEmpty) {
          // Pre-fetch voice note to local storage for instant, reliable playback
          String? local;
          try {
            local = await _downloader.downloadMedia(
              url: rawUrl,
              messageId: 'file_${widget.file.id}',
              type: MediaType.voice,
              originalFileName: widget.file.name,
              mimeType: widget.file.mimeType,
            );
          } catch (e) {
            debugPrint(
                '[VoiceFileCard] Local download pre-fetch failed, falling back to stream: $e');
          }

          if (local != null && MediaStorageService.isFileValid(local)) {
            if (mounted) setState(() => _localPath = local);
            await _player.setFilePath(local);
          } else {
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
          AppToast.error('Audio source unavailable');
          return;
        }

        _sourceLoaded = true;
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _hasError = true;
          });
        }
        AppToast.error('Could not play audio');
        return;
      }
    }

    try {
      await _player.play();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _hasError = true;
        });
      }
    }
  }

  void _cacheInBackground(String url) {
    _downloader
        .downloadMedia(
      url: url,
      messageId: 'file_${widget.file.id}',
      type: MediaType.voice,
      originalFileName: widget.file.name,
      mimeType: widget.file.mimeType,
    )
        .then((path) {
      if (path != null && mounted) {
        setState(() => _localPath = path);
      }
    }).catchError((_) {});
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final displayName =
        widget.file.name.isNotEmpty && !widget.file.name.startsWith('file_')
            ? widget.file.name
            : 'Voice message';

    final totalDuration =
        _duration.inMilliseconds > 0 ? _duration : const Duration(seconds: 0);
    final maxMs = totalDuration.inMilliseconds.toDouble();
    final posMs =
        _position.inMilliseconds.toDouble().clamp(0.0, maxMs > 0 ? maxMs : 1.0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withAlpha(153)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header info row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withAlpha(31),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mic_rounded,
                  size: 16,
                  color: Color(0xFF8B5CF6),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        Text(
                          widget.file.fileExtension,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8B5CF6),
                          ),
                        ),
                        if (widget.file.size > 0) ...[
                          Text(
                            ' • ${widget.file.formattedSize}',
                            style: TextStyle(fontSize: 11, color: c.textMuted),
                          ),
                        ],
                        if (widget.file.formattedDate.isNotEmpty) ...[
                          Text(
                            ' • ${widget.file.formattedDate}',
                            style: TextStyle(fontSize: 11, color: c.textMuted),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Player control row
          Row(
            children: [
              // Play / Pause / Loading button
              InkWell(
                onTap: _isLoading ? null : _togglePlayback,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color:
                        _hasError ? Colors.red.withAlpha(31) : c.accentStrong,
                    shape: BoxShape.circle,
                  ),
                  child: _isLoading
                      ? const Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : Icon(
                          _hasError
                              ? Icons.refresh_rounded
                              : (_isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded),
                          color: _hasError ? Colors.red : Colors.white,
                          size: 22,
                        ),
                ),
              ),
              const SizedBox(width: 10),

              // Waveform / Slider
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3.5,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 6),
                    overlayShape:
                        const RoundSliderOverlayShape(overlayRadius: 12),
                    activeTrackColor: c.accentStrong,
                    inactiveTrackColor: c.border.withAlpha(204),
                    thumbColor: c.accentStrong,
                  ),
                  child: Slider(
                    value: posMs,
                    min: 0.0,
                    max: maxMs > 0 ? maxMs : 1.0,
                    onChanged: (val) {
                      _player.seek(Duration(milliseconds: val.toInt()));
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Duration text
              Text(
                _isPlaying || _position.inMilliseconds > 0
                    ? _formatDuration(_position)
                    : (_duration.inMilliseconds > 0
                        ? _formatDuration(_duration)
                        : '0:00'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: c.textMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
