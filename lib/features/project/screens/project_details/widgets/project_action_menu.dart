import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// 3-dot action menu offering project-level operations with role-based access control.
class ProjectActionMenu extends StatelessWidget {
  final dynamic projectId;
  final String projectName;
  final bool isAdmin;
  final VoidCallback onUpdateProgress;
  final VoidCallback onAddMembers;
  final VoidCallback onOpenChat;
  final VoidCallback onDeleteProject;

  const ProjectActionMenu({
    super.key,
    required this.projectId,
    required this.projectName,
    required this.isAdmin,
    required this.onUpdateProgress,
    required this.onAddMembers,
    required this.onOpenChat,
    required this.onDeleteProject,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Theme(
      data: Theme.of(context).copyWith(
        popupMenuTheme: PopupMenuThemeData(
          color: c.surface,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: c.border.withValues(alpha: 0.8)),
          ),
        ),
      ),
      child: PopupMenuButton<String>(
        icon: Icon(Icons.more_vert_rounded, color: c.textPrimary, size: 22),
        tooltip: 'Project Options',
        onSelected: (val) {
          switch (val) {
            case 'progress':
              onUpdateProgress();
              break;
            case 'add_members':
              onAddMembers();
              break;
            case 'chat':
              onOpenChat();
              break;
            case 'delete':
              onDeleteProject();
              break;
          }
        },
        itemBuilder: (ctx) => [
          PopupMenuItem<String>(
            value: 'progress',
            child: Row(
              children: [
                Icon(Icons.tune_rounded, size: 19, color: c.accent),
                const SizedBox(width: 12),
                Text(
                  'Update Progress',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'add_members',
            child: Row(
              children: [
                Icon(Icons.person_add_outlined, size: 19, color: c.info),
                const SizedBox(width: 12),
                Text(
                  'Add Members',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'chat',
            child: Row(
              children: [
                Icon(Icons.chat_bubble_outline_rounded,
                    size: 19, color: c.secondary),
                const SizedBox(width: 12),
                Text(
                  'Open Project Chat',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (isAdmin) ...[
            const PopupMenuDivider(height: 1),
            const PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_forever_rounded,
                      size: 19, color: Colors.red),
                  SizedBox(width: 12),
                  Text(
                    'Delete Project',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
