import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../models/project_file_model.dart';
import '../../controllers/files_controller.dart';
import '../../services/file_service.dart';

/// Confirmation dialog for permanently deleting a project file.
class FileDeleteDialog extends StatefulWidget {
  final ProjectFileModel file;
  final FilesController? controller;

  const FileDeleteDialog({
    super.key,
    required this.file,
    this.controller,
  });

  /// Displays the confirmation dialog and returns true if deleted successfully.
  static Future<bool?> show(
    BuildContext context, {
    required ProjectFileModel file,
    FilesController? controller,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => FileDeleteDialog(file: file, controller: controller),
    );
  }

  @override
  State<FileDeleteDialog> createState() => _FileDeleteDialogState();
}

class _FileDeleteDialogState extends State<FileDeleteDialog> {
  bool _isDeleting = false;

  Future<void> _handleDelete() async {
    setState(() => _isDeleting = true);

    try {
      if (widget.controller != null) {
        await widget.controller!.deleteFile(widget.file.id);
      } else {
        final service = FileService();
        await service.deleteFile(widget.file.id);
      }

      if (mounted) {
        AppToast.success('File "${widget.file.name}" deleted successfully');
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDeleting = false);
        final raw =
            e.toString().replaceFirst(RegExp(r'^[A-Za-z]+Exception:\s*'), '');
        AppToast.error(
            raw.isEmpty ? 'Failed to delete file. Please try again.' : raw);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final file = widget.file;

    return Dialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: c.border.withAlpha(80)),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Trash Icon Container
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.red.withAlpha(22),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red.withAlpha(50), width: 1.5),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: Colors.redAccent,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              'Delete File',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              'Are you sure you want to permanently delete this file? This action cannot be undone.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: c.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),

            // File Info Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.pageBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.border.withAlpha(70)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: file.typeColor.withAlpha(22),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      file.typeIcon,
                      size: 20,
                      color: file.typeColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            if (file.project != null) ...[
                              Text(
                                file.project!.name,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: file.project!.parsedColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(' · ', style: TextStyle(color: c.textMuted)),
                            ],
                            Text(
                              file.formattedSize,
                              style: TextStyle(
                                fontSize: 11,
                                color: c.textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isDeleting
                        ? null
                        : () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.textPrimary,
                      side: BorderSide(color: c.border),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isDeleting ? null : _handleDelete,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isDeleting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.delete_outline_rounded, size: 18),
                              SizedBox(width: 6),
                              Text(
                                'Delete',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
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
}
