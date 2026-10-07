import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/features/projects/models/project_details_model.dart';
import 'project_action_menu.dart';

/// Professional SaaS-style Project Header.
/// Includes project name, description, status pill, deadline chip, accent color, and action menu.
class ProjectHeader extends StatelessWidget {
  final ProjectDetailModel project;
  final bool isAdmin;
  final VoidCallback onBackPressed;
  final VoidCallback onUpdateProgress;
  final VoidCallback onAddMembers;
  final VoidCallback onOpenChat;
  final VoidCallback onDeleteProject;

  const ProjectHeader({
    super.key,
    required this.project,
    required this.isAdmin,
    required this.onBackPressed,
    required this.onUpdateProgress,
    required this.onAddMembers,
    required this.onOpenChat,
    required this.onDeleteProject,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final projectColor = project.color;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Navigation & Action Row
          Row(
            children: [
              // Back Button
              InkWell(
                onTap: onBackPressed,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: c.pageBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.border.withValues(alpha: 0.8)),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 16,
                    color: c.textPrimary,
                  ),
                ),
              ),
              const Spacer(),

              // Quick Chat Button
              InkWell(
                onTap: onOpenChat,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: c.accentSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.accent.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded,
                          size: 16, color: c.accentStrong),
                      const SizedBox(width: 6),
                      Text(
                        'Chat',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: c.accentStrong,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // 3-dot Action Menu
              ProjectActionMenu(
                projectId: project.id,
                projectName: project.name,
                isAdmin: isAdmin,
                onUpdateProgress: onUpdateProgress,
                onAddMembers: onAddMembers,
                onOpenChat: onOpenChat,
                onDeleteProject: onDeleteProject,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Project Identity Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Project Avatar / Badge with project color
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      projectColor,
                      projectColor.withValues(alpha: 0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: projectColor.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  project.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 19,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Project Name & Created Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                        letterSpacing: -0.3,
                        height: 1.25,
                      ),
                    ),
                    if (project.creator != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.person_outline_rounded,
                              size: 13, color: c.textMuted),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Created by ${project.creator!.name}',
                              style: TextStyle(
                                fontSize: 12,
                                color: c.textMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          // Project Description
          if (project.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              project.description,
              style: TextStyle(
                fontSize: 13.5,
                color: c.textMuted,
                height: 1.45,
              ),
            ),
          ],

          const SizedBox(height: 16),
          Divider(height: 1, color: c.border.withValues(alpha: 0.7)),
          const SizedBox(height: 12),

          // Status & Deadline Badges Row
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Status Pill
              _buildStatusPill(c, project.status),

              // Deadline Chip
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: c.pageBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 12, color: c.textMuted),
                    const SizedBox(width: 5),
                    Text(
                      project.formattedDeadline,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              // Color Accent Dot
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: projectColor.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: projectColor.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: projectColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Accent',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: projectColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(AppColors c, String status) {
    Color bg;
    Color fg;
    String label;

    switch (status.toLowerCase()) {
      case 'completed':
        bg = const Color(0xFFE8F5E9);
        fg = const Color(0xFF2E7D32);
        label = 'Completed';
        break;
      case 'in_progress':
      case 'active':
        bg = c.accentSoft;
        fg = c.accentStrong;
        label = 'In Progress';
        break;
      case 'planning':
      case 'pending':
        bg = const Color(0xFFFFF8E1);
        fg = const Color(0xFFF57F17);
        label = 'Planning';
        break;
      case 'on_hold':
      case 'paused':
        bg = const Color(0xFFFFEBEE);
        fg = const Color(0xFFC62828);
        label = 'On Hold';
        break;
      default:
        bg = c.pageBg;
        fg = c.textPrimary;
        label = status.toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: fg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
