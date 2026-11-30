import 'dart:io';
import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../../../../core/storage/auth_storage.dart';
import '../../../models/project_details_model.dart';
import '../../project_details/widgets/image_preview_viewer.dart';
import '../../../models/message_model.dart';
import '../../../models/media_download_state.dart';
import '../../../services/media_download_service.dart';
import '../../../services/media_storage_service.dart';

/// WhatsApp-style image message bubble that renders single images or multi-image
/// collages/grids (2, 3, 4, 5+ images with +N count badge) directly from backend file URLs.
/// Tapping any image launches the full-screen gallery viewer with swipe & zoom.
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
  final Map<int, String?> _localPaths = {};
  final Map<int, Key> _networkKeys = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _messageId = widget.message.id.toString();
    _checkLocalFiles();
  }

  @override
  void didUpdateWidget(covariant ImageMessageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message.id != widget.message.id ||
        oldWidget.message.allImages.length != widget.message.allImages.length) {
      _checkLocalFiles();
    }
  }

  Future<void> _checkLocalFiles() async {
    final images = widget.message.allImages;
    for (int i = 0; i < images.length; i++) {
      final attachment = images[i];
      final url = attachment.url;
      if (url == null || url.isEmpty) continue;

      final existing = await _downloader.getLocalMediaPath(
        messageId: '${_messageId}_$i',
        type: MediaType.image,
        originalFileName: attachment.fileName ?? attachment.name,
        mimeType: attachment.mimeType,
        url: url,
      );

      if (existing != null && mounted) {
        setState(() => _localPaths[i] = existing);
      }
    }
  }

  Future<void> _saveSingleLocally(int index) async {
    final images = widget.message.allImages;
    if (index < 0 || index >= images.length) return;
    final attachment = images[index];
    final rawUrl = attachment.url;

    if (rawUrl == null || rawUrl.isEmpty) {
      AppToast.error('Image URL is missing');
      return;
    }

    if (_isSaving) return;
    setState(() => _isSaving = true);

    final local = await _downloader.downloadMedia(
      url: rawUrl,
      messageId: '${_messageId}_$index',
      type: MediaType.image,
      originalFileName: attachment.fileName ?? attachment.name,
      mimeType: attachment.mimeType,
      context: mounted ? context : null,
      openAfter: false,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (local != null) {
      setState(() => _localPaths[index] = local);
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

  void _openGallery(BuildContext context, int initialIndex) {
    final images = widget.message.allImages;
    if (images.isEmpty) return;

    final projectFiles = images.asMap().entries.map((entry) {
      final idx = entry.key;
      final att = entry.value;
      return ProjectFileDetailModel(
        id: att.id ?? (widget.message.id * 1000 + idx),
        projectId: widget.message.projectId,
        uploadedBy: widget.message.userId,
        messageId: widget.message.id,
        name: att.fileName ?? att.name,
        path: att.url ?? '',
        mimeType: att.mimeType.isNotEmpty ? att.mimeType : 'image/jpeg',
        size: att.fileSize ?? 0,
        category: 'image',
        createdAt: widget.message.createdAt,
      );
    }).toList();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ImagePreviewViewer(
          images: projectFiles,
          initialIndex: initialIndex,
          projectId: widget.message.projectId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final images = widget.message.allImages;

    if (images.isEmpty) {
      return _buildSinglePlaceholder(c);
    }

    final body = widget.message.body.trim();
    final firstImageName = images.first.fileName ?? images.first.name;
    final isGeneric = body.isEmpty ||
        body == 'Image attachment' ||
        body == 'Images' ||
        body == 'File attachment' ||
        body == firstImageName ||
        body.startsWith('http://') ||
        body.startsWith('https://');
    final String? caption = isGeneric ? null : body;

    Widget imageContent;
    if (images.length == 1) {
      imageContent = _buildSingleImage(c, images.first, 0);
    } else if (images.length == 2) {
      imageContent = _buildTwoImages(c, images);
    } else if (images.length == 3) {
      imageContent = _buildThreeImages(c, images);
    } else if (images.length == 4) {
      imageContent = _buildFourImages(c, images);
    } else {
      imageContent = _buildMultipleImages(c, images);
    }

    if (caption != null && caption.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          imageContent,
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4, right: 4, bottom: 2),
            child: Text(
              caption,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.35,
                color: widget.isMe ? Colors.white : c.textPrimary,
              ),
            ),
          ),
        ],
      );
    }

    return imageContent;
  }

  // ── 1. Single Image ──────────────────────────────────────────────────────────
  Widget _buildSingleImage(
      AppColors c, MessageAttachment attachment, int index) {
    final localPath = _localPaths[index];
    final hasValidLocal = MediaStorageService.isFileValid(localPath);
    final rawUrl = attachment.url;

    return GestureDetector(
      onTap: () => _openGallery(context, index),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 240,
          height: 195,
          color: c.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildTile(attachment, index,
                  width: double.infinity, height: double.infinity),

              // Bottom Gradient Overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 38,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black54, Colors.transparent],
                    ),
                  ),
                ),
              ),

              // Bottom Controls (Fullscreen icon & Save indicator)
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
                        onTap: () => _saveSingleLocally(index),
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

  // ── 2. Two Images Side by Side ──────────────────────────────────────────────
  Widget _buildTwoImages(AppColors c, List<MessageAttachment> images) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 250,
        height: 155,
        color: c.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        child: Stack(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildTile(images[0], 0,
                      width: double.infinity, height: 155),
                ),
                const SizedBox(width: 2.5),
                Expanded(
                  child: _buildTile(images[1], 1,
                      width: double.infinity, height: 155),
                ),
              ],
            ),
            _buildBadge(images.length),
          ],
        ),
      ),
    );
  }

  // ── 3. Three Images (WhatsApp Collage: 1 large on top, 2 on bottom) ─────────
  Widget _buildThreeImages(AppColors c, List<MessageAttachment> images) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 250,
        height: 240,
        color: c.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        child: Stack(
          children: [
            Column(
              children: [
                SizedBox(
                  width: 250,
                  height: 130,
                  child: _buildTile(images[0], 0, width: 250, height: 130),
                ),
                const SizedBox(height: 2.5),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildTile(images[1], 1,
                            width: double.infinity, height: double.infinity),
                      ),
                      const SizedBox(width: 2.5),
                      Expanded(
                        child: _buildTile(images[2], 2,
                            width: double.infinity, height: double.infinity),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            _buildBadge(images.length),
          ],
        ),
      ),
    );
  }

  // ── 4. Four Images (2x2 Grid) ───────────────────────────────────────────────
  Widget _buildFourImages(AppColors c, List<MessageAttachment> images) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 250,
        height: 225,
        color: c.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildTile(images[0], 0,
                            width: double.infinity, height: double.infinity),
                      ),
                      const SizedBox(width: 2.5),
                      Expanded(
                        child: _buildTile(images[1], 1,
                            width: double.infinity, height: double.infinity),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2.5),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildTile(images[2], 2,
                            width: double.infinity, height: double.infinity),
                      ),
                      const SizedBox(width: 2.5),
                      Expanded(
                        child: _buildTile(images[3], 3,
                            width: double.infinity, height: double.infinity),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            _buildBadge(images.length),
          ],
        ),
      ),
    );
  }

  // ── 5. Multiple Images (2x2 Grid with +N on the 4th tile) ───────────────────
  Widget _buildMultipleImages(AppColors c, List<MessageAttachment> images) {
    final remaining = images.length - 3;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 250,
        height: 225,
        color: c.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildTile(images[0], 0,
                            width: double.infinity, height: double.infinity),
                      ),
                      const SizedBox(width: 2.5),
                      Expanded(
                        child: _buildTile(images[1], 1,
                            width: double.infinity, height: double.infinity),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2.5),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildTile(images[2], 2,
                            width: double.infinity, height: double.infinity),
                      ),
                      const SizedBox(width: 2.5),
                      Expanded(
                        child: _buildTile(
                          images[3],
                          3,
                          width: double.infinity,
                          height: double.infinity,
                          overlayText: '+$remaining',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            _buildBadge(images.length),
          ],
        ),
      ),
    );
  }

  // ── Helper Badge for Multi-Image count ──────────────────────────────────────
  Widget _buildBadge(int count) {
    return Positioned(
      bottom: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(175),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white24, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.photo_library_rounded,
                color: Colors.white, size: 12),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Individual Image Tile ───────────────────────────────────────────────────
  Widget _buildTile(
    MessageAttachment attachment,
    int index, {
    required double width,
    required double height,
    String? overlayText,
  }) {
    final c = context.colors;
    final localPath = _localPaths[index];
    final hasValidLocal = MediaStorageService.isFileValid(localPath);
    final rawUrl = attachment.url;

    return GestureDetector(
      onTap: () => _openGallery(context, index),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              color: c.isDark
                  ? const Color(0xFF1E293B)
                  : const Color(0xFFE2E8F0),
              child: hasValidLocal
                  ? Image.file(
                      File(localPath!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _buildNetworkOrPlaceholder(c, rawUrl, index),
                    )
                  : (rawUrl != null && rawUrl.isNotEmpty)
                      ? _buildNetworkImage(c, rawUrl, index)
                      : _buildPlaceholder(c),
            ),
            if (overlayText != null)
              Container(
                color: Colors.black.withAlpha(165),
                child: Center(
                  child: Text(
                    overlayText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkImage(AppColors c, String url, int index) {
    return Image.network(
      url,
      key: _networkKeys.putIfAbsent(index, () => UniqueKey()),
      headers: _getAuthHeaders(),
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        final total = loadingProgress.expectedTotalBytes;
        final loaded = loadingProgress.cumulativeBytesLoaded;
        final progress = total != null && total > 0 ? (loaded / total) : null;

        return Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 2,
              color: c.accent,
              backgroundColor: c.border.withAlpha(50),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint(
            '[ImageMessageWidget] Network load failed for message $_messageId item $index ($url): $error');
        return _buildErrorState(c, index);
      },
    );
  }

  Widget _buildNetworkOrPlaceholder(AppColors c, String? url, int index) {
    if (url != null && url.isNotEmpty) {
      return _buildNetworkImage(c, url, index);
    }
    return _buildPlaceholder(c);
  }

  Widget _buildPlaceholder(AppColors c) {
    return Center(
      child: Icon(
        Icons.image_rounded,
        size: 36,
        color: c.textMuted.withAlpha(80),
      ),
    );
  }

  Widget _buildSinglePlaceholder(AppColors c) {
    return Container(
      width: 240,
      height: 180,
      decoration: BoxDecoration(
        color: c.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Icon(
          Icons.image_not_supported_rounded,
          size: 40,
          color: c.textMuted.withAlpha(100),
        ),
      ),
    );
  }

  Widget _buildErrorState(AppColors c, int index) {
    return Container(
      color: Colors.black26,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.broken_image_rounded,
                color: Colors.white70, size: 24),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () {
                setState(() {
                  _networkKeys[index] = UniqueKey();
                });
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh_rounded, color: Colors.white, size: 12),
                    SizedBox(width: 3),
                    Text(
                      'Retry',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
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
}
