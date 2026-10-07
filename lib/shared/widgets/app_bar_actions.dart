import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/app/app_state.dart';
import 'package:sarachat/shared/widgets/profile_sheet.dart';
import 'package:sarachat/features/notifications/screens/notifications_screen.dart';
import 'package:sarachat/features/settings/screens/settings_screen.dart';
import 'package:sarachat/features/auth/screens/login_screen.dart';
import 'package:sarachat/features/auth/services/auth_service.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/dm/screens/dm_conversations_screen.dart';
import 'package:sarachat/features/notifications/controllers/notifications_controller.dart';

class SaraAppBarActions extends StatelessWidget {
  final List<Widget>? leadingActions;
  final List<Widget>? trailingActions;

  const SaraAppBarActions({
    super.key,
    this.leadingActions,
    this.trailingActions,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final appState = AppStateScope.of(context);
    final isEmployee = appState.isEmployee;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leadingActions != null) ...leadingActions!,
        IconButton(
          icon: const Icon(Icons.chat_bubble_outline_rounded),
          tooltip: 'Direct Messages',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DmConversationsScreen()),
            );
          },
        ),
        AnimatedBuilder(
          animation: NotificationsController.instance,
          builder: (context, _) {
            final unreadCount = NotificationsController.instance.unreadCount;
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_none_rounded),
                  tooltip: 'Notifications',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    );
                  },
                ),
                if (unreadCount > 0)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1),
                      constraints:
                          const BoxConstraints(minWidth: 16, minHeight: 16),
                      decoration: BoxDecoration(
                        color: c.accent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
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
        if (trailingActions != null) ...trailingActions!,
        if (isEmployee)
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            tooltip: 'More options',
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: c.border.withAlpha(120)),
            ),
            elevation: 6,
            color: Colors.white,
            onSelected: (value) async {
              if (value == 'profile') {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => const ProfileSheet(),
                );
              } else if (value == 'settings') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              } else if (value == 'logout') {
                AppToast.info('Signing out...');
                await const AuthService().logout();
                AppToast.navigatorKey.currentState?.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
                AppToast.success('Logged out successfully');
              }
            },
            itemBuilder: (context) {
              return [
                PopupMenuItem(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.person_outline_rounded,
                          size: 20, color: c.textPrimary),
                      const SizedBox(width: 12),
                      const Text('Profile',
                          style: TextStyle(
                              fontWeight: FontWeight.w500, fontSize: 14)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'settings',
                  child: Row(
                    children: [
                      Icon(Icons.settings_outlined,
                          size: 20, color: c.textPrimary),
                      const SizedBox(width: 12),
                      const Text('Settings',
                          style: TextStyle(
                              fontWeight: FontWeight.w500, fontSize: 14)),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout_rounded, size: 20, color: c.danger),
                      const SizedBox(width: 12),
                      Text('Sign out',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: c.danger)),
                    ],
                  ),
                ),
              ];
            },
          ),
      ],
    );
  }
}
