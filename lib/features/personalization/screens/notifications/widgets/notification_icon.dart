import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Renders a styled icon badge based on the notification type
class NotificationIcon extends StatelessWidget {
  final String type;
  final double size;

  const NotificationIcon({
    super.key,
    required this.type,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    IconData iconData;
    Color iconColor;
    Color bgColor;

    switch (type.toLowerCase()) {
      case 'direct_message':
      case 'dm':
      case 'chat':
        iconData = Icons.chat_bubble_outline_rounded;
        iconColor = c.accent;
        bgColor = c.accentSoft;
        break;

      case 'mention':
        iconData = Icons.alternate_email_rounded;
        iconColor = c.info;
        bgColor = c.info.withValues(alpha: 0.12);
        break;

      case 'task':
      case 'task_deadline':
        iconData = Icons.check_circle_outline_rounded;
        iconColor = c.secondary;
        bgColor = c.secondarySoft;
        break;

      case 'project':
        iconData = Icons.workspaces_outlined;
        iconColor = c.accentStrong;
        bgColor = c.accentSoft;
        break;

      case 'comment':
        iconData = Icons.comment_outlined;
        iconColor = c.info;
        bgColor = c.info.withValues(alpha: 0.12);
        break;

      case 'assignment':
        iconData = Icons.assignment_ind_outlined;
        iconColor = c.secondary;
        bgColor = c.secondarySoft;
        break;

      default:
        iconData = Icons.notifications_none_rounded;
        iconColor = c.textMuted;
        bgColor = c.border.withValues(alpha: 0.4);
        break;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      alignment: Alignment.center,
      child: Icon(
        iconData,
        size: size * 0.5,
        color: iconColor,
      ),
    );
  }
}
