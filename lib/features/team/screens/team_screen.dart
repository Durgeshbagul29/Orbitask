import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/shared/models/user.dart';
import 'package:sarachat/features/projects/models/project_model.dart';
import 'package:sarachat/shared/widgets/avatar.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/settings/screens/user_details_screen.dart';
import 'package:sarachat/features/tasks/controllers/task_controller.dart';
import 'package:sarachat/features/issues/controllers/issue_controller.dart';
import 'package:sarachat/features/projects/services/project_service.dart';
import 'package:sarachat/features/projects/controllers/project_controller.dart';

class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<AppUser> _users = [];
  bool _isLoading = false;
  UserRole? _selectedRoleFilter;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchTeamMembers();
    if (TaskController.instance.allTasks.isEmpty &&
        !TaskController.instance.isAllTasksLoading) {
      TaskController.instance.fetchAllTasks();
    }
    if (IssueController.instance.issues.isEmpty &&
        !IssueController.instance.isLoading) {
      IssueController.instance.fetchIssues();
    }
    if (ProjectController.instance.projects.isEmpty) {
      ProjectController.instance.fetchProjects();
    }
  }

  Future<void> _fetchTeamMembers() async {
    setState(() => _isLoading = true);
    try {
      final members = await const ProjectService().getAllUsers();
      if (mounted) {
        setState(() {
          _users = members.map((m) => m.toAppUser()).toList();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<AppUser> get _filteredUsers {
    return _users.where((user) {
      // Role filter
      if (_selectedRoleFilter != null && user.role != _selectedRoleFilter) {
        return false;
      }
      // Search query
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchName = user.name.toLowerCase().contains(query);
        final matchTitle = user.title.toLowerCase().contains(query);
        final matchEmail = user.email.toLowerCase().contains(query);
        final matchPhone = user.phone.toLowerCase().contains(query);
        final matchRole = user.role.label.toLowerCase().contains(query);
        if (!matchName &&
            !matchTitle &&
            !matchEmail &&
            !matchPhone &&
            !matchRole) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  List<ProjectModel> _getUserProjects(String userId) {
    return ProjectController.instance.projects;
  }

  void _showMemberDetails(AppUser user) {
    final c = context.colors;
    final projects = _getUserProjects(user.id);
    final userTasks = TaskController.instance.allTasks.where((t) {
      if (t.assignedTo?.toString() == user.id) return true;
      if (t.assignee?.id?.toString() == user.id) return true;
      if (t.assignee?.name.toLowerCase() == user.name.toLowerCase())
        return true;
      if (t.assignees.any((a) =>
          a.id?.toString() == user.id ||
          a.name.toLowerCase() == user.name.toLowerCase())) {
        return true;
      }
      return false;
    }).toList();

    final userIssues = IssueController.instance.issues.where((i) {
      if (i.assignedTo?.toString() == user.id) return true;
      if (i.assignee?.id.toString() == user.id) return true;
      if (i.assignee?.name.toLowerCase() == user.name.toLowerCase())
        return true;
      return false;
    }).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Stack(
                      children: [
                        UserAvatar(user: user, size: 64),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981),
                              shape: BoxShape.circle,
                              border: Border.all(color: c.surface, width: 2.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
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
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _RoleBadge(role: user.role),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            user.title,
                            style: TextStyle(
                              fontSize: 13,
                              color: c.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Contact Details Row
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.pageBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.border),
                  ),
                  child: Column(
                    children: [
                      _ContactTile(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: user.email,
                        onCopy: () {
                          Clipboard.setData(ClipboardData(text: user.email));
                          AppToast.success('Email copied to clipboard');
                        },
                      ),
                      const Divider(height: 16),
                      _ContactTile(
                        icon: Icons.phone_outlined,
                        label: 'Phone',
                        value: user.phone,
                        onCopy: () {
                          Clipboard.setData(ClipboardData(text: user.phone));
                          AppToast.success('Phone copied to clipboard');
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                // Quick Statistics
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        label: 'Projects',
                        value: '${projects.length}',
                        icon: Icons.workspaces_outlined,
                        color: c.accent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricCard(
                        label: 'Assigned Tasks',
                        value: '${userTasks.length}',
                        icon: Icons.task_alt_rounded,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricCard(
                        label: 'Open Issues',
                        value: '${userIssues.length}',
                        icon: Icons.bug_report_outlined,
                        color: const Color(0xFFF59E0B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Assigned Projects Section
                const Text(
                  'Assigned Projects',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                if (projects.isEmpty)
                  Text(
                    'Not currently assigned to any active projects.',
                    style: TextStyle(fontSize: 13, color: c.textMuted),
                  )
                else
                  ...projects.map((p) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: c.pageBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: c.accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                p.name
                                    .substring(0, p.name.length >= 2 ? 2 : 1)
                                    .toUpperCase(),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  color: c.accent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  Text(
                                    '${p.progress}% completed · ${p.tasksCount} tasks',
                                    style: TextStyle(
                                        fontSize: 11.5, color: c.textMuted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UserDetailsScreen(
                            userId: user.id,
                            userName: user.name,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.person_search_rounded, size: 18),
                    label: const Text('View Full Profile & Analytics'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          AppToast.info('Calling ${user.name}...');
                        },
                        icon: const Icon(Icons.call_rounded, size: 18),
                        label: const Text('Call'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: c.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          AppToast.success(
                              'Opening direct conversation with ${user.name}');
                        },
                        icon: const Icon(Icons.chat_bubble_outline_rounded,
                            size: 18),
                        label: const Text('Message'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final users = _filteredUsers;

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: c.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Team Members',
              style: TextStyle(
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            Text(
              '${_users.length} colleagues across all departments',
              style: TextStyle(fontSize: 11.5, color: c.textMuted),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Search Box & Role Filters Header
            Container(
              color: c.surface,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: (val) =>
                        setState(() => _searchQuery = val.trim()),
                    decoration: InputDecoration(
                      hintText: 'Search members by name, title, role...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: c.pageBg,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: c.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: c.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Role Filter Pills
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'All (${_users.length})',
                          isSelected: _selectedRoleFilter == null,
                          onTap: () =>
                              setState(() => _selectedRoleFilter = null),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label:
                              'Admin (${_users.where((u) => u.role == UserRole.admin).length})',
                          isSelected: _selectedRoleFilter == UserRole.admin,
                          onTap: () => setState(
                              () => _selectedRoleFilter = UserRole.admin),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label:
                              'Manager (${_users.where((u) => u.role == UserRole.manager).length})',
                          isSelected: _selectedRoleFilter == UserRole.manager,
                          onTap: () => setState(
                              () => _selectedRoleFilter = UserRole.manager),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label:
                              'Employee (${_users.where((u) => u.role == UserRole.employee).length})',
                          isSelected: _selectedRoleFilter == UserRole.employee,
                          onTap: () => setState(
                              () => _selectedRoleFilter = UserRole.employee),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Members List
            Expanded(
              child: _isLoading && _users.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : users.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_search_rounded,
                                  size: 54, color: c.textMuted),
                              const SizedBox(height: 12),
                              const Text(
                                'No team members found',
                                style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Try adjusting your search query or role filter.',
                                style:
                                    TextStyle(fontSize: 13, color: c.textMuted),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          itemCount: users.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (ctx, index) {
                            final user = users[index];
                            final userProjects = _getUserProjects(user.id);

                            return Container(
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: c.border),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => _showMemberDetails(user),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Stack(
                                        children: [
                                          UserAvatar(user: user, size: 48),
                                          Positioned(
                                            right: 0,
                                            bottom: 0,
                                            child: Container(
                                              width: 12,
                                              height: 12,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF10B981),
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                    color: c.surface, width: 2),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    user.name,
                                                    style: const TextStyle(
                                                      fontFamily: 'Sora',
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 14.5,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                _RoleBadge(role: user.role),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              user.title,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: c.textMuted,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Icon(Icons.workspaces_outlined,
                                                    size: 13, color: c.accent),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${userProjects.length} ${userProjects.length == 1 ? "project" : "projects"}',
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    color: c.textMuted,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text('•',
                                                    style: TextStyle(
                                                        color: c.border,
                                                        fontSize: 10)),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    user.email,
                                                    style: TextStyle(
                                                      fontSize: 11.5,
                                                      color: c.textFaint,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final UserRole role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    switch (role) {
      case UserRole.admin:
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFFDC2626);
        break;
      case UserRole.manager:
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFD97706);
        break;
      case UserRole.employee:
        bg = const Color(0xFFE0E7FF);
        fg = const Color(0xFF4F46E5);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '${role.emoji} ${role.label}',
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? c.accent : c.pageBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? c.accent : c.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : c.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onCopy;

  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Icon(icon, size: 18, color: c.accent),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: c.textMuted),
              ),
              Text(
                value,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy_rounded, size: 16),
          tooltip: 'Copy $label',
          onPressed: onCopy,
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: c.textMuted,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
