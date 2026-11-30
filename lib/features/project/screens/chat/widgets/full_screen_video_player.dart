import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:projectchat/core/storage/auth_storage.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../../models/media_download_state.dart';
import '../../../services/media_download_service.dart';
import '../../../services/media_storage_service.dart';

/// WhatsApp-style full-screen video player with playback controls,
/// scrubbing slider, duration badges, and download / save-to-gallery button.
class FullScreenVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final String? localPath;
  final String? title;
  final String? subtitle;
  final String? messageId;

  const FullScreenVideoPlayer({
    super.key,
    required this.videoUrl,
    this.localPath,
    this.title,
    this.subtitle,
    this.messageId,
  });

  @override
  State<FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<FullScreenVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';
  bool _showControls = true;
  bool _isSaving = false;
  String? _savedLocalPath;

  @override
  void initState() {
    super.initState();
    _savedLocalPath = widget.localPath;
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    setState(() {
      _hasError = false;
      _errorMessage = '';
      _isInitialized = false;
    });

    try {
      if (_savedLocalPath != null &&
          _savedLocalPath!.isNotEmpty &&
          File(_savedLocalPath!).existsSync()) {
        _controller = VideoPlayerController.file(File(_savedLocalPath!));
      } else {
        final token = AuthStorage.getToken();
        final headers = <String, String>{};
        if (token != null && token.isNotEmpty) {
          headers['Authorization'] = 'Bearer $token';
        }

        _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.videoUrl),
          httpHeaders: headers,
        );
      }

      await _controller.initialize();
      _controller.addListener(_videoListener);
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _controller.play();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = e.toString();
        });
      }
    }
  }

  void _videoListener() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (!_isInitialized) return;
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
      }
    });
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (duration.inHours > 0) {
      return '${duration.inHours}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  Future<void> _saveVideo() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      String? local = _savedLocalPath;
      if (local == null || !File(local).existsSync()) {
        final downloader = MediaDownloadService();
        local = await downloader.downloadMedia(
          url: widget.videoUrl,
          messageId: widget.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
          type: MediaType.video,
          originalFileName: widget.title ?? 'video.mp4',
          mimeType: 'video/mp4',
          context: mounted ? context : null,
          openAfter: false,
        );
      }

      if (!mounted) return;
      setState(() => _isSaving = false);

      if (local != null && File(local).existsSync()) {
        _savedLocalPath = local;
        final saved = await MediaStorageService.saveVideoToGallery(local);
        if (saved) {
          AppToast.success('Video saved to Gallery & OrbiTask/Videos');
        } else {
          AppToast.info('Video saved locally to $local');
        }
      } else {
        AppToast.error('Could not download video');
      }
    } catch (e) {
      if (mounted) setState(() => _isSaving = false);
      AppToast.error('Save failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final position = _isInitialized ? _controller.value.position : Duration.zero;
    final duration = _isInitialized ? _controller.value.duration : Duration.zero;
    final isPlaying = _isInitialized && _controller.value.isPlaying;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() {
            _showControls = !_showControls;
          });
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Center Video Area
            Center(
              child: _hasError
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded,
                            size: 48, color: Colors.white70),
                        const SizedBox(height: 12),
                        const Text(
                          'Could not play video',
                          style: TextStyle(color: Colors.white, fontSize: 15),
                        ),
                        if (_errorMessage.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              _errorMessage,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 11),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _initPlayer,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00A884),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    )
                  : !_isInitialized
                      ? const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Color(0xFF00A884),
                            ),
                            SizedBox(height: 14),
                            Text(
                              'Loading video...',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        )
                      : AspectRatio(
                          aspectRatio: _controller.value.aspectRatio > 0
                              ? _controller.value.aspectRatio
                              : 16 / 9,
                          child: VideoPlayer(_controller),
                        ),
            ),

            // Big Center Play / Pause Button Overlay
            if (_showControls && _isInitialized)
              Center(
                child: GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 42,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

            // Top Header Bar
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              top: _showControls ? 0 : -100,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 8,
                  bottom: 12,
                  left: 8,
                  right: 12,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.85),
                      Colors.transparent,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.title ?? 'Video',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (widget.subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              widget.subtitle!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Download / Save to Gallery Action
                    _isSaving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : IconButton(
                            icon: const Icon(Icons.download_rounded,
                                color: Colors.white, size: 24),
                            tooltip: 'Save to Gallery',
                            onPressed: _saveVideo,
                          ),
                  ],
                ),
              ),
            ),

            // Bottom WhatsApp Scrubber & Play Bar
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              bottom: _showControls ? 0 : -120,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 10,
                  top: 10,
                  left: 14,
                  right: 14,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.85),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Scrub Slider
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3.5,
                        thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6.5),
                        overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 14),
                        activeTrackColor: const Color(0xFF00A884),
                        inactiveTrackColor: Colors.white24,
                        thumbColor: const Color(0xFF00A884),
                      ),
                      child: Slider(
                        value: duration.inMilliseconds > 0
                            ? position.inMilliseconds
                                .clamp(0, duration.inMilliseconds)
                                .toDouble()
                            : 0.0,
                        max: duration.inMilliseconds > 0
                            ? duration.inMilliseconds.toDouble()
                            : 1.0,
                        onChanged: (val) {
                          if (_isInitialized) {
                            _controller
                                .seekTo(Duration(milliseconds: val.toInt()));
                          }
                        },
                      ),
                    ),

                    // Time Row & Play/Pause Button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: _togglePlayPause,
                            child: Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _formatDuration(position),
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12.5),
                          ),
                          const Spacer(),
                          Text(
                            _formatDuration(duration),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
