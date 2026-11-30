import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Navigation tabs widget for Admin Console
class AdminConsoleTabs extends StatelessWidget implements PreferredSizeWidget {
  final TabController controller;
  final int overviewCount;
  final int rolesCount;
  final int permissionsCount;
  final int auditLogsCount;

  const AdminConsoleTabs({
    super.key,
    required this.controller,
    this.overviewCount = 0,
    this.rolesCount = 0,
    this.permissionsCount = 0,
    this.auditLogsCount = 0,
  });

  @override
  Size get preferredSize => const Size.fromHeight(48);

  Widget _buildTab({
    required IconData icon,
    required String label,
    int? count,
  }) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(label),
          if (count != null && count > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          bottom: BorderSide(color: c.border, width: 1),
        ),
      ),
      child: TabBar(
        controller: controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: c.accent,
        indicatorWeight: 3,
        labelColor: c.accentStrong,
        unselectedLabelColor: c.textMuted,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        tabs: [
          _buildTab(
            icon: Icons.people_alt_outlined,
            label: 'Overview',
            count: overviewCount,
          ),
          _buildTab(
            icon: Icons.shield_outlined,
            label: 'Roles & RBAC',
            count: rolesCount,
          ),
          _buildTab(
            icon: Icons.verified_user_outlined,
            label: 'Permission Catalog',
            count: permissionsCount,
          ),
          _buildTab(
            icon: Icons.history_rounded,
            label: 'Audit Logs',
            count: auditLogsCount,
          ),
        ],
      ),
    );
  }
}
