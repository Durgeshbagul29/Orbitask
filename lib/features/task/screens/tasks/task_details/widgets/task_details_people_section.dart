import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/avatar.dart';
import 'package:projectchat/features/personalization/screens/user_details/user_details_screen.dart';
import 'package:projectchat/features/task/models/task_details_model.dart';

class TaskDetailsPeopleSection extends StatelessWidget {
  final TaskDetailsItem task;

  const TaskDetailsPeopleSection({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.group_outlined, size: 18, color: c.accent),
              const SizedBox(width: 8),
              Text(
                'People & Ownership',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _PersonRow(
            roleLabel: 'Assignee',
            user: task.assignee,
            roleColor: const Color(0xFF10B981),
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: c.border),
          const SizedBox(height: 12),
          _PersonRow(
            roleLabel: 'Created By',
            user: task.creator,
            roleColor: const Color(0xFF6D5BD0),
          ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  final String roleLabel;
  final TaskDetailsUser? user;
  final Color roleColor;

  const _PersonRow({
    required this.roleLabel,
    required this.user,
    required this.roleColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (user == null) {
      return Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: c.border, shape: BoxShape.circle),
            child: Icon(Icons.person_outline, color: c.textMuted),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                roleLabel,
                style: TextStyle(fontSize: 11, color: c.textMuted),
              ),
              Text(
                'Unassigned',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UserDetailsScreen(
              userId: user!.id,
              userName: user!.name,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            UserAvatar(
              name: user!.name,
              initials: user!.initials,
              avatarUrl: user!.avatarUrl,
              avatarColor: user!.avatarColor,
              size: 42,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        roleLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: roleColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: c.pageBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: c.border),
                        ),
                        child: Text(
                          user!.role.toUpperCase(),
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user!.name,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  if (user!.title.isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(
                      user!.title,
                      style: TextStyle(fontSize: 12, color: c.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.textMuted),
          ],
        ),
      ),
    );
  }
}
