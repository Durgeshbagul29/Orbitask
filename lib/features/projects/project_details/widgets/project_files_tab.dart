import 'package:flutter/material.dart';
import 'package:sarachat/features/projects/models/project_details_model.dart';
import 'documents_list_view.dart';
import 'files_category_tabs.dart';
import 'image_grid_view.dart';
import 'media_empty_state.dart';

/// WhatsApp-style media gallery and document organizer for the Project Details Files tab.
class ProjectFilesTab extends StatefulWidget {
  final ProjectDetailModel project;
  final Future<void> Function()? onRefresh;

  const ProjectFilesTab({
    super.key,
    required this.project,
    this.onRefresh,
  });

  @override
  State<ProjectFilesTab> createState() => _ProjectFilesTabState();
}

class _ProjectFilesTabState extends State<ProjectFilesTab> {
  int _selectedSubTab = 0; // 0: Images, 1: Other Files

  @override
  void initState() {
    super.initState();
    final images = widget.project.files.where((f) => f.isImage).toList();
    final otherFiles = widget.project.files.where((f) => !f.isImage).toList();

    // If there are no images but there are other files, default to other files tab
    if (images.isEmpty && otherFiles.isNotEmpty) {
      _selectedSubTab = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final allFiles = widget.project.files;

    if (allFiles.isEmpty) {
      return MediaEmptyState(
        icon: Icons.folder_open_rounded,
        title: 'No files shared yet',
        subtitle:
            'Documents, photos, voice notes, and attachments shared in this project will appear here.',
        onAction: widget.onRefresh != null ? () => widget.onRefresh!() : null,
        actionLabel: widget.onRefresh != null ? 'Refresh' : null,
      );
    }

    final images = allFiles.where((f) => f.isImage).toList();
    final otherFiles = allFiles.where((f) => !f.isImage).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. WhatsApp-Style Subtabs: Images (N) | Other Files (N)
        FilesCategoryTabs(
          selectedIndex: _selectedSubTab,
          imageCount: images.length,
          otherFilesCount: otherFiles.length,
          onTabSelected: (index) {
            setState(() => _selectedSubTab = index);
          },
        ),

        // 2. Active Tab Content
        if (_selectedSubTab == 0)
          ImageGridView(
            images: images,
            projectId: widget.project.id,
            onRefresh:
                widget.onRefresh != null ? () => widget.onRefresh!() : null,
          )
        else
          DocumentsListView(
            files: otherFiles,
            projectId: widget.project.id,
            onRefresh:
                widget.onRefresh != null ? () => widget.onRefresh!() : null,
          ),
      ],
    );
  }
}
