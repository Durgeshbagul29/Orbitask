import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../../models/message_model.dart';
import '../../../models/dm_message_model.dart';
import 'full_screen_video_player.dart';

/// WhatsApp-style video bubble card for both Project Chat and DM Chat.
///
/// Features:
/// - WhatsApp signature video preview container with film badge
/// - Centered translucent circular frosted play button overlay
/// - Bottom/top badge with videocam icon, MP4 format tag, and file size
/// - Direct tap to launch WhatsApp-style FullScreenVideoPlayer
class VideoMessageWidget extends StatelessWidget {
  final String mediaUrl;
  final String? fileName;
  final String? caption;
  final String? fileSize;
  final String? time;
  final bool isMe;
  final String? messageId;

  const VideoMessageWidget({
    super.key,
    required this.mediaUrl,
    this.fileName,
    this.caption,
    this.fileSize,
    this.time,
    this.isMe = false,
    this.messageId,
  });

  /// Factory constructor for ProjectMessage
  factory VideoMessageWidget.fromProject({
    Key? key,
    required ProjectMessage message,
    required bool isMe,
  }) {
    final attachment = message.attachment;
    String url = attachment?.url ?? '';
    if (url.isEmpty && message.metadata != null) {
      url = message.metadata!['file_url']?.toString() ??
          message.metadata!['full_url']?.toString() ??
          message.metadata!['file_path']?.toString() ??
          '';
    }
    final name = attachment?.fileName ??
        attachment?.name ??
        message.metadata?['file_name']?.toString() ??
        'video.mp4';
    final size = attachment?.formattedSize ??
        (message.metadata?['file_size'] != null
            ? '${((int.tryParse(message.metadata!['file_size'].toString()) ?? 0) / (1024 * 1024)).toStringAsFixed(1)} MB'
            : null);
    final cap = (message.body.isNotEmpty &&
            !message.body.startsWith('http') &&
            message.body != name &&
            message.body != 'File attachment')
        ? message.body
        : null;

    return VideoMessageWidget(
      key: key,
      mediaUrl: url,
      fileName: name,
      caption: cap,
      fileSize: size,
      time: message.formattedTime,
      isMe: isMe,
      messageId: message.id.toString(),
    );
  }

  /// Factory constructor for DmMessageModel
  factory VideoMessageWidget.fromDm({
    Key? key,
    required DmMessageModel message,
    required bool isMe,
  }) {
    final url = message.resolvedMediaUrl ?? '';
    final name = message.fileName;
    final size = message.formattedFileSize;
    final cap = (message.body.isNotEmpty &&
            !message.body.startsWith('http') &&
            message.body != name)
        ? message.body
        : null;

    return VideoMessageWidget(
      key: key,
      mediaUrl: url,
      fileName: name,
      caption: cap,
      fileSize: size,
      time: message.timeFormatted,
      isMe: isMe,
      messageId: message.id.toString(),
    );
  }

  void _openPlayer(BuildContext context) {
    if (mediaUrl.isEmpty) {
      AppToast.error('Video link is unavailable');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullScreenVideoPlayer(
          videoUrl: mediaUrl,
          title: fileName ?? 'Video',
          subtitle: time,
          messageId: messageId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (mediaUrl.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.videocam_off_rounded,
                size: 24, color: Colors.grey),
            const SizedBox(width: 8),
            Text(
              fileName ?? 'Video unavailable',
              style: TextStyle(
                color: isMe ? c.chatBubbleSendText : c.textPrimary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () => _openPlayer(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 260,
            maxHeight: 280,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Video Thumbnail / Preview Area
              Stack(
                alignment: Alignment.center,
                children: [
                  // Sleek WhatsApp dark poster preview background
                  Container(
                    height: 175,
                    width: 260,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF0F172A),
                          Color(0xFF1E293B),
                          Color(0xFF0B1329),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.videocam_rounded,
                        size: 56,
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                  ),

                  // Top subtle gradient shade
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 50,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withValues(alpha: 0.45),
                            Colors.transparent,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),

                  // WhatsApp-style Video format & size pill badge (Top Left)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.15),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.videocam_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            fileSize != null && fileSize!.isNotEmpty
                                ? fileSize!
                                : 'MP4',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Centered WhatsApp translucent play circle
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),

                  // Bottom dark overlay for caption
                  if (caption != null && caption!.isNotEmpty)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.75),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: Text(
                          caption!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
