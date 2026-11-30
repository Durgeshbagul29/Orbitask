import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/personalization/controllers/permission_catalog_controller.dart';
import 'package:projectchat/features/personalization/controllers/role_management_controller.dart';
import 'package:projectchat/features/personalization/models/role_model.dart';
import 'package:projectchat/features/personalization/models/permission_model.dart';
import '../admin_console_header.dart';
import '../admin_console_loading.dart';
import '../admin_console_empty_state.dart';
import 'create_edit_role_dialog.dart';
import 'admin_console_roles_stats_grid.dart';
import 'admin_console_roles_search_filter.dart';
import 'admin_console_roles_selector_bar.dart';
import 'admin_console_role_details_card.dart';
import 'admin_console_role_capability_matrix.dart';
import 'admin_console_role_delete_dialog.dart';

/// Full Dynamic RBAC Roles & Capability Matrix Governance tab component
class AdminConsoleRolesTab extends StatefulWidget {
  const AdminConsoleRolesTab({super.key});

  @override
  State<AdminConsoleRolesTab> createState() => _AdminConsoleRolesTabState();
}

class _AdminConsoleRolesTabState extends State<AdminConsoleRolesTab> {
  final RoleManagementController _roleController = RoleManagementController.instance;
  final PermissionCatalogController _permController = PermissionCatalogController.instance;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = _roleController.searchQuery;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_roleController.hasData && !_roleController.isLoading) {
        _roleController.fetchRoles();
      }
      if (!_permController.hasData && !_permController.isLoading) {
        _permController.fetchPermissions();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openCreateRole() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const CreateEditRoleDialog(),
    );
  }

  void _openEditRole(RoleModel role) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CreateEditRoleDialog(roleToEdit: role),
    );
  }

  Future<void> _confirmDeleteRole(RoleModel role) async {
    final confirmed = await AdminConsoleRoleDeleteDialog.show(context, role);

    if (confirmed == true) {
      try {
        final success = await _roleController.deleteRole(role.id);
        if (success) {
          AppToast.success('Role "${role.displayName}" deleted.');
        }
      } catch (e) {
        AppToast.error('Could not delete role: ${e.toString()}');
      }
    }
  }

  Future<void> _togglePermission(RoleModel role, PermissionModel perm, bool granted) async {
    if (role.name.toLowerCase() == 'admin' || role.name.toLowerCase() == 'administrator') {
      AppToast.info('Administrator role permissions are immutable.');
      return;
    }

    try {
      final success = await _roleController.togglePermissionOnRole(
        roleId: role.id,
        permissionName: perm.name,
        granted: granted,
      );

      if (success) {
        AppToast.success(
          '${granted ? "Granted" : "Revoked"} "${perm.displayName}" for ${role.displayName}',
        );
      }
    } catch (e) {
      AppToast.error('Failed to update permission: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AnimatedBuilder(
      animation: Listenable.merge([_roleController, _permController]),
      builder: (context, _) {
        if (_roleController.isLoading && !_roleController.isRefreshing) {
          return Column(
            children: [
              AdminConsoleHeader(
                title: 'Dynamic RBAC & Roles',
                subtitle: 'Manage workspace access levels and capability matrix',
                countBadge: _roleController.totalRoles > 0 ? _roleController.totalRoles : null,
                badgeLabel: 'Roles',
              ),
              const Expanded(
                child: AdminConsoleLoading(showStats: true, categoryCount: 4),
              ),
            ],
          );
        }

        if (_roleController.hasError && !_roleController.hasData) {
          return Column(
            children: [
              const AdminConsoleHeader(
                title: 'Dynamic RBAC & Roles',
                subtitle: 'Manage workspace access levels and capability matrix',
              ),
              Expanded(
                child: AdminConsoleEmptyState.error(
                  message: _roleController.errorMessage ?? 'Failed to load roles matrix',
                  onRetry: () => _roleController.fetchRoles(),
                ),
              ),
            ],
          );
        }

        final roles = _roleController.filteredRoles;
        final selectedRole = _roleController.selectedRole ?? (roles.isNotEmpty ? roles.first : null);

        return RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              _roleController.fetchRoles(isRefresh: true),
              _permController.fetchPermissions(isRefresh: true),
            ]);
          },
          color: c.accent,
          backgroundColor: c.surface,
          child: ListView(
            padding: EdgeInsets.zero,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              // Header
              AdminConsoleHeader(
                title: 'Dynamic RBAC & Roles',
                subtitle: 'Manage workspace access levels and capability matrix',
                countBadge: _roleController.totalRoles,
                badgeLabel: 'Roles',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Refresh Roles',
                      icon: Icon(Icons.refresh_rounded, color: c.accent, size: 20),
                      onPressed: () {
                        _roleController.fetchRoles(isRefresh: true);
                        _permController.fetchPermissions(isRefresh: true);
                      },
                    ),
                    const SizedBox(width: 4),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        visualDensity: VisualDensity.compact,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: _openCreateRole,
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('New Role', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats Grid Component
                    AdminConsoleRolesStatsGrid(roleController: _roleController),

                    const SizedBox(height: 16),

                    // Search & Scope Filters Component
                    AdminConsoleRolesSearchFilter(
                      searchController: _searchCtrl,
                      roleController: _roleController,
                    ),

                    const SizedBox(height: 16),

                    // Role Selection Pills Carousel Component
                    AdminConsoleRolesSelectorBar(
                      roles: roles,
                      selectedRole: selectedRole,
                      onRoleSelected: (r) => _roleController.selectRole(r),
                    ),

                    const SizedBox(height: 16),

                    // Selected Role Summary & Actions Card Component
                    if (selectedRole != null)
                      AdminConsoleRoleDetailsCard(
                        role: selectedRole,
                        onEdit: () => _openEditRole(selectedRole),
                        onDelete: () => _confirmDeleteRole(selectedRole),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.border),
                        ),
                        child: Center(
                          child: Text(
                            'No roles found matching filters.',
                            style: TextStyle(color: c.textMuted, fontSize: 13),
                          ),
                        ),
                      ),

                    const SizedBox(height: 16),

                    // Capability Matrix for Selected Role Component
                    if (selectedRole != null)
                      AdminConsoleRoleCapabilityMatrix(
                        role: selectedRole,
                        groupedPermissions: _permController.permissionsByCategory,
                        onTogglePermission: _togglePermission,
                      ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
