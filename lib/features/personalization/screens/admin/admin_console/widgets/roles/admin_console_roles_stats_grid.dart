import 'package:flutter/material.dart';
import 'package:projectchat/features/personalization/controllers/role_management_controller.dart';
import '../admin_console_stats_card.dart';

/// Summary statistics grid for Dynamic RBAC Roles
class AdminConsoleRolesStatsGrid extends StatelessWidget {
  final RoleManagementController roleController;

  const AdminConsoleRolesStatsGrid({
    super.key,
    required this.roleController,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 550;

        if (isWide) {
          return Row(
            children: [
              Expanded(
                child: AdminConsoleStatsCard(
                  title: 'Total Roles',
                  value: '${roleController.totalRoles}',
                  icon: Icons.shield_outlined,
                  color: const Color(0xFF6366F1),
                  subtitle: 'governed',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AdminConsoleStatsCard(
                  title: 'Custom Roles',
                  value: '${roleController.customRolesCount}',
                  icon: Icons.tune_rounded,
                  color: const Color(0xFFEC4899),
                  subtitle: 'custom defined',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AdminConsoleStatsCard(
                  title: 'System Scope',
                  value: '${roleController.systemRolesCount}',
                  icon: Icons.settings_suggest_rounded,
                  color: const Color(0xFF8B5CF6),
                  subtitle: 'workspace-wide',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AdminConsoleStatsCard(
                  title: 'Project Scope',
                  value: '${roleController.projectRolesCount}',
                  icon: Icons.folder_shared_rounded,
                  color: const Color(0xFF10B981),
                  subtitle: 'project-level',
                ),
              ),
            ],
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: AdminConsoleStatsCard(
                    title: 'Total Roles',
                    value: '${roleController.totalRoles}',
                    icon: Icons.shield_outlined,
                    color: const Color(0xFF6366F1),
                    subtitle: 'in workspace',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AdminConsoleStatsCard(
                    title: 'Custom Roles',
                    value: '${roleController.customRolesCount}',
                    icon: Icons.tune_rounded,
                    color: const Color(0xFFEC4899),
                    subtitle: 'custom',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AdminConsoleStatsCard(
                    title: 'System Scope',
                    value: '${roleController.systemRolesCount}',
                    icon: Icons.settings_suggest_rounded,
                    color: const Color(0xFF8B5CF6),
                    subtitle: 'workspace-wide',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AdminConsoleStatsCard(
                    title: 'Project Scope',
                    value: '${roleController.projectRolesCount}',
                    icon: Icons.folder_shared_rounded,
                    color: const Color(0xFF10B981),
                    subtitle: 'project-level',
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
