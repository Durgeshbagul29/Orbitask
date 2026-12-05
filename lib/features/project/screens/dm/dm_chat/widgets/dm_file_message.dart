import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../../../models/dm_message_model.dart';

/// Document / File Attachment Message Widget
class DmFileMessage extends StatelessWidget {
  final DmMessageModel message;
  final bool isMe;

  const DmFileMessage({
    super.key,
    required this.message,
    required this.isMe,
  });

  IconData _getFileIcon(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'doc':
      case 'docx':
        return Icons.description_rounded;
      case 'xls':
      case 'xlsx':
      case 'csv':
        return Icons.table_chart_rounded;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow_rounded;
      case 'zip':
      case 'rar':
      case '7z':
        return Icons.folder_zip_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Color _getFileColor(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return const Color(0xFFEF4444);
      case 'doc':
      case 'docx':
        return const Color(0xFF3B82F6);
      case 'xls':
      case 'xlsx':
      case 'csv':
        return const Color(0xFF10B981);
      case 'ppt':
      case 'pptx':
        return const Color(0xFFF97316);
      case 'zip':
      case 'rar':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF6B7280);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fileName = message.fileName;
    final ext = fileName.contains('.') ? fileName.split('.').last : '';
    final iconColor = _getFileColor(ext);
    final sizeText = message.formattedFileSize;

    final primaryTextColor = isMe ? c.chatBubbleSendText : c.textPrimary;
    final mutedTextColor = isMe
        ? c.chatBubbleSendText.withValues(alpha: 0.75)
        : c.textMuted;

    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isMe
            ? (c.isDark
                ? Colors.black26
                : c.chatBubbleSendText.withValues(alpha: 0.08))
            : (c.isDark
                ? Colors.black26
                : Colors.black.withValues(alpha: 0.04)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isMe
              ? c.chatBubbleSendText.withValues(alpha: 0.15)
              : c.border.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getFileIcon(ext),
              color: iconColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: primaryTextColor,
                  ),
                ),
                if (sizeText != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    sizeText,
                    style: TextStyle(
                      fontSize: 11,
                      color: mutedTextColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            icon: Icon(
              Icons.download_rounded,
              size: 20,
              color: iconColor,
            ),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: () {
              final url = message.resolvedMediaUrl;
              if (url != null && url.isNotEmpty) {
                AppToast.info('Downloading $fileName...');
              } else {
                AppToast.error('Attachment link not available');
              }
            },
          ),
        ],
      ),
    );
  }
}
