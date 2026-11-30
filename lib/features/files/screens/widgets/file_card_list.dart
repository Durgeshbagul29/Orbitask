import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../models/project_file_model.dart';
import '../../controllers/files_controller.dart';
import '../file_details_screen.dart';
import 'file_preview_sheet.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'file_delete_dialog.dart';

class FileCardList extends StatelessWidget {
  final ProjectFileModel file;
  final FilesController controller;

  const FileCardList({
    super.key,
    required this.file,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final projectColor = file.project?.parsedColor ?? c.accent;

    return InkWell(
      onTap: () {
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
      onLongPress: () =>
          FilePreviewSheet.show(context, file: file, controller: controller),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border.withAlpha(80)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Leading Icon / Image
            _buildLeading(c),

            const SizedBox(width: 12),

            // Middle: Name, Project, Metadata
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // File Name
                  Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),

                  // Project badge & metadata line
                  Row(
                    children: [
                      if (file.project != null) ...[
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: projectColor.withAlpha(20),
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                  color: projectColor.withAlpha(60),
                                  width: 0.8),
                            ),
                            child: Text(
                              file.project!.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: projectColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        file.formattedSize,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: c.textMuted,
                        ),
                      ),
                      if (file.formattedDate.isNotEmpty) ...[
                        Text(
                          ' · ${file.formattedDate}',
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),

                  // Uploader info
                  if (file.uploader != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 7.5,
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
                                    fontSize: 6.5,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'By ${file.uploader!.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Trailing 3-dot Action Menu
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded,
                size: 20,
                color: c.textMuted,
              ),
              tooltip: 'File actions',
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: c.border),
              ),
              color: c.surface,
              onSelected: (action) async {
                if (action == 'details') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FileDetailsScreen(
                        fileId: file.id,
                        initialFile: file,
                      ),
                    ),
                  );
                } else if (action == 'preview') {
                  FilePreviewSheet.show(context,
                      file: file, controller: controller);
                } else if (action == 'download') {
                  AppToast.info('Processing ${file.name}...');
                  await controller.downloadOrOpenFile(file);
                } else if (action == 'delete') {
                  FileDeleteDialog.show(context,
                      file: file, controller: controller);
                }
              },
              itemBuilder: (ctx) => [
                PopupMenuItem<String>(
                  value: 'details',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 16, color: c.textPrimary),
                      const SizedBox(width: 8),
                      Text('View Details',
                          style:
                              TextStyle(fontSize: 12.5, color: c.textPrimary)),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'preview',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined,
                          size: 16, color: c.textPrimary),
                      const SizedBox(width: 8),
                      Text('Quick Preview',
                          style:
                              TextStyle(fontSize: 12.5, color: c.textPrimary)),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'download',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.download_rounded,
                          size: 16, color: c.textPrimary),
                      const SizedBox(width: 8),
                      Text('Download',
                          style:
                              TextStyle(fontSize: 12.5, color: c.textPrimary)),
                    ],
                  ),
                ),
                const PopupMenuDivider(height: 1),
                const PopupMenuItem<String>(
                  value: 'delete',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 16, color: Colors.redAccent),
                      SizedBox(width: 8),
                      Text(
                        'Delete',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeading(AppColors c) {
    if (file.isImage && file.resolvedUrl.isNotEmpty) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: c.accent.withAlpha(15),
          border: Border.all(color: c.border.withAlpha(80)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          file.resolvedUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackLeading(c),
        ),
      );
    }
    return _buildFallbackLeading(c);
  }

  Widget _buildFallbackLeading(AppColors c) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: file.typeColor.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: file.typeColor.withAlpha(45)),
      ),
      child: Center(
        child: Icon(
          file.typeIcon,
          size: 24,
          color: file.typeColor,
        ),
      ),
    );
  }
}
