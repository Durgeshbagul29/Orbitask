import 'dart:async';
import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/video_call/services/global_call_listener_service.dart';
import 'package:projectchat/app/app_state.dart';
import 'package:projectchat/core/constants/app_constants.dart';
import 'package:projectchat/data/models/user.dart';
import 'package:projectchat/data/widgets/app_system_ui_overlay.dart';
import 'package:projectchat/data/widgets/avatar.dart';
import 'package:projectchat/data/widgets/global_search_delegate.dart';
import 'package:projectchat/features/personalization/screens/profile/profile_screen.dart';
import 'package:projectchat/features/personalization/controllers/notifications_controller.dart';
import 'package:projectchat/features/personalization/screens/notifications/notifications_screen.dart';
import 'package:projectchat/features/personalization/screens/dashboard/dashboard_screen.dart';
import 'package:projectchat/features/files/screens/files_screen.dart';
import 'package:projectchat/features/issues/screens/issues_screen.dart';
import 'package:projectchat/features/project/screens/projects/groups_screen.dart';
import 'package:projectchat/features/task/screens/tasks/tasks/tasks_screen.dart';



/// Application Root Shell containing Bottom Navigation and Tab Screens
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        NotificationsController.instance.refreshUnreadCount();
        unawaited(GlobalCallListenerService.instance.initialize());
      }
    });
  }

  void _setIndex(int i) {
    if (i != _index) {
      TasksScreen.closeActiveSearch?.call();
      IssuesScreen.closeActiveSearch?.call();
      TasksScreen.resetSelection?.call();
      IssuesScreen.resetSelection?.call();
    }
    setState(() => _index = i);
  }

  void _openProfile() {
    TasksScreen.resetSelection?.call();
    IssuesScreen.resetSelection?.call();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  void _openNotifications() {
    TasksScreen.resetSelection?.call();
    IssuesScreen.resetSelection?.call();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    );
  }

  void _openSearch() {
    TasksScreen.resetSelection?.call();
    IssuesScreen.resetSelection?.call();
    showSearch(context: context, delegate: GlobalSearchDelegate());
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final user = appState.currentUser;
    final c = context.colors;
    final isEmployee = appState.activeRole == UserRole.employee;

    final tabLabels = isEmployee
        ? const ['Projects', 'Tasks', 'Files', 'Issues']
        : const ['Home', 'Projects', 'Tasks', 'Files', 'Issues'];

    final tabIcons = isEmployee
        ? const [
            Icons.workspaces_outlined,
            Icons.check_circle_outline_rounded,
            Icons.folder_outlined,
            Icons.bug_report_outlined,
          ]
        : const [
            Icons.home_outlined,
            Icons.workspaces_outlined,
            Icons.check_circle_outline_rounded,
            Icons.folder_outlined,
            Icons.bug_report_outlined,
          ];

    final tabIconsSelected = isEmployee
        ? const [
            Icons.workspaces_rounded,
            Icons.check_circle_rounded,
            Icons.folder_rounded,
            Icons.bug_report_rounded,
          ]
        : const [
            Icons.home_rounded,
            Icons.workspaces_rounded,
            Icons.check_circle_rounded,
            Icons.folder_rounded,
            Icons.bug_report_rounded,
          ];

    final screens = isEmployee
        ? const [
            GroupsScreen(),
            TasksScreen(),
            FilesScreen(),
            IssuesScreen(),
          ]
        : [
            DashboardScreen(onOpenChat: () => _setIndex(1)),
            const GroupsScreen(),
            const TasksScreen(),
            const FilesScreen(),
            const IssuesScreen(),
          ];

    final ownsAppBar = isEmployee
        ? const [true, true, true, true]
        : const [false, true, true, true, true];

    final currentIndex = _index.clamp(0, tabLabels.length - 1);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppSystemUiOverlay(
      navigationBarColor: c.surface,
      navigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      navigationBarDividerColor: c.border,
      child: Scaffold(
      appBar: ownsAppBar[currentIndex]
          ? null
          : AppBar(
              title: currentIndex == 0 && !isEmployee
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'assets/logo.png',
                            width: 30,
                            height: 30,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: c.accent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.chat_bubble_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Text(
                          AppConstants.appName,
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    )
                  : Text(tabLabels[currentIndex]),
              actions: [
                IconButton(
                    onPressed: _openSearch, icon: const Icon(Icons.search)),
                AnimatedBuilder(
                  animation: NotificationsController.instance,
                  builder: (context, _) {
                    final unreadCount =
                        NotificationsController.instance.unreadCount;
                    return Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        IconButton(
                          onPressed: _openNotifications,
                          icon: const Icon(Icons.notifications_none),
                        ),
                        if (unreadCount > 0)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 1),
                              constraints: const BoxConstraints(
                                  minWidth: 16, minHeight: 16),
                              decoration: BoxDecoration(
                                color: c.accent,
                                borderRadius: BorderRadius.circular(10),
                                border:
                                    Border.all(color: c.surface, width: 1.5),
                              ),
                              child: Text(
                                unreadCount > 99 ? '99+' : '$unreadCount',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12, left: 4),
                  child: GestureDetector(
                    onTap: _openProfile,
                    child: UserAvatar(user: user, size: 32),
                  ),
                ),
              ],
            ),
      body: IndexedStack(index: currentIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.border, width: 1)),
        ),
        child: BottomNavigationBar(
          backgroundColor: c.surface,
          elevation: 0,
          currentIndex: currentIndex,
          onTap: (i) => _setIndex(i),
          selectedItemColor: c.accent,
          unselectedItemColor: c.textMuted,
          selectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          unselectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
          type: BottomNavigationBarType.fixed,
          items: List.generate(tabLabels.length, (i) {
            return BottomNavigationBarItem(
              icon: Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Icon(tabIcons[i], size: 22),
              ),
              activeIcon: Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Icon(tabIconsSelected[i], size: 22),
              ),
              label: tabLabels[i],
            );
          }),
        ),
      ),
    ),
  );
}
}
