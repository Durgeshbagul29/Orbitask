import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/chat/models/media_download_state.dart';
import 'package:sarachat/features/chat/services/media_download_service.dart';
import 'package:sarachat/features/chat/services/media_storage_service.dart';
import 'package:sarachat/features/projects/models/project_details_model.dart';

/// WhatsApp-style professional document card with type icon, metadata, download/open actions.
class DocumentFileCard extends StatefulWidget {
  final ProjectFileDetailModel file;
  final dynamic projectId;

  const DocumentFileCard({
    super.key,
    required this.file,
    this.projectId,
  });

  @override
  State<DocumentFileCard> createState() => _DocumentFileCardState();
}

class _DocumentFileCardState extends State<DocumentFileCard> {
  final _downloader = MediaDownloadService();
  late final ValueNotifier<MediaDownloadState> _notifier;
  String? _localPath;

  String get _fileKey => 'file_${widget.file.id}';

  @override
  void initState() {
    super.initState();
    _notifier = MediaDownloadService.getNotifier(_fileKey);
    _checkInitialState();
  }

  Future<void> _checkInitialState() async {
    final existing = await _downloader.getLocalMediaPath(
      messageId: _fileKey,
      type: MediaType.document,
      originalFileName: widget.file.name,
      mimeType: widget.file.mimeType,
      url: widget.file.resolvedUrl,
    );

    if (mounted) {
      setState(() => _localPath = existing);
      if (existing != null) {
        _notifier.value = MediaDownloadState(
          messageId: _fileKey,
          state: MediaState.downloaded,
          progress: 1.0,
          localPath: existing,
        );
      }
    }
  }

  Future<void> _handleTap(MediaDownloadState state) async {
    final path = state.localPath ?? _localPath;

    // 1. If already downloaded, open with system handler / PDF viewer
    if (path != null && MediaStorageService.isFileValid(path)) {
      try {
        final result = await OpenFilex.open(
          path,
          type: widget.file.mimeType.isNotEmpty ? widget.file.mimeType : null,
        );
        if (result.type != ResultType.done && mounted) {
          AppToast.warning('Could not open file: ${result.message}');
        }
      } catch (e) {
        AppToast.error('Could not open file');
      }
      return;
    }

    // 2. If actively downloading, do nothing
    if (state.isDownloading) return;

    // 3. Trigger download and open afterwards
    final url = widget.file.resolvedUrl;
    if (url.isEmpty) {
      AppToast.warning('No download URL available for this file');
      return;
    }

    try {
      final downloadedPath = await _downloader.downloadMedia(
        url: url,
        messageId: _fileKey,
        type: MediaType.document,
        originalFileName: widget.file.name,
        mimeType: widget.file.mimeType,
        openAfter: true,
      );

      if (downloadedPath != null && mounted) {
        setState(() => _localPath = downloadedPath);
      }
    } catch (e) {
      AppToast.error('Failed to download file');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final iconData = widget.file.iconData;
    final iconColor = widget.file.iconColor;

    return ValueListenableBuilder<MediaDownloadState>(
      valueListenable: _notifier,
      builder: (context, downloadState, _) {
        final isDownloaded =
            (downloadState.isDownloaded || _localPath != null) &&
                MediaStorageService.isFileValid(
                    downloadState.localPath ?? _localPath);
        final isDownloading = downloadState.isDownloading;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _handleTap(downloadState),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.border.withValues(alpha: 0.6)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // File type icon container
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Icon(
                        iconData,
                        color: iconColor,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // File metadata (Name, Extension, Size, Date)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.file.name,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                            height: 1.25,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Text(
                              widget.file.fileExtension,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: iconColor,
                              ),
                            ),
                            if (widget.file.size > 0) ...[
                              Text(
                                ' • ${widget.file.formattedSize}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                            if (widget.file.formattedDate.isNotEmpty) ...[
                              Text(
                                ' • ${widget.file.formattedDate}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Trailing Action button
                  _buildTrailingAction(
                    context: context,
                    isDownloaded: isDownloaded,
                    isDownloading: isDownloading,
                    progress: downloadState.progress,
                    c: c,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrailingAction({
    required BuildContext context,
    required bool isDownloaded,
    required bool isDownloading,
    required double progress,
    required AppColors c,
  }) {
    if (isDownloading) {
      return SizedBox(
        width: 32,
        height: 32,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: progress > 0 ? progress : null,
              strokeWidth: 2.5,
              color: c.accentStrong,
              backgroundColor: c.border.withValues(alpha: 0.5),
            ),
            IconButton(
              icon: Icon(Icons.close_rounded, size: 14, color: c.textMuted),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => MediaDownloadService.cancelDownload(_fileKey),
            ),
          ],
        ),
      );
    }

    if (isDownloaded) {
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: c.accentSoft,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.arrow_outward_rounded,
          size: 17,
          color: c.accentStrong,
        ),
      );
    }

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: c.pageBg,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.download_rounded,
        size: 18,
        color: c.textMuted,
      ),
    );
  }
}
