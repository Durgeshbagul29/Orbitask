import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/message_model.dart';
import '../../../models/media_download_state.dart';
import '../../../services/media_download_service.dart';
import '../../../services/media_storage_service.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'media_download_button.dart';

/// WhatsApp-style document / PDF attachment card with verified local caching.
///
/// Lifecycle:
/// 1. Remote: Shows file icon, name, formatted size, and Download [↓] button.
/// 2. User taps download -> streams to verified temp file -> atomically saves to `OrbiTask/Documents/`.
/// 3. Downloaded: Shows [Open] button. Tap opens with system viewer.
/// 4. Reopening chat: Verifies file exists on disk -> shows [Open] immediately without re-downloading.
/// 5. Error: Appears ONLY after an actual failed download attempt.
class DocumentMessageWidget extends StatefulWidget {
  final ProjectMessage message;
  final bool isMe;

  const DocumentMessageWidget({
    super.key,
    required this.message,
    required this.isMe,
  });

  @override
  State<DocumentMessageWidget> createState() => _DocumentMessageWidgetState();
}

class _DocumentMessageWidgetState extends State<DocumentMessageWidget> {
  final _downloader = MediaDownloadService();
  late final String _messageId;
  late final ValueNotifier<MediaDownloadState> _notifier;

  @override
  void initState() {
    super.initState();
    _messageId = widget.message.id.toString();
    _notifier = MediaDownloadService.getNotifier(_messageId);
    _checkLocalFile();
  }

  @override
  void didUpdateWidget(covariant DocumentMessageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message.id != widget.message.id) {
      _checkLocalFile();
    }
  }

  Future<void> _checkLocalFile() async {
    final attachment = widget.message.attachment;
    if (attachment == null) return;

    final existing = await _downloader.getLocalMediaPath(
      messageId: _messageId,
      type: MediaType.document,
      originalFileName: attachment.fileName ?? attachment.name,
      mimeType: attachment.mimeType,
      url: attachment.url,
    );

    if (existing != null && mounted) {
      _notifier.value = MediaDownloadState(
        messageId: _messageId,
        state: MediaState.downloaded,
        progress: 1.0,
        localPath: existing,
      );
    }
  }

  String get _fileName =>
      widget.message.attachment?.fileName ??
      widget.message.attachment?.name ??
      'Document';

  Future<void> _handleTap(MediaDownloadState downloadState) async {
    if (downloadState.isDownloaded &&
        MediaStorageService.isFileValid(downloadState.localPath)) {
      try {
        await OpenFilex.open(
          downloadState.localPath!,
          type: widget.message.attachment?.mimeType,
        );
      } catch (e) {
        debugPrint('[DocumentMessageWidget] open error: $e');
        AppToast.error('Could not open file');
      }
      return;
    }

    if (downloadState.isDownloading) return;

    final url = widget.message.attachment?.url;
    if (url == null || url.isEmpty) {
      AppToast.warning('No download URL available for this file');
      return;
    }

    final localPath = await _downloader.downloadMedia(
      url: url,
      messageId: _messageId,
      type: MediaType.document,
      originalFileName: _fileName,
      mimeType: widget.message.attachment?.mimeType,
      openAfter: true,
      context: mounted ? context : null,
    );

    if (!mounted) return;

    if (localPath != null) {
      AppToast.success('$_fileName downloaded');
    } else {
      AppToast.error(_notifier.value.errorMessage ?? 'Download failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final file = widget.message.attachment;

    if (file == null) return _buildFallback(c);

    debugPrint(
        '[DocumentMessageWidget] Rendering document for message $_messageId: type=${widget.message.type}, url=${file.url}');

    final iconColor = _iconColor(file);
    final icon = _fileIcon(file);

    return ValueListenableBuilder<MediaDownloadState>(
      valueListenable: _notifier,
      builder: (context, downloadState, _) {
        final isDownloaded = downloadState.isDownloaded &&
            MediaStorageService.isFileValid(downloadState.localPath);

        return GestureDetector(
          onTap: () => _handleTap(downloadState),
          child: Container(
            constraints: const BoxConstraints(minWidth: 200, maxWidth: 280),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.isMe
                  ? (c.isDark ? Colors.black26 : Colors.white.withAlpha(180))
                  : (c.isDark
                      ? const Color(0xFF1E293B)
                      : const Color(0xFFF8FAFC)),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.border.withAlpha(80)),
            ),
            child: Row(
              children: [
                // ── File type icon ──────────────────────────────────────────
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 10),

                // ── File details ────────────────────────────────────────────
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _fileName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: widget.isMe
                              ? (c.isDark
                                  ? Colors.white
                                  : const Color(0xFF064E3B))
                              : c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Text(
                            _typeLabel(file),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: iconColor,
                            ),
                          ),
                          if (file.formattedSize.isNotEmpty) ...[
                            Text(
                              ' · ${file.formattedSize}',
                              style:
                                  TextStyle(fontSize: 11, color: c.textMuted),
                            ),
                          ],
                        ],
                      ),
                      // Progress bar during active download
                      if (downloadState.isDownloading) ...[
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: downloadState.progress > 0
                                ? downloadState.progress
                                : null,
                            minHeight: 3,
                            backgroundColor: c.border.withAlpha(80),
                            color: c.accent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // ── Action Widget ───────────────────────────────────────────
                if (isDownloaded)
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.open_in_new_rounded,
                      color: Color(0xFF10B981),
                      size: 18,
                    ),
                  )
                else
                  MediaDownloadButton(
                    state: downloadState,
                    onDownload: () => _handleTap(downloadState),
                    onCancel: () =>
                        MediaDownloadService.cancelDownload(_messageId),
                    size: 34,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFallback(AppColors c) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insert_drive_file_outlined, color: c.textMuted),
          const SizedBox(width: 8),
          Text('Attachment unavailable', style: TextStyle(color: c.textMuted)),
        ],
      ),
    );
  }

  Color _iconColor(MessageAttachment file) {
    final name = (file.fileName ?? file.name).toLowerCase();
    final mime = file.mimeType.toLowerCase();

    if (name.endsWith('.pdf') || mime.contains('pdf')) {
      return const Color(0xFFEF4444); // Red for PDF
    }
    if (name.endsWith('.doc') ||
        name.endsWith('.docx') ||
        mime.contains('word')) {
      return const Color(0xFF2563EB); // Blue for Word
    }
    if (name.endsWith('.xls') ||
        name.endsWith('.xlsx') ||
        mime.contains('sheet') ||
        mime.contains('excel')) {
      return const Color(0xFF10B981); // Green for Excel
    }
    if (name.endsWith('.ppt') ||
        name.endsWith('.pptx') ||
        mime.contains('presentation')) {
      return const Color(0xFFF97316); // Orange for PPT
    }
    if (name.endsWith('.zip') || name.endsWith('.rar')) {
      return const Color(0xFF8B5CF6); // Purple for ZIP
    }
    return const Color(0xFF64748B); // Slate for others
  }

  IconData _fileIcon(MessageAttachment file) {
    final name = (file.fileName ?? file.name).toLowerCase();
    final mime = file.mimeType.toLowerCase();

    if (name.endsWith('.pdf') || mime.contains('pdf')) {
      return Icons.picture_as_pdf_rounded;
    }
    if (name.endsWith('.doc') ||
        name.endsWith('.docx') ||
        mime.contains('word')) {
      return Icons.description_rounded;
    }
    if (name.endsWith('.xls') ||
        name.endsWith('.xlsx') ||
        mime.contains('sheet')) {
      return Icons.table_chart_rounded;
    }
    if (name.endsWith('.ppt') ||
        name.endsWith('.pptx') ||
        mime.contains('presentation')) {
      return Icons.slideshow_rounded;
    }
    if (name.endsWith('.zip') || name.endsWith('.rar')) {
      return Icons.folder_zip_rounded;
    }
    return Icons.insert_drive_file_rounded;
  }

  String _typeLabel(MessageAttachment file) {
    final name = (file.fileName ?? file.name).toLowerCase();
    final ext =
        name.contains('.') ? name.split('.').last.toUpperCase() : 'FILE';
    return ext.length <= 5 ? ext : 'FILE';
  }
}
