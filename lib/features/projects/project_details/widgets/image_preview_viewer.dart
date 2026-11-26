import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:sarachat/core/storage/auth_storage.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/chat/models/media_download_state.dart';
import 'package:sarachat/features/chat/services/media_download_service.dart';
import 'package:sarachat/features/chat/services/media_storage_service.dart';
import 'package:sarachat/features/projects/models/project_details_model.dart';

/// Fullscreen immersive image gallery viewer with pinch-to-zoom, double-tap zoom,
/// reset-zoom button, and smooth swipe between multiple images.
class ImagePreviewViewer extends StatefulWidget {
  final List<ProjectFileDetailModel> images;
  final int initialIndex;
  final dynamic projectId;

  const ImagePreviewViewer({
    super.key,
    required this.images,
    required this.initialIndex,
    this.projectId,
  });

  @override
  State<ImagePreviewViewer> createState() => _ImagePreviewViewerState();
}

class _ImagePreviewViewerState extends State<ImagePreviewViewer> {
  final _downloader = MediaDownloadService();
  late final PageController _pageController;
  late int _currentIndex;
  bool _showChrome = true;
  bool _isDownloading = false;
  bool _isPageScrollLocked = false;
  final Map<int, String?> _cachedLocalPaths = {};
  final Map<int, GlobalKey<_ZoomableGalleryImageState>> _itemKeys = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _checkLocalCacheForCurrent();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _checkLocalCacheForCurrent() async {
    if (_currentIndex < 0 || _currentIndex >= widget.images.length) return;
    final file = widget.images[_currentIndex];
    final localPath = await _downloader.getLocalMediaPath(
      messageId: 'file_${file.id}',
      type: MediaType.image,
      originalFileName: file.name,
      mimeType: file.mimeType,
      url: file.resolvedUrl,
    );
    if (mounted && localPath != null) {
      setState(() {
        _cachedLocalPaths[_currentIndex] = localPath;
      });
    }
  }

  Future<void> _downloadOrOpenFile() async {
    if (_currentIndex < 0 || _currentIndex >= widget.images.length) return;
    final file = widget.images[_currentIndex];

    final existingLocal = _cachedLocalPaths[_currentIndex];
    if (existingLocal != null &&
        MediaStorageService.isFileValid(existingLocal)) {
      try {
        await OpenFilex.open(existingLocal);
      } catch (e) {
        AppToast.error('Could not open image');
      }
      return;
    }

    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      final downloadedPath = await _downloader.downloadMedia(
        url: file.resolvedUrl,
        messageId: 'file_${file.id}',
        type: MediaType.image,
        originalFileName: file.name,
        mimeType: file.mimeType,
      );

      if (downloadedPath != null && mounted) {
        setState(() {
          _cachedLocalPaths[_currentIndex] = downloadedPath;
        });
        await MediaStorageService.saveImageToGallery(downloadedPath);
        AppToast.success('Image saved to Gallery & OrbiTask/Images');
      } else {
        AppToast.error('Download failed');
      }
    } catch (e) {
      AppToast.error('Failed to download image');
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  void _toggleChrome() {
    setState(() => _showChrome = !_showChrome);
  }

  void _resetCurrentZoom() {
    _itemKeys[_currentIndex]?.currentState?.resetZoom();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text('No images available',
              style: TextStyle(color: Colors.white)),
        ),
      );
    }

    final currentFile = widget.images[_currentIndex];
    final total = widget.images.length;
    final token = AuthStorage.getToken();
    final headers = (token != null && token.isNotEmpty)
        ? {'Authorization': 'Bearer $token'}
        : null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // PageView Gallery with dynamic scroll physics
            PageView.builder(
              controller: _pageController,
              itemCount: widget.images.length,
              physics: _isPageScrollLocked
                  ? const NeverScrollableScrollPhysics()
                  : const BouncingScrollPhysics(),
              onPageChanged: (index) {
                // Reset zoom on previous image
                _itemKeys[_currentIndex]?.currentState?.resetZoom();
                setState(() {
                  _currentIndex = index;
                  _isPageScrollLocked = false;
                });
                _checkLocalCacheForCurrent();
              },
              itemBuilder: (context, index) {
                final file = widget.images[index];
                final localPath = _cachedLocalPaths[index];
                final itemKey = _itemKeys.putIfAbsent(
                  index,
                  () => GlobalKey<_ZoomableGalleryImageState>(),
                );

                return _ZoomableGalleryImage(
                  key: itemKey,
                  file: file,
                  localPath: localPath,
                  headers: headers,
                  onTap: _toggleChrome,
                  onZoomChanged: (isZoomed) {
                    if (_isPageScrollLocked != isZoomed && mounted) {
                      setState(() => _isPageScrollLocked = isZoomed);
                    }
                  },
                );
              },
            ),

            // Top Bar Overlay
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              top: _showChrome ? 0 : -100,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 8,
                  left: 8,
                  right: 12,
                  bottom: 12,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withAlpha(217),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white, size: 26),
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Close',
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            currentFile.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${_currentIndex + 1} of $total • ${currentFile.formattedSize}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.fit_screen_rounded,
                          color: Colors.white, size: 22),
                      onPressed: _resetCurrentZoom,
                      tooltip: 'Reset Zoom',
                    ),
                    if (_isDownloading)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                      )
                    else
                      IconButton(
                        icon: const Icon(Icons.download_rounded,
                            color: Colors.white, size: 24),
                        onPressed: _downloadOrOpenFile,
                        tooltip: 'Download',
                      ),
                  ],
                ),
              ),
            ),

            // Bottom Bar Overlay
            if (currentFile.formattedDate.isNotEmpty)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
                bottom: _showChrome ? 0 : -80,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).padding.bottom + 14,
                    top: 14,
                    left: 20,
                    right: 20,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withAlpha(204),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      currentFile.formattedDate,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Zoomable image page item supporting pinch-to-zoom, double-tap zoom, and pan gestures.
class _ZoomableGalleryImage extends StatefulWidget {
  final ProjectFileDetailModel file;
  final String? localPath;
  final Map<String, String>? headers;
  final VoidCallback onTap;
  final ValueChanged<bool> onZoomChanged;

  const _ZoomableGalleryImage({
    super.key,
    required this.file,
    this.localPath,
    this.headers,
    required this.onTap,
    required this.onZoomChanged,
  });

  @override
  State<_ZoomableGalleryImage> createState() => _ZoomableGalleryImageState();
}

class _ZoomableGalleryImageState extends State<_ZoomableGalleryImage> {
  final TransformationController _controller = TransformationController();
  bool _isZoomed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void resetZoom() {
    if (!_controller.value.isIdentity()) {
      _controller.value = Matrix4.identity();
      if (_isZoomed) {
        _isZoomed = false;
        widget.onZoomChanged(false);
      }
    }
  }

  void _onDoubleTap() {
    if (_controller.value.isIdentity()) {
      _controller.value = Matrix4.diagonal3Values(2.5, 2.5, 1.0);
      _isZoomed = true;
      widget.onZoomChanged(true);
    } else {
      resetZoom();
    }
  }

  void _handleTransformation() {
    final scale = _controller.value.getMaxScaleOnAxis();
    final isZoomed = scale > 1.02;
    if (isZoomed != _isZoomed) {
      _isZoomed = isZoomed;
      widget.onZoomChanged(isZoomed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: widget.onTap,
      onDoubleTap: _onDoubleTap,
      behavior: HitTestBehavior.translucent,
      child: SizedBox(
        width: screenSize.width,
        height: screenSize.height,
        child: InteractiveViewer(
          transformationController: _controller,
          minScale: 0.8,
          maxScale: 6.0,
          clipBehavior: Clip.none,
          onInteractionUpdate: (_) => _handleTransformation(),
          onInteractionEnd: (_) => _handleTransformation(),
          child: Center(
            child: SizedBox(
              width: screenSize.width,
              height: screenSize.height,
              child: _buildImageContent(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageContent() {
    final localPath = widget.localPath;
    if (localPath != null && MediaStorageService.isFileValid(localPath)) {
      return Image.file(
        File(localPath),
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _buildErrorWidget(),
      );
    }

    return Image.network(
      widget.file.resolvedUrl,
      headers: widget.headers,
      fit: BoxFit.contain,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        final expected = progress.expectedTotalBytes;
        final loaded = progress.cumulativeBytesLoaded;
        final val = (expected != null && expected > 0)
            ? loaded / expected
            : null;
        return Center(
          child: SizedBox(
            width: 38,
            height: 38,
            child: CircularProgressIndicator(
              value: val,
              strokeWidth: 2.5,
              color: Colors.white70,
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => _buildErrorWidget(),
    );
  }

  Widget _buildErrorWidget() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.broken_image_outlined, size: 48, color: Colors.white38),
          SizedBox(height: 10),
          Text(
            'Failed to load image',
            style: TextStyle(color: Colors.white60, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
