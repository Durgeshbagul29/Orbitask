import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import '../../../core/storage/auth_storage.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import '../models/message_model.dart';
import '../models/media_download_state.dart';
import '../services/media_download_service.dart';
import '../services/media_storage_service.dart';

/// WhatsApp-style image message bubble that directly renders images via backend file URL
/// with authenticated streaming, full-screen zoomable viewer, and optional local saving.
class ImageMessageWidget extends StatefulWidget {
  final ProjectMessage message;
  final bool isMe;

  const ImageMessageWidget({
    super.key,
    required this.message,
    required this.isMe,
  });

  @override
  State<ImageMessageWidget> createState() => _ImageMessageWidgetState();
}

class _ImageMessageWidgetState extends State<ImageMessageWidget> {
  final _downloader = MediaDownloadService();
  late final String _messageId;
  String? _localPath;
  Key _networkImageKey = UniqueKey();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _messageId = widget.message.id.toString();
    _checkLocalFile();
  }

  @override
  void didUpdateWidget(covariant ImageMessageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message.id != widget.message.id ||
        oldWidget.message.attachment?.url != widget.message.attachment?.url) {
      _checkLocalFile();
    }
  }

  Future<void> _checkLocalFile() async {
    final attachment = widget.message.attachment;
    if (attachment == null) return;

    final existing = await _downloader.getLocalMediaPath(
      messageId: _messageId,
      type: MediaType.image,
      originalFileName: attachment.fileName ?? attachment.name,
      mimeType: attachment.mimeType,
      url: attachment.url,
    );

    if (existing != null && mounted) {
      setState(() => _localPath = existing);
    }
  }

  Future<void> _saveLocally() async {
    final rawUrl = widget.message.attachment?.url;
    if (rawUrl == null || rawUrl.isEmpty) {
      AppToast.error('Image URL is missing');
      return;
    }

    if (_isSaving) return;
    setState(() => _isSaving = true);

    final local = await _downloader.downloadMedia(
      url: rawUrl,
      messageId: _messageId,
      type: MediaType.image,
      originalFileName: widget.message.attachment?.fileName ??
          widget.message.attachment?.name,
      mimeType: widget.message.attachment?.mimeType,
      context: mounted ? context : null,
      openAfter: false,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (local != null) {
      setState(() => _localPath = local);
      await MediaStorageService.saveImageToGallery(local);
      AppToast.success('Image saved to Gallery & OrbiTask/Images');
    } else {
      AppToast.error('Failed to save image');
    }
  }

  Map<String, String>? _getAuthHeaders() {
    final token = AuthStorage.getToken();
    if (token != null && token.isNotEmpty) {
      return {'Authorization': 'Bearer $token'};
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final attachment = widget.message.attachment;
    final rawUrl = attachment?.url;

    debugPrint(
        '[ImageMessageWidget] Message $_messageId: type=${widget.message.type}, url=$rawUrl, hasLocal=${_localPath != null}');

    // If local file exists and is valid, display it directly
    final hasValidLocal = MediaStorageService.isFileValid(_localPath);

    return GestureDetector(
      onTap: () =>
          _openFullscreen(context, hasValidLocal ? _localPath : null, rawUrl),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 230,
          height: 190,
          color: c.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ── Actual Image Rendering ──────────────────────────────────
              if (hasValidLocal)
                Hero(
                  tag: 'img_$_messageId',
                  child: Image.file(
                    File(_localPath!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _buildNetworkOrPlaceholder(c, rawUrl),
                  ),
                )
              else if (rawUrl != null && rawUrl.isNotEmpty)
                _buildNetworkImage(c, rawUrl)
              else
                _buildPlaceholder(c),

              // ── Bottom Gradient Overlay ─────────────────────────────────
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 36,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black54, Colors.transparent],
                    ),
                  ),
                ),
              ),

              // ── Bottom Controls (Fullscreen icon & Save indicator) ─────
              Positioned(
                right: 8,
                bottom: 8,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!hasValidLocal &&
                        rawUrl != null &&
                        rawUrl.isNotEmpty) ...[
                      GestureDetector(
                        onTap: _saveLocally,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black45,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.arrow_downward_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    const Icon(
                      Icons.fullscreen_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNetworkImage(AppColors c, String url) {
    return Hero(
      tag: 'img_$_messageId',
      child: Image.network(
        url,
        key: _networkImageKey,
        headers: _getAuthHeaders(),
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          final total = loadingProgress.expectedTotalBytes;
          final loaded = loadingProgress.cumulativeBytesLoaded;
          final progress = total != null && total > 0 ? (loaded / total) : null;

          return Center(
            child: SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 2.5,
                color: c.accent,
                backgroundColor: c.border.withAlpha(50),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint(
              '[ImageMessageWidget] Network load failed for message $_messageId ($url): $error');
          return _buildErrorState(c);
        },
      ),
    );
  }

  Widget _buildNetworkOrPlaceholder(AppColors c, String? url) {
    if (url != null && url.isNotEmpty) {
      return _buildNetworkImage(c, url);
    }
    return _buildPlaceholder(c);
  }

  Widget _buildPlaceholder(AppColors c) {
    return Center(
      child: Icon(
        Icons.image_rounded,
        size: 44,
        color: c.textMuted.withAlpha(80),
      ),
    );
  }

  Widget _buildErrorState(AppColors c) {
    return Container(
      color: Colors.black38,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.broken_image_rounded,
                color: Colors.white70, size: 30),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () {
                setState(() {
                  _networkImageKey = UniqueKey();
                });
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Retry',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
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

  void _openFullscreen(
      BuildContext context, String? localPath, String? remoteUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _FullscreenImageViewer(
          localPath: localPath,
          remoteUrl: remoteUrl,
          heroTag: 'img_$_messageId',
          fileName: widget.message.attachment?.name ??
              widget.message.attachment?.fileName ??
              'Image',
          authHeaders: _getAuthHeaders(),
          onSaveLocally: _saveLocally,
        ),
      ),
    );
  }
}

/// Immersive, edge-to-edge fullscreen image viewer without artificial size/shape limits.
class _FullscreenImageViewer extends StatefulWidget {
  final String? localPath;
  final String? remoteUrl;
  final String heroTag;
  final String fileName;
  final Map<String, String>? authHeaders;
  final VoidCallback? onSaveLocally;

  const _FullscreenImageViewer({
    this.localPath,
    this.remoteUrl,
    required this.heroTag,
    required this.fileName,
    this.authHeaders,
    this.onSaveLocally,
  });

  @override
  State<_FullscreenImageViewer> createState() => _FullscreenImageViewerState();
}

class _FullscreenImageViewerState extends State<_FullscreenImageViewer> {
  final _transformController = TransformationController();
  bool _showBars = true;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _toggleBars() {
    setState(() => _showBars = !_showBars);
  }

  void _resetZoom() {
    _transformController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Edge-to-Edge Interactive Image ────────────────────────────
          GestureDetector(
            onTap: _toggleBars,
            onDoubleTap: () {
              if (_transformController.value.isIdentity()) {
                _transformController.value =
                    Matrix4.diagonal3Values(2.5, 2.5, 1.0);
              } else {
                _resetZoom();
              }
            },
            child: SizedBox(
              width: screenSize.width,
              height: screenSize.height,
              child: Hero(
                tag: widget.heroTag,
                child: InteractiveViewer(
                  transformationController: _transformController,
                  minScale: 0.5,
                  maxScale: 6.0,
                  clipBehavior: Clip.none,
                  child: Center(
                    child: SizedBox(
                      width: screenSize.width,
                      height: screenSize.height,
                      child: _buildImage(),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── 2. Top Bar with Smooth Gradient Overlay ───────────────────────
          if (_showBars)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Back',
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.fileName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Reset Zoom',
                          onPressed: _resetZoom,
                          icon: const Icon(Icons.fit_screen_rounded,
                              color: Colors.white, size: 22),
                        ),
                        if (widget.onSaveLocally != null)
                          IconButton(
                            tooltip: 'Save to Device',
                            onPressed: widget.onSaveLocally,
                            icon: const Icon(Icons.download_rounded,
                                color: Colors.white, size: 22),
                          ),
                        if (widget.localPath != null)
                          IconButton(
                            tooltip: 'Open with...',
                            onPressed: () {
                              OpenFilex.open(widget.localPath!);
                            },
                            icon: const Icon(Icons.open_in_new_rounded,
                                color: Colors.white, size: 22),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    if (widget.localPath != null && File(widget.localPath!).existsSync()) {
      return Image.file(
        File(widget.localPath!),
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
      );
    }
    if (widget.remoteUrl != null && widget.remoteUrl!.isNotEmpty) {
      return Image.network(
        widget.remoteUrl!,
        headers: widget.authHeaders,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            ),
          );
        },
        errorBuilder: (_, error, __) => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.broken_image_rounded, color: Colors.white60, size: 48),
              SizedBox(height: 8),
              Text('Failed to load image',
                  style: TextStyle(color: Colors.white60)),
            ],
          ),
        ),
      );
    }
    return const Center(
      child: Icon(Icons.image_not_supported_rounded,
          color: Colors.white60, size: 48),
    );
  }
}
