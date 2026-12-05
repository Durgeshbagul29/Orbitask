import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/avatar.dart';
import 'package:projectchat/features/task/models/task_details_model.dart';

class TaskDetailsProjectCard extends StatelessWidget {
  final TaskDetailsProject project;

  const TaskDetailsProjectCard({
    super.key,
    required this.project,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      width: double.infinity,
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
              Icon(Icons.folder_special_outlined,
                  size: 18, color: project.color),
              const SizedBox(width: 8),
              Text(
                'Linked Project',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: project.color.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  project.statusDisplay,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: project.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            project.name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          if (project.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              project.description,
              style: TextStyle(fontSize: 13, color: c.textMuted, height: 1.4),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Overall Progress',
                style: TextStyle(fontSize: 12.5, color: c.textMuted),
              ),
              Text(
                '${project.progress}%',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: project.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: project.progress / 100,
              minHeight: 6,
              backgroundColor: c.pageBg,
              valueColor: AlwaysStoppedAnimation<Color>(project.color),
            ),
          ),
          if (project.members.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                SizedBox(
                  height: 28,
                  width: (project.members.length.clamp(1, 4) * 20.0) + 12,
                  child: Stack(
                    children: List.generate(
                      project.members.length.clamp(1, 4),
                      (index) {
                        final member = project.members[index];
                        return Positioned(
                          left: index * 18.0,
                          child: UserAvatar(
                            name: member.user.name,
                            initials: member.user.initials,
                            avatarUrl: member.user.avatarUrl,
                            avatarColor: member.user.avatarColor,
                            size: 26,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${project.members.length} project member${project.members.length > 1 ? "s" : ""}',
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
