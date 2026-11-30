import 'package:flutter/material.dart';
import '../../../models/message_model.dart';
import '../../../services/media_storage_service.dart';
import 'image_message_widget.dart';
import 'document_message_widget.dart';
import 'voice_message_widget.dart';
import 'video_message_widget.dart';

export 'document_message_widget.dart';
export 'image_message_widget.dart';
export 'voice_message_widget.dart';
export 'video_message_widget.dart';

/// Smart dispatcher widget that inspects the message attachment
/// and renders the appropriate WhatsApp-style media card:
/// - [ImageMessageWidget] for image formats (JPEG, PNG, WEBP, GIF, etc.)
/// - [VoiceMessageWidget] for audio files (M4A, MP3, WAV, AAC, etc.)
/// - [VideoMessageWidget] for video files (MP4, MOV, MKV, etc.)
/// - [DocumentMessageWidget] for documents and all other files (PDF, DOC, ZIP, etc.)
class FileMessageWidget extends StatelessWidget {
  final ProjectMessage message;
  final bool isMe;

  const FileMessageWidget({
    super.key,
    required this.message,
    this.isMe = false,
  });

  @override
  Widget build(BuildContext context) {
    final attachment = message.attachment;
    if (attachment == null) {
      return const SizedBox.shrink();
    }

    final category = MediaStorageService.categoryFor(
      mimeType: attachment.mimeType,
      fileName: attachment.fileName ?? attachment.name,
    );

    switch (category) {
      case MediaCategory.image:
        return ImageMessageWidget(
          message: message,
          isMe: isMe,
        );
      case MediaCategory.voice:
        return VoiceMessageWidget(
          message: message,
          isMe: isMe,
        );
      case MediaCategory.video:
        return VideoMessageWidget.fromProject(
          message: message,
          isMe: isMe,
        );
      case MediaCategory.document:
        return DocumentMessageWidget(
          message: message,
          isMe: isMe,
        );
    }
  }
}
