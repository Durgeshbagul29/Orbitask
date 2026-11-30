import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// KPI summary banner displaying counts for Pending, Accepted, and Expired invitations
class TeamInvitationsKpiBanner extends StatelessWidget {
  final int pendingCount;
  final int acceptedCount;
  final int expiredCount;

  const TeamInvitationsKpiBanner({
    super.key,
    required this.pendingCount,
    required this.acceptedCount,
    required this.expiredCount,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: c.pageBg,
      child: Row(
        children: [
          _buildKpiItem(
            context: context,
            label: 'Pending Dispatches',
            value: '$pendingCount',
            color: c.warning,
            icon: Icons.schedule_rounded,
          ),
          const SizedBox(width: 12),
          _buildKpiItem(
            context: context,
            label: 'Accepted',
            value: '$acceptedCount',
            color: c.accent,
            icon: Icons.check_circle_outline_rounded,
          ),
          const SizedBox(width: 12),
          _buildKpiItem(
            context: context,
            label: 'Expired',
            value: '$expiredCount',
            color: c.danger,
            icon: Icons.timer_off_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildKpiItem({
    required BuildContext context,
    required String label,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    final c = context.colors;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: c.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
