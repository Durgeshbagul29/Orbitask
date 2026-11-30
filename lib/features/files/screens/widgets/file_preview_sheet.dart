import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/project/models/project_details_model.dart';
import 'package:projectchat/features/project/screens/project_details/widgets/image_preview_viewer.dart';
import '../../models/project_file_model.dart';
import '../../controllers/files_controller.dart';
import '../file_details_screen.dart';
import 'file_delete_dialog.dart';

class FilePreviewSheet extends StatefulWidget {
  final ProjectFileModel file;
  final FilesController controller;

  const FilePreviewSheet({
    super.key,
    required this.file,
    required this.controller,
  });

  static Future<void> show(
    BuildContext context, {
    required ProjectFileModel file,
    required FilesController controller,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilePreviewSheet(file: file, controller: controller),
    );
  }

  @override
  State<FilePreviewSheet> createState() => _FilePreviewSheetState();
}

class _FilePreviewSheetState extends State<FilePreviewSheet> {
  bool _isProcessing = false;

  ProjectFileModel get file => widget.file;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final projectColor = file.project?.parsedColor ?? c.accent;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: c.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Top Preview Area
            _buildMediaPreviewHeader(c),

            const SizedBox(height: 16),

            // File Name & Extension Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    file.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: file.typeColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: file.typeColor.withAlpha(80)),
                  ),
                  child: Text(
                    file.extension,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: file.typeColor,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Divider(height: 1, color: c.border.withAlpha(90)),
            const SizedBox(height: 16),

            // Metadata Grid
            Wrap(
              runSpacing: 12,
              spacing: 12,
              children: [
                if (file.project != null)
                  _buildMetaItem(
                    c,
                    icon: Icons.workspaces_rounded,
                    label: 'Project',
                    value: file.project!.name,
                    accentColor: projectColor,
                  ),
                _buildMetaItem(
                  c,
                  icon: Icons.data_usage_rounded,
                  label: 'Size',
                  value: file.formattedSize,
                  accentColor: c.textPrimary,
                ),
                _buildMetaItem(
                  c,
                  icon: Icons.category_rounded,
                  label: 'Type',
                  value: file.typeLabel,
                  accentColor: file.typeColor,
                ),
                if (file.formattedDate.isNotEmpty)
                  _buildMetaItem(
                    c,
                    icon: Icons.access_time_rounded,
                    label: 'Uploaded',
                    value: file.formattedDate,
                    accentColor: c.textMuted,
                  ),
              ],
            ),

            if (file.uploader != null) ...[
              const SizedBox(height: 16),
              // Uploader Card
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.pageBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border.withAlpha(80)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: file.uploader!.parsedAvatarColor,
                      backgroundImage: file.uploader!.avatarUrl != null &&
                              file.uploader!.avatarUrl!.isNotEmpty
                          ? NetworkImage(file.uploader!.avatarUrl!)
                          : null,
                      child: (file.uploader!.avatarUrl == null ||
                              file.uploader!.avatarUrl!.isEmpty)
                          ? Text(
                              file.uploader!.initials ?? 'U',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            file.uploader!.name,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                            ),
                          ),
                          if (file.uploader!.username != null)
                            Text(
                              '@${file.uploader!.username}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: c.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: c.accent.withAlpha(20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Uploader',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: c.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final url = file.resolvedUrl;
                      if (url.isNotEmpty) {
                        Clipboard.setData(ClipboardData(text: url));
                        AppToast.success('File link copied to clipboard');
                      } else {
                        AppToast.warning('No download link available');
                      }
                    },
                    icon: const Icon(Icons.link_rounded, size: 18),
                    label: const Text('Copy Link'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.textPrimary,
                      side: BorderSide(color: c.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _isProcessing
                        ? null
                        : () async {
                            final nav = Navigator.of(context);
                            setState(() => _isProcessing = true);
                            AppToast.info(
                                'Opening / downloading ${file.name}...');
                            final success = await widget.controller
                                .downloadOrOpenFile(file);
                            if (mounted) {
                              setState(() => _isProcessing = false);
                              if (success) {
                                nav.pop();
                              } else {
                                AppToast.error('Could not open file');
                              }
                            }
                          },
                    icon: _isProcessing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.download_rounded, size: 18),
                    label: Text(
                      _isProcessing ? 'Processing...' : 'Download / Open',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.accent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FileDetailsScreen(
                            fileId: file.id,
                            initialFile: file,
                          ),
                        ),
                      );
                    },
                    icon: Icon(Icons.info_outline_rounded,
                        size: 18, color: c.accent),
                    label: Text(
                      'View Details',
                      style: TextStyle(
                        color: c.accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await FileDeleteDialog.show(context,
                        file: file, controller: widget.controller);
                  },
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 18, color: Colors.redAccent),
                  label: const Text(
                    'Delete File',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaPreviewHeader(AppColors c) {
    if (file.isImage && file.resolvedUrl.isNotEmpty) {
      return GestureDetector(
        onTap: () {
          // Open full screen preview
          final detailModel = ProjectFileDetailModel(
            id: file.id,
            projectId: file.projectId,
            name: file.name,
            path: file.resolvedUrl,
            mimeType: file.mimeType,
            size: file.size,
            category: file.category,
            createdAt: file.createdAt,
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ImagePreviewViewer(
                images: [detailModel],
                initialIndex: 0,
                projectId: file.projectId,
              ),
            ),
          );
        },
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            color: c.accent.withAlpha(15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border.withAlpha(80)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                file.resolvedUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildFallbackIconContainer(c),
                loadingBuilder: (ctx, child, progress) {
                  if (progress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: progress.expectedTotalBytes != null
                          ? progress.cumulativeBytesLoaded /
                              progress.expectedTotalBytes!
                          : null,
                      color: c.accent,
                    ),
                  );
                },
              ),
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.zoom_in_rounded,
                          size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'Full Preview',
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

    return _buildFallbackIconContainer(c);
  }

  Widget _buildFallbackIconContainer(AppColors c) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: file.typeColor.withAlpha(20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: file.typeColor.withAlpha(40)),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              file.typeIcon,
              size: 48,
              color: file.typeColor,
            ),
            const SizedBox(height: 6),
            Text(
              file.typeLabel,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: file.typeColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaItem(
    AppColors c, {
    required IconData icon,
    required String label,
    required String value,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.pageBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border.withAlpha(80)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accentColor),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: c.textMuted,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
