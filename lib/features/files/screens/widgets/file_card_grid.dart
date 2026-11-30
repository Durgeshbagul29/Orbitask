import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../models/project_file_model.dart';
import '../../controllers/files_controller.dart';
import '../file_details_screen.dart';
import 'file_preview_sheet.dart';

import 'package:projectchat/core/utils/app_toast.dart';
import 'file_delete_dialog.dart';

class FileCardGrid extends StatelessWidget {
  final ProjectFileModel file;
  final FilesController controller;

  const FileCardGrid({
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border.withAlpha(90)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview / Icon Thumbnail
            _buildThumbnail(context, c),

            // Content Section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // File Name & 3-dot Action Menu
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            file.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        _buildActionMenu(context, c),
                      ],
                    ),
                    const SizedBox(height: 2),

                    // Project Badge
                    if (file.project != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: projectColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                              color: projectColor.withAlpha(60), width: 0.8),
                        ),
                        child: Text(
                          file.project!.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: projectColor,
                          ),
                        ),
                      ),

                    const Spacer(),

                    // Bottom info: Uploader avatar & size
                    Row(
                      children: [
                        if (file.uploader != null) ...[
                          CircleAvatar(
                            radius: 9,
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
                                      fontSize: 7.5,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              file.uploader!.name.split(' ').first,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                color: c.textMuted,
                              ),
                            ),
                          ),
                        ] else
                          const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: c.pageBg,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            file.formattedSize,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: c.textMuted,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildThumbnail(BuildContext context, AppColors c) {
    if (file.isImage && file.resolvedUrl.isNotEmpty) {
      return Container(
        height: 82,
        width: double.infinity,
        decoration: BoxDecoration(
          color: c.accent.withAlpha(15),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              file.resolvedUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildIconContainer(c),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(150),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  file.extension,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return _buildIconContainer(c);
  }

  Widget _buildIconContainer(AppColors c) {
    return Container(
      height: 82,
      width: double.infinity,
      decoration: BoxDecoration(
        color: file.typeColor.withAlpha(20),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            file.typeIcon,
            size: 38,
            color: file.typeColor,
          ),
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: file.typeColor.withAlpha(35),
                borderRadius: BorderRadius.circular(4),
                border:
                    Border.all(color: file.typeColor.withAlpha(70), width: 0.8),
              ),
              child: Text(
                file.extension,
                style: TextStyle(
                  color: file.typeColor,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionMenu(BuildContext context, AppColors c) {
    return SizedBox(
      width: 22,
      height: 22,
      child: PopupMenuButton<String>(
        padding: EdgeInsets.zero,
        icon: Icon(Icons.more_vert_rounded, size: 16, color: c.textMuted),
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
          } else if (action == 'download') {
            AppToast.info('Processing ${file.name}...');
            await controller.downloadOrOpenFile(file);
          } else if (action == 'delete') {
            FileDeleteDialog.show(context, file: file, controller: controller);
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
                Text('Details',
                    style: TextStyle(fontSize: 12.5, color: c.textPrimary)),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'download',
            height: 38,
            child: Row(
              children: [
                Icon(Icons.download_rounded, size: 16, color: c.textPrimary),
                const SizedBox(width: 8),
                Text('Download',
                    style: TextStyle(fontSize: 12.5, color: c.textPrimary)),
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
    );
  }
}
