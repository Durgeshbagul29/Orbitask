import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/task/screens/tasks/task_details/task_details_screen.dart';
import '../../../controllers/calendar_controller.dart';
import '../../../models/calendar_event_model.dart';
import 'calendar_delete_dialog.dart';
import 'calendar_event_details_sheet.dart';
import 'create_edit_event_dialog.dart';

/// Professional Calendar Event Card matching the app's Task Details UI design language.
class CalendarEventCard extends StatelessWidget {
  final CalendarEventModel event;
  final CalendarController controller;

  const CalendarEventCard({
    super.key,
    required this.event,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final projectColor = event.project?.parsedColor ?? c.accent;

    return InkWell(
      onTap: () => CalendarEventDetailsSheet.show(
        context,
        event: event,
        controller: controller,
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border.withAlpha(80)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Type Badge + Priority Chip + 3-dot Menu
            Row(
              children: [
                // Type Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: event.typeColor.withAlpha(22),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: event.typeColor.withAlpha(60), width: 0.8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(event.typeIcon, size: 13, color: event.typeColor),
                      const SizedBox(width: 4),
                      Text(
                        event.typeLabel,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: event.typeColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),

                // Priority Chip
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: event.priorityColor.withAlpha(18),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 5.5,
                        height: 5.5,
                        decoration: BoxDecoration(
                          color: event.priorityColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        event.priority.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: event.priorityColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Task Status badge if task
                if (event.isTask && event.status != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: c.pageBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: c.border),
                    ),
                    child: Text(
                      event.status!.replaceAll('_', ' ').toUpperCase(),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: c.textMuted,
                      ),
                    ),
                  ),
                ],

                const Spacer(),

                // 3-Dot Action Menu
                _buildActionMenu(context, c),
              ],
            ),

            const SizedBox(height: 10),

            // Event Title
            Text(
              event.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14.5,
                color: c.textPrimary,
                height: 1.3,
              ),
            ),

            if (event.notes != null && event.notes!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                event.notes!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: c.textMuted,
                  height: 1.3,
                ),
              ),
            ],

            const SizedBox(height: 12),
            Divider(height: 1, color: c.border.withAlpha(50)),
            const SizedBox(height: 10),

            // Bottom Row: Date/Time + Project badge + Assignee
            Row(
              children: [
                // Date & Time
                Icon(Icons.access_time_rounded, size: 14, color: c.textMuted),
                const SizedBox(width: 5),
                Text(
                  event.formattedDate,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: c.textMuted,
                  ),
                ),
                if (event.formattedTime.isNotEmpty) ...[
                  Text(
                    ' · ${event.formattedTime}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: c.accent,
                    ),
                  ),
                ],

                const Spacer(),

                // Project Badge
                if (event.project != null) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: projectColor.withAlpha(20),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                          color: projectColor.withAlpha(60), width: 0.8),
                    ),
                    child: Text(
                      event.project!.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: projectColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],

                // Assignee Avatar
                if (event.assignee != null)
                  Tooltip(
                    message: 'Assigned to ${event.assignee!.name}',
                    child: CircleAvatar(
                      radius: 11,
                      backgroundColor: event.assignee!.parsedAvatarColor,
                      backgroundImage: event.assignee!.avatarUrl != null &&
                              event.assignee!.avatarUrl!.isNotEmpty
                          ? NetworkImage(event.assignee!.avatarUrl!)
                          : null,
                      child: (event.assignee!.avatarUrl == null ||
                              event.assignee!.avatarUrl!.isEmpty)
                          ? Text(
                              event.assignee!.initials ?? 'U',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 8.5,
                              ),
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionMenu(BuildContext context, AppColors c) {
    return SizedBox(
      width: 24,
      height: 24,
      child: PopupMenuButton<String>(
        padding: EdgeInsets.zero,
        icon: Icon(Icons.more_vert_rounded, size: 18, color: c.textMuted),
        tooltip: 'Event actions',
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.border),
        ),
        color: c.surface,
        onSelected: (action) {
          if (action == 'details') {
            CalendarEventDetailsSheet.show(
              context,
              event: event,
              controller: controller,
            );
          } else if (action == 'edit') {
            CreateEditEventDialog.show(
              context,
              controller: controller,
              initialEvent: event,
            );
          } else if (action == 'delete') {
            CalendarDeleteDialog.show(
              context,
              event: event,
              controller: controller,
            );
          } else if (action == 'task' && event.taskId != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TaskDetailsScreen(taskId: event.taskId!),
              ),
            );
          }
        },
        itemBuilder: (ctx) => [
          PopupMenuItem<String>(
            value: 'details',
            height: 38,
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 16, color: c.textPrimary),
                const SizedBox(width: 8),
                Text('View Details',
                    style: TextStyle(fontSize: 12.5, color: c.textPrimary)),
              ],
            ),
          ),
          if (event.isTask && event.taskId != null) ...[
            PopupMenuItem<String>(
              value: 'task',
              height: 38,
              child: Row(
                children: [
                  Icon(Icons.task_alt_rounded, size: 16, color: c.accent),
                  const SizedBox(width: 8),
                  Text('Go to Task #${event.taskId}',
                      style: TextStyle(fontSize: 12.5, color: c.textPrimary)),
                ],
              ),
            ),
          ],
          if (!event.isTask) ...[
            PopupMenuItem<String>(
              value: 'edit',
              height: 38,
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, size: 16, color: c.textPrimary),
                  const SizedBox(width: 8),
                  Text('Edit Event',
                      style: TextStyle(fontSize: 12.5, color: c.textPrimary)),
                ],
              ),
            ),
            const PopupMenuDivider(height: 1),
            const PopupMenuItem<String>(
              value: 'delete',
              height: 38,
              child: Row(
                children: [
                  Icon(Icons.delete_outline_rounded,
                      size: 16, color: Colors.redAccent),
                  SizedBox(width: 8),
                  Text(
                    'Delete Event',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.redAccent,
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
