import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/controllers/permission_catalog_controller.dart';
import 'package:projectchat/features/personalization/controllers/role_management_controller.dart';
import 'package:projectchat/features/personalization/screens/admin/add_edit_user/add_edit_user_screen.dart';
import 'package:projectchat/features/personalization/screens/admin/invitations/team_invitations_screen.dart';
import 'package:projectchat/features/personalization/services/admin_store.dart';
import 'widgets/audit_logs/admin_console_audit_logs.dart';
import 'widgets/overview/admin_console_overview.dart';
import 'widgets/permission/admin_console_permission_catalog.dart';
import 'widgets/roles/admin_console_roles_tab.dart';
import 'widgets/admin_console_tabs.dart';

/// Admin Console main screen managing layout, tab navigation, and composition
class AdminConsoleScreen extends StatefulWidget {
  const AdminConsoleScreen({super.key});

  @override
  State<AdminConsoleScreen> createState() => _AdminConsoleScreenState();
}

class _AdminConsoleScreenState extends State<AdminConsoleScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AdminStore _store = AdminStore.instance;
  final PermissionCatalogController _permController =
      PermissionCatalogController.instance;
  final RoleManagementController _roleController =
      RoleManagementController.instance;

  @override
  void initState() {
    super.initState();
    // 4 tabs: 0 = Overview (Users), 1 = Roles & Dynamic RBAC, 2 = Permission Catalog, 3 = Audit Logs
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });

    // Ensure live data is refreshed when entering Admin Console
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _store.refreshAll();
      _roleController.fetchRoles();
      _permController.fetchPermissions();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openInvitations() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TeamInvitationsScreen()),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openAddMember() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditUserScreen()),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AnimatedBuilder(
      animation: Listenable.merge([_store, _permController, _roleController]),
      builder: (context, _) {
        final totalUsers = _store.users.length;
        final totalLogs = _store.activityLogs.length;
        final totalRoles = _roleController.totalRoles;
        final totalPerms = _permController.totalPermissions;

        return Scaffold(
          backgroundColor: c.pageBg,
          appBar: AppBar(
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: c.textPrimary,
                size: 20,
              ),
              tooltip: 'Back',
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Admin Console',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Workspace Access & Policy Control',
                  style: TextStyle(
                    fontSize: 11,
                    color: c.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            bottom: AdminConsoleTabs(
              controller: _tabController,
              overviewCount: totalUsers,
              rolesCount: totalRoles,
              permissionsCount: totalPerms,
              auditLogsCount: totalLogs,
            ),
            actions: [
              if (_tabController.index == 0)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TextButton.icon(
                    onPressed: _openInvitations,
                    icon: const Icon(Icons.mark_email_unread_outlined, size: 18),
                    label: const Text('Invitations'),
                  ),
                )
              else if (_tabController.index == 1)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton(
                    tooltip: 'Refresh Roles',
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                    onPressed: () =>
                        _roleController.fetchRoles(isRefresh: true),
                  ),
                )
              else if (_tabController.index == 2)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton(
                    tooltip: 'Refresh Permissions',
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                    onPressed: () =>
                        _permController.fetchPermissions(isRefresh: true),
                  ),
                ),
            ],
          ),
          body: TabBarView(
            controller: _tabController,
            children: const [
              AdminConsoleOverview(),
              AdminConsoleRolesTab(),
              AdminConsolePermissionCatalog(),
              AdminConsoleAuditLogs(),
            ],
          ),
          floatingActionButton: _tabController.index == 0
              ? FloatingActionButton.extended(
                  heroTag: 'admin_add_member_fab',
                  onPressed: _openAddMember,
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
                  label: const Text(
                    'Add New Member',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                )
              : null,
        );
      },
    );
  }
}
