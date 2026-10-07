import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/features/projects/models/project_member_model.dart';

/// Members Section displaying project team members, roles, count badge, and member addition.
class ProjectMembersSection extends StatelessWidget {
  final List<ProjectMemberModel> members;
  final bool canManageMembers;
  final VoidCallback onAddMemberTap;
  final ValueChanged<ProjectMemberModel> onMemberTap;

  const ProjectMembersSection({
    super.key,
    required this.members,
    required this.canManageMembers,
    required this.onAddMemberTap,
    required this.onMemberTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'Team Members',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: c.accentSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${members.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.accentStrong,
                    ),
                  ),
                ),
              ],
            ),
            if (canManageMembers)
              InkWell(
                onTap: onAddMemberTap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: c.accentSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: c.accent.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person_add_rounded,
                          size: 14, color: c.accentStrong),
                      const SizedBox(width: 4),
                      Text(
                        'Add Member',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.accentStrong,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Members Container Card
        if (members.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border.withValues(alpha: 0.8)),
            ),
            alignment: Alignment.center,
            child: Column(
              children: [
                Icon(Icons.group_off_rounded, size: 36, color: c.textMuted),
                const SizedBox(height: 8),
                Text(
                  'No members assigned yet',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: c.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.border.withValues(alpha: 0.8)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: members.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 64,
                color: c.border.withValues(alpha: 0.5),
              ),
              itemBuilder: (context, index) {
                final member = members[index];
                return _buildMemberTile(context, member);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildMemberTile(BuildContext context, ProjectMemberModel member) {
    final c = context.colors;
    final avatarColor = member.color;

    return InkWell(
      onTap: () => onMemberTap(member),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          children: [
            // Avatar with Status Dot
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: avatarColor,
                  backgroundImage:
                      member.avatarUrl != null && member.avatarUrl!.isNotEmpty
                          ? NetworkImage(member.avatarUrl!)
                          : null,
                  child: member.avatarUrl == null || member.avatarUrl!.isEmpty
                      ? Text(
                          member.initials,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: member.isOnline
                          ? const Color(0xFF10B981)
                          : Colors.grey,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.surface, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),

            // Name, Title & Email
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          member.name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildRoleBadge(c, member.roleDisplay),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    member.title.isNotEmpty ? member.title : member.email,
                    style: TextStyle(
                      fontSize: 12,
                      color: c.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Trailing arrow or options icon
            Icon(Icons.chevron_right_rounded,
                size: 20, color: c.textMuted.withValues(alpha: 0.7)),

            /* Audio and Video call options commented out as feature is currently unavailable
            IconButton(
              icon: Icon(Icons.phone_outlined, size: 18, color: c.textMuted),
              onPressed: () {},
            ),
            IconButton(
              icon: Icon(Icons.videocam_outlined, size: 18, color: c.textMuted),
              onPressed: () {},
            ),
            */
          ],
        ),
      ),
    );
  }

  Widget _buildRoleBadge(AppColors c, String role) {
    Color bg;
    Color fg;

    switch (role.toLowerCase()) {
      case 'admin':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFD97706);
        break;
      case 'manager':
        bg = const Color(0xFFDBEAFE);
        fg = const Color(0xFF2563EB);
        break;
      case 'lead':
        bg = const Color(0xFFEDE9FE);
        fg = const Color(0xFF7C3AED);
        break;
      default:
        bg = c.pageBg;
        fg = c.textMuted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: fg,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
