import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/features/admin/data/services/admin_store.dart';
import 'package:sarachat/features/admin/widgets/users_tab.dart';
import 'package:sarachat/features/admin/widgets/permissions_tab.dart';
import 'package:sarachat/features/admin/widgets/activity_logs_tab.dart';
import 'package:sarachat/features/admin/screens/add_edit_user_screen.dart';

class AdminConsoleScreen extends StatefulWidget {
  const AdminConsoleScreen({super.key});

  @override
  State<AdminConsoleScreen> createState() => _AdminConsoleScreenState();
}

class _AdminConsoleScreenState extends State<AdminConsoleScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AdminStore _store = AdminStore.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openAddUser() {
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
      animation: _store,
      builder: (context, _) {
        final totalUsers = _store.users.length;
        final totalPerms = _store.permissions.length;
        final totalLogs = _store.activityLogs.length;

        return Scaffold(
          backgroundColor: c.pageBg,
          appBar: AppBar(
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
                      fontWeight: FontWeight.w700),
                ),
                Text(
                  'Workspace Access & Policy Control',
                  style: TextStyle(
                      fontSize: 11,
                      color: c.textMuted,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: c.accent,
              indicatorWeight: 3,
              labelColor: c.accentStrong,
              unselectedLabelColor: c.textMuted,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              unselectedLabelStyle:
                  const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
              tabs: [
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.people_alt_outlined, size: 16),
                      const SizedBox(width: 6),
                      Text('Users ($totalUsers)'),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.security_rounded, size: 16),
                      const SizedBox(width: 6),
                      Text('Permissions ($totalPerms)'),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.history_rounded, size: 16),
                      const SizedBox(width: 6),
                      Text('Activity Logs ($totalLogs)'),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              if (_tabController.index == 0)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TextButton.icon(
                    onPressed: _openAddUser,
                    icon: const Icon(Icons.person_add_alt, size: 18),
                    label: const Text('Add User'),
                  ),
                ),
            ],
          ),
          body: TabBarView(
            controller: _tabController,
            children: const [
              UsersTab(),
              PermissionsTab(),
              ActivityLogsTab(),
            ],
          ),
          floatingActionButton: _tabController.index == 0
              ? FloatingActionButton.extended(
                  heroTag: 'admin_add_user_fab',
                  onPressed: _openAddUser,
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.person_add_rounded, size: 20),
                  label: const Text(
                    'Add User',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                )
              : null,
        );
      },
    );
  }
}
