import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/models/admin_user.dart';
import 'package:projectchat/features/personalization/services/admin_store.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/personalization/screens/admin/add_edit_user/add_edit_user_screen.dart';
import 'package:projectchat/features/personalization/screens/admin/invitations/team_invitations_screen.dart';

import '../../../../../../../data/models/user.dart';

/// Admin Console Overview / Users tab widget
class AdminConsoleOverview extends StatefulWidget {
  const AdminConsoleOverview({super.key});

  @override
  State<AdminConsoleOverview> createState() => _AdminConsoleOverviewState();
}

// Backward compatibility alias
typedef UsersTab = AdminConsoleOverview;

class _AdminConsoleOverviewState extends State<AdminConsoleOverview> {
  final AdminStore _store = AdminStore.instance;
  final TextEditingController _searchCtrl = TextEditingController();

  String _searchQuery = '';
  UserRole? _roleFilter;
  bool? _statusFilter; // null => all, true => active, false => inactive

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openInvitations() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TeamInvitationsScreen()),
    ).then((_) => setState(() {}));
  }

  void _openEditUser(AdminUser user) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditUserScreen(user: user)),
    ).then((_) => setState(() {}));
  }

  void _toggleUserStatus(AdminUser user) {
    final newStatus = _store.toggleUserStatus(user.id);
    if (newStatus) {
      AppToast.success('User "${user.name}" activated successfully');
    } else {
      AppToast.warning('User "${user.name}" deactivated successfully');
    }
  }

  void _confirmDeleteUser(AdminUser user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ctx.colors.danger.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.delete_outline_rounded,
                  color: ctx.colors.danger, size: 22),
            ),
            const SizedBox(width: 12),
            const Text('Delete User?'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${user.name}" (${user.email})? This action cannot be undone.',
          style: const TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: ctx.colors.danger),
            onPressed: () {
              Navigator.pop(ctx);
              _store.deleteUser(user.id);
              AppToast.error('User "${user.name}" deleted successfully');
            },
            child: const Text('Delete User'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final allUsers = _store.users;

        final filtered = allUsers.where((u) {
          // Search query
          if (_searchQuery.isNotEmpty) {
            final q = _searchQuery.toLowerCase();
            final matches = u.name.toLowerCase().contains(q) ||
                u.email.toLowerCase().contains(q) ||
                u.title.toLowerCase().contains(q);
            if (!matches) return false;
          }

          // Role filter
          if (_roleFilter != null && u.role != _roleFilter) return false;

          // Status filter
          if (_statusFilter != null && u.isActive != _statusFilter)
            return false;

          return true;
        }).toList();

        final totalCount = allUsers.length;
        final activeCount = allUsers.where((u) => u.isActive).length;

        return Column(
          children: [
            // Top Search & Metrics Bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              color: c.surface,
              child: Column(
                children: [
                  // Search Field
                  TextField(
                    controller: _searchCtrl,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search by user name, email, role or title...',
                      hintStyle: TextStyle(fontSize: 13, color: c.textMuted),
                      prefixIcon: Icon(Icons.search_rounded,
                          size: 20, color: c.textMuted),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                setState(() {
                                  _searchCtrl.clear();
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: c.pageBg,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: c.border)),
                    ),
                    onChanged: (val) =>
                        setState(() => _searchQuery = val.trim()),
                  ),
                  const SizedBox(height: 10),

                  // Filter Chips Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        // Role Filters
                        _FilterChip(
                          label: 'All Roles ($totalCount)',
                          isSelected: _roleFilter == null,
                          onTap: () => setState(() => _roleFilter = null),
                        ),
                        const SizedBox(width: 6),
                        _FilterChip(
                          label: 'Admins',
                          isSelected: _roleFilter == UserRole.admin,
                          onTap: () =>
                              setState(() => _roleFilter = UserRole.admin),
                        ),
                        const SizedBox(width: 6),
                        _FilterChip(
                          label: 'Managers',
                          isSelected: _roleFilter == UserRole.manager,
                          onTap: () =>
                              setState(() => _roleFilter = UserRole.manager),
                        ),
                        const SizedBox(width: 6),
                        _FilterChip(
                          label: 'Employees',
                          isSelected: _roleFilter == UserRole.employee,
                          onTap: () =>
                              setState(() => _roleFilter = UserRole.employee),
                        ),
                        const SizedBox(width: 10),
                        Container(width: 1, height: 20, color: c.border),
                        const SizedBox(width: 10),

                        // Status Filters
                        _FilterChip(
                          label: 'Active ($activeCount)',
                          isSelected: _statusFilter == true,
                          color: c.accent,
                          onTap: () => setState(() => _statusFilter =
                              _statusFilter == true ? null : true),
                        ),
                        const SizedBox(width: 6),
                        _FilterChip(
                          label: 'Inactive (${totalCount - activeCount})',
                          isSelected: _statusFilter == false,
                          color: c.textMuted,
                          onTap: () => setState(() => _statusFilter =
                              _statusFilter == false ? null : false),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1),

            // User List
            Expanded(
              child: _store.isLoading && _store.users.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () => _store.fetchUsers(),
                      child: filtered.isEmpty
                          ? Center(
                              child: SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.person_search_rounded,
                                        size: 54, color: c.textFaint),
                                    const SizedBox(height: 12),
                                    Text(
                                      'No users found',
                                      style: TextStyle(
                                          fontFamily: 'Sora',
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: c.textPrimary),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _searchQuery.isNotEmpty
                                          ? 'Try adjusting your search query or filters.'
                                          : 'No users match current criteria.',
                                      style: TextStyle(
                                          fontSize: 13, color: c.textMuted),
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton.icon(
                                      onPressed: _openInvitations,
                                      icon: const Icon(Icons.outgoing_mail,
                                          size: 18),
                                      label: const Text('Invite Team Members'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  const EdgeInsets.fromLTRB(16, 12, 16, 80),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final user = filtered[index];
                                return _buildUserCard(user, c);
                              },
                            ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildUserCard(AdminUser user, AppColors c) {
    Color roleColor;
    switch (user.role) {
      case UserRole.admin:
        roleColor = c.secondary;
        break;
      case UserRole.manager:
        roleColor = c.info;
        break;
      case UserRole.employee:
        roleColor = c.accent;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Main Info Row
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 8, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar with Status Badge Dot
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: colorForName(user.name),
                      child: Text(
                        user.initials,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: user.isActive ? c.accent : c.textFaint,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),

                // Name & Metadata
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user.name,
                              style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Role Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: roleColor.withAlpha(25),
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: roleColor.withAlpha(70)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(user.role.icon,
                                    size: 11, color: roleColor),
                                const SizedBox(width: 4),
                                Text(
                                  user.role.label,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: roleColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.title,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: c.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.email_outlined,
                              size: 12, color: c.textFaint),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              user.email,
                              style:
                                  TextStyle(fontSize: 11, color: c.textMuted),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 3-dot (⋮) Popup Action Menu
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded),
                  tooltip: 'User options',
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: c.border)),
                  color: Colors.white,
                  elevation: 6,
                  onSelected: (val) {
                    if (val == 'edit') {
                      _openEditUser(user);
                    } else if (val == 'status') {
                      _toggleUserStatus(user);
                    } else if (val == 'delete') {
                      _confirmDeleteUser(user);
                    }
                  },
                  itemBuilder: (ctx) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined,
                              size: 18, color: c.textPrimary),
                          const SizedBox(width: 10),
                          const Text('Edit User',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'status',
                      child: Row(
                        children: [
                          Icon(
                            user.isActive
                                ? Icons.block_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 18,
                            color: user.isActive ? c.secondary : c.accent,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            user.isActive ? 'Deactivate User' : 'Activate User',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: user.isActive ? c.secondary : c.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded,
                              size: 18, color: c.danger),
                          const SizedBox(width: 10),
                          Text('Delete User',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: c.danger)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1, thickness: 1),

          // Bottom Metadata Summary
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                // Projects badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: c.pageBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.folder_outlined,
                          size: 11, color: c.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        '${user.projectsCount} ${user.projectsCount == 1 ? "Project" : "Projects"}',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Status badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: user.isActive ? c.accentSoft : c.pageBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: user.isActive
                            ? c.accent.withAlpha(60)
                            : c.border),
                  ),
                  child: Text(
                    user.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: user.isActive ? c.accentStrong : c.textFaint,
                    ),
                  ),
                ),

                const Spacer(),

                Text(
                  user.lastActive,
                  style: TextStyle(
                    fontSize: 11,
                    color: c.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final activeColor = color ?? c.accent;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withAlpha(25) : c.pageBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : c.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? (color != null ? activeColor : c.accentStrong)
                : c.textMuted,
          ),
        ),
      ),
    );
  }
}
