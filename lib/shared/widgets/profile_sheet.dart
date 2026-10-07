import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/app/app_state.dart';
import 'package:sarachat/shared/models/user.dart';
import 'package:sarachat/shared/widgets/avatar.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/settings/screens/settings_screen.dart';
import 'package:sarachat/features/dm/screens/dm_conversations_screen.dart';
import 'package:sarachat/features/admin/screens/admin_console_screen.dart';
import 'package:sarachat/features/auth/screens/login_screen.dart';
import 'package:sarachat/features/auth/services/auth_service.dart';
import 'package:sarachat/features/wiki/screens/wiki_hub_screen.dart';

/// User Profile Sheet (Modal Bottom Sheet)
class ProfileSheet extends StatelessWidget {
  const ProfileSheet({super.key});

  void _showPhotoOptions(BuildContext context) {
    final c = context.colors;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Profile Photo',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: c.accentSoft,
                    child: Icon(Icons.camera_alt_rounded, color: c.accent),
                  ),
                  title: const Text('Camera'),
                  onTap: () {
                    Navigator.pop(ctx);
                    AppToast.success('Profile photo updated');
                  },
                ),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: c.accentSoft,
                    child: Icon(Icons.photo_library_rounded, color: c.accent),
                  ),
                  title: const Text('Gallery'),
                  onTap: () {
                    Navigator.pop(ctx);
                    AppToast.success('Profile photo updated');
                  },
                ),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: c.danger.withAlpha(25),
                    child: Icon(Icons.delete_outline_rounded, color: c.danger),
                  ),
                  title:
                      Text('Remove photo', style: TextStyle(color: c.danger)),
                  onTap: () {
                    Navigator.pop(ctx);
                    AppToast.info('Profile photo removed');
                  },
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
    final appState = AppStateScope.of(context);
    final user = appState.currentUser;
    final c = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: c.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _showPhotoOptions(context),
                child: Stack(
                  children: [
                    UserAvatar(user: user, size: 72),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: c.accent,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${user.role.emoji} ${user.title}',
                style: TextStyle(fontSize: 13, color: c.textMuted),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.chat_bubble_outline_rounded),
                title: const Text('Direct Messages'),
                subtitle: const Text(
                  'Chat with team members one-on-one',
                  style: TextStyle(fontSize: 11),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const DmConversationsScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.auto_stories_outlined),
                title: const Text('Knowledge Base & Wiki'),
                subtitle: const Text(
                  'Explore documentation, architecture & guides',
                  style: TextStyle(fontSize: 11),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WikiHubScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Settings'),
                subtitle: const Text(
                  'Account, privacy, chats, notifications',
                  style: TextStyle(fontSize: 11),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),
              if (appState.isAdmin)
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings_outlined),
                  title: const Text('Admin console'),
                  subtitle: const Text(
                    'Manage users and workspace permissions',
                    style: TextStyle(fontSize: 11),
                  ),
                  trailing:
                      const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AdminConsoleScreen()),
                    );
                  },
                ),
              ListTile(
                leading: Icon(Icons.logout_rounded, color: c.danger),
                title: Text(
                  'Sign out',
                  style:
                      TextStyle(color: c.danger, fontWeight: FontWeight.w600),
                ),
                onTap: () async {
                  Navigator.of(context).pop();
                  AppToast.info('Signing out...');
                  await const AuthService().logout();
                  AppToast.navigatorKey.currentState?.pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                  AppToast.success('Logged out successfully');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
