import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:projectchat/app/app_state.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/personalization/screens/admin/admin_console/admin_console_screen.dart';
import 'package:projectchat/features/auth/models/user_model.dart';
import 'package:projectchat/features/auth/screens/login/login_screen.dart';
import 'package:projectchat/features/auth/services/auth_service.dart';
import 'package:projectchat/features/personalization/screens/notifications/notifications_screen.dart';
import 'package:projectchat/features/project/screens/dm/dm_conversations/dm_conversations_screen.dart';
import 'package:projectchat/features/personalization/screens/settings/settings_screen.dart';
import 'package:projectchat/features/wiki/screens/wiki_hub/wiki_hub_screen.dart';

import '../../../../data/models/user.dart';

/// Full-screen modern Profile Screen replacing the legacy modal bottom sheet
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final SessionManager _sessionManager = SessionManager.instance;

  @override
  void initState() {
    super.initState();
    _sessionManager.addListener(_onSessionUpdate);
  }

  @override
  void dispose() {
    _sessionManager.removeListener(_onSessionUpdate);
    super.dispose();
  }

  void _onSessionUpdate() {
    if (mounted) setState(() {});
  }

  Color _parseHexColor(String? hexString, Color fallback) {
    if (hexString == null || hexString.isEmpty) return fallback;
    var hex = hexString.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    try {
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return fallback;
    }
  }

  void _copyToClipboard(String text, String label) {
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    AppToast.success('$label copied to clipboard');
  }

  void _confirmSignOut(BuildContext context) {
    final c = context.colors;
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: c.danger.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.logout_rounded, color: c.danger, size: 20),
            ),
            const SizedBox(width: 12),
            const Text(
              'Sign Out',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to sign out from your account? You will need to log back in.',
          style: TextStyle(fontSize: 13.5, color: c.textMuted, height: 1.4),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text('Cancel', style: TextStyle(color: c.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: c.danger,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(dialogCtx);
              AppToast.info('Signing out...');
              await const AuthService().logout();
              AppToast.navigatorKey.currentState?.pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
              AppToast.success('Logged out successfully');
            },
            child: const Text('Sign Out',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final appState = AppStateScope.of(context);
    final user = _sessionManager.currentUser ??
        UserModel(
          id: appState.currentUser.id,
          name: appState.currentUser.name,
          username: '',
          email: appState.currentUser.email,
          role: appState.currentUser.role.name,
          title: appState.currentUser.title,
          phone: appState.currentUser.phone,
          initials: appState.currentUser.initials,
        );

    final avatarColor = _parseHexColor(user.avatarColor, c.accent);

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'My Profile',
          style: TextStyle(
            fontFamily: 'Sora',
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            tooltip: 'Edit Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(initialTabIndex: 0),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, size: 20),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(initialTabIndex: 1),
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            children: [
              // 1. HERO PROFILE CARD
              _buildHeroCard(context, user, avatarColor, appState),
              const SizedBox(height: 16),

              // 2. METRICS / STATS OVERVIEW
              _buildStatsRow(context, user, c),
              const SizedBox(height: 16),

              // 3. PERSONAL & ACCOUNT INFORMATION
              _buildInfoCard(context, user, c),
              const SizedBox(height: 16),

              // 4. WORKSPACE QUICK NAVIGATION
              _buildWorkspaceCard(context, appState, c),
              const SizedBox(height: 16),

              // 5. SECURITY & SIGN OUT
              _buildSecurityCard(context, c),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard(
    BuildContext context,
    UserModel user,
    Color avatarColor,
    AppState appState,
  ) {
    final c = context.colors;
    final role = appState.currentUser.role;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border.withAlpha(120)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar with Status and Halo ring
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: avatarColor.withAlpha(100), width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: avatarColor.withAlpha(40),
                      blurRadius: 14,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 40,
                backgroundColor: avatarColor,
                child: Text(
                  user.initials,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981), // Online green
                    shape: BoxShape.circle,
                    border: Border.all(color: c.surface, width: 2.5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // User Name
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 21,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          if (user.username.isNotEmpty) ...[
            const SizedBox(height: 2),
            GestureDetector(
              onTap: () => _copyToClipboard('@${user.username}', 'Username'),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '@${user.username}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: c.accent,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.copy_rounded, size: 12, color: c.accent),
                ],
              ),
            ),
          ],
          const SizedBox(height: 6),

          // Title / Position
          if (user.title.isNotEmpty)
            Text(
              user.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: c.textMuted,
              ),
            ),
          const SizedBox(height: 12),

          // Role & Status Badges
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.accent.withAlpha(60)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(role.icon, size: 14, color: c.accentStrong),
                    const SizedBox(width: 5),
                    Text(
                      role.label,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: c.accentStrong,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFF10B981).withAlpha(80)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'Available',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF059669),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Quick Action Button: Edit Details
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: c.accent,
              side: BorderSide(color: c.accent.withAlpha(100)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text(
              'Edit Profile & Photo',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(initialTabIndex: 0),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, UserModel user, AppColors c) {
    return Row(
      children: [
        Expanded(
          child: _buildStatItem(
            label: 'Projects',
            count: user.projectsCount,
            icon: Icons.workspaces_outlined,
            color: const Color(0xFF6366F1),
            c: c,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatItem(
            label: 'Tasks',
            count: user.tasksCount,
            icon: Icons.check_circle_outline_rounded,
            color: const Color(0xFF10B981),
            c: c,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatItem(
            label: 'Issues',
            count: user.issuesCount,
            icon: Icons.bug_report_outlined,
            color: const Color(0xFFF59E0B),
            c: c,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatItem(
            label: 'Alerts',
            count: user.unreadNotifications,
            icon: Icons.notifications_none_rounded,
            color: const Color(0xFFEC4899),
            c: c,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const NotificationsScreen()),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required String label,
    required int count,
    required IconData icon,
    required Color color,
    required AppColors c,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border.withAlpha(120)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: c.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, UserModel user, AppColors c) {
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border.withAlpha(120)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Icon(Icons.badge_outlined, size: 18, color: c.accent),
                const SizedBox(width: 8),
                const Text(
                  'Account Information',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _buildInfoTile(
            icon: Icons.email_outlined,
            title: 'Email Address',
            value: user.email.isNotEmpty ? user.email : 'Not specified',
            badge: 'Verified',
            onCopy: () => _copyToClipboard(user.email, 'Email address'),
            c: c,
          ),
          _buildInfoTile(
            icon: Icons.phone_outlined,
            title: 'Phone Number',
            value: user.phone.isNotEmpty ? user.phone : 'Not provided',
            onCopy: user.phone.isNotEmpty
                ? () => _copyToClipboard(user.phone, 'Phone number')
                : null,
            c: c,
          ),
          _buildInfoTile(
            icon: Icons.tag_rounded,
            title: 'User ID',
            value: '#${user.id}',
            onCopy: () => _copyToClipboard('${user.id}', 'User ID'),
            c: c,
          ),
          _buildInfoTile(
            icon: Icons.security_outlined,
            title: 'Security Role',
            value: user.role.toUpperCase(),
            c: c,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
    String? badge,
    VoidCallback? onCopy,
    required AppColors c,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: c.accentSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: c.accent),
      ),
      title: Text(
        title,
        style: TextStyle(fontSize: 12, color: c.textMuted),
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 6),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withAlpha(20),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF059669),
                ),
              ),
            ),
          ],
        ],
      ),
      trailing: onCopy != null
          ? IconButton(
              icon: Icon(Icons.copy_rounded, size: 16, color: c.textMuted),
              tooltip: 'Copy',
              onPressed: onCopy,
            )
          : null,
    );
  }

  Widget _buildWorkspaceCard(
    BuildContext context,
    AppState appState,
    AppColors c,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border.withAlpha(120)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Icon(Icons.hub_outlined, size: 18, color: c.accent),
                const SizedBox(width: 8),
                const Text(
                  'Workspace Hub',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _buildNavigationTile(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Direct Messages',
            subtitle: 'Chat with team members one-on-one',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const DmConversationsScreen()),
              );
            },
            c: c,
          ),
          _buildNavigationTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications Center',
            subtitle: 'Live alerts, task assignments & system events',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const NotificationsScreen()),
              );
            },
            c: c,
          ),
          _buildNavigationTile(
            icon: Icons.auto_stories_outlined,
            title: 'Knowledge Base & Wiki',
            subtitle: 'Explore documentation, architecture & guides',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WikiHubScreen()),
              );
            },
            c: c,
          ),
          _buildNavigationTile(
            icon: Icons.tune_rounded,
            title: 'Preferences & Display',
            subtitle: 'Theme modes, task boards, and notification channels',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(initialTabIndex: 1),
                ),
              );
            },
            c: c,
          ),
          if (appState.isAdmin)
            _buildNavigationTile(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Admin Console',
              subtitle: 'Manage organization users, roles & system audit logs',
              highlight: true,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AdminConsoleScreen()),
                );
              },
              c: c,
            ),
        ],
      ),
    );
  }

  Widget _buildNavigationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool highlight = false,
    required AppColors c,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: highlight ? c.accent : c.accentSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: highlight ? Colors.white : c.accent,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: highlight ? c.accentStrong : null,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 11, color: c.textMuted),
      ),
      trailing:
          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: c.textMuted),
      onTap: onTap,
    );
  }

  Widget _buildSecurityCard(BuildContext context, AppColors c) {
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border.withAlpha(120)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, size: 18, color: c.accent),
                const SizedBox(width: 8),
                const Text(
                  'Security & Session',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: c.accentSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.lock_reset_rounded, size: 18, color: c.accent),
            ),
            title: const Text(
              'Change Password',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              'Update your authentication credentials',
              style: TextStyle(fontSize: 11, color: c.textMuted),
            ),
            trailing: Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: c.textMuted),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(initialTabIndex: 2),
                ),
              );
            },
          ),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: c.danger.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.logout_rounded, size: 18, color: c.danger),
            ),
            title: Text(
              'Sign Out',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: c.danger,
              ),
            ),
            subtitle: Text(
              'Terminate active session on this device',
              style: TextStyle(fontSize: 11, color: c.textMuted),
            ),
            trailing: Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: c.danger.withAlpha(140)),
            onTap: () => _confirmSignOut(context),
          ),
        ],
      ),
    );
  }
}
