import 'package:flutter/material.dart';
import 'package:sarachat/features/projects/models/project_details_model.dart';
import 'document_file_card.dart';
import 'media_empty_state.dart';
import 'voice_file_card.dart';

/// WhatsApp-style list of all non-image attachments (PDFs, Docs, Sheets, Voice notes, Archives).
class DocumentsListView extends StatelessWidget {
  final List<ProjectFileDetailModel> files;
  final dynamic projectId;
  final VoidCallback? onRefresh;

  const DocumentsListView({
    super.key,
    required this.files,
    this.projectId,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (files.isEmpty) {
      return MediaEmptyState(
        icon: Icons.folder_open_outlined,
        title: 'No files shared yet',
        subtitle:
            'Documents, PDFs, audio notes, and attachments shared in this project will appear here.',
        onAction: onRefresh,
        actionLabel: onRefresh != null ? 'Refresh' : null,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: files.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final file = files[index];

        if (file.isVoice) {
          return VoiceFileCard(
            file: file,
            projectId: projectId,
          );
        }

        return DocumentFileCard(
          file: file,
          projectId: projectId,
        );
      },
    );
  }
}
