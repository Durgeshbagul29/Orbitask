import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sarachat/core/storage/auth_storage.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/shared/widgets/shimmer_loading.dart';
import 'package:sarachat/features/chat/models/media_download_state.dart';
import 'package:sarachat/features/chat/services/media_download_service.dart';
import 'package:sarachat/features/chat/services/media_storage_service.dart';
import 'package:sarachat/features/projects/models/project_details_model.dart';
import 'image_preview_viewer.dart';
import 'media_empty_state.dart';

/// 3-column responsive image gallery grid with shimmer placeholders and instant preview.
class ImageGridView extends StatefulWidget {
  final List<ProjectFileDetailModel> images;
  final dynamic projectId;
  final VoidCallback? onRefresh;

  const ImageGridView({
    super.key,
    required this.images,
    this.projectId,
    this.onRefresh,
  });

  @override
  State<ImageGridView> createState() => _ImageGridViewState();
}

class _ImageGridViewState extends State<ImageGridView> {
  final _downloader = MediaDownloadService();
  final Map<int, String?> _localFilePaths = {};

  @override
  void initState() {
    super.initState();
    _checkCachedFiles();
  }

  @override
  void didUpdateWidget(covariant ImageGridView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.images.length != widget.images.length) {
      _checkCachedFiles();
    }
  }

  Future<void> _checkCachedFiles() async {
    for (int i = 0; i < widget.images.length; i++) {
      final file = widget.images[i];
      final path = await _downloader.getLocalMediaPath(
        messageId: 'file_${file.id}',
        type: MediaType.image,
        originalFileName: file.name,
        mimeType: file.mimeType,
        url: file.resolvedUrl,
      );
      if (mounted && path != null) {
        setState(() {
          _localFilePaths[file.id] = path;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return MediaEmptyState(
        icon: Icons.photo_library_outlined,
        title: 'No images shared yet',
        subtitle:
            'Images, photos, and screenshots shared in this project will appear here.',
        onAction: widget.onRefresh,
        actionLabel: widget.onRefresh != null ? 'Refresh' : null,
      );
    }

    final token = AuthStorage.getToken();
    final headers = (token != null && token.isNotEmpty)
        ? {'Authorization': 'Bearer $token'}
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 650
            ? 5
            : (constraints.maxWidth > 480 ? 4 : 3);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            childAspectRatio: 1.0,
          ),
          itemCount: widget.images.length,
          itemBuilder: (context, index) {
            final file = widget.images[index];
            final localPath = _localFilePaths[file.id];

            return _buildThumbnailItem(
              context: context,
              file: file,
              localPath: localPath,
              index: index,
              headers: headers,
            );
          },
        );
      },
    );
  }

  Widget _buildThumbnailItem({
    required BuildContext context,
    required ProjectFileDetailModel file,
    required String? localPath,
    required int index,
    required Map<String, String>? headers,
  }) {
    final c = context.colors;

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ImagePreviewViewer(
              images: widget.images,
              initialIndex: index,
              projectId: widget.projectId,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          color: c.pageBg,
          child:
              (localPath != null && MediaStorageService.isFileValid(localPath))
                  ? Image.file(
                      File(localPath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildErrorThumbnail(c),
                    )
                  : Image.network(
                      file.resolvedUrl,
                      headers: headers,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return _buildShimmerThumbnail(c);
                      },
                      errorBuilder: (_, __, ___) => _buildErrorThumbnail(c),
                    ),
        ),
      ),
    );
  }

  Widget _buildShimmerThumbnail(AppColors c) {
    return AppShimmer(
      child: Container(
        color: c.surface,
        child: Center(
          child: Icon(
            Icons.photo_outlined,
            size: 22,
            color: c.textMuted.withValues(alpha: 0.3),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorThumbnail(AppColors c) {
    return Container(
      color: c.pageBg,
      child: Center(
        child: Icon(
          Icons.broken_image_rounded,
          size: 24,
          color: c.textMuted.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
