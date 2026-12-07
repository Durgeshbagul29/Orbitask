import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:projectchat/app/app_state.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/auth/models/user_model.dart';
import 'package:projectchat/features/personalization/screens/settings/settings_screen.dart';

import 'widgets/profile_hero_card.dart';
import 'widgets/profile_info_card.dart';
import 'widgets/profile_security_card.dart';
import 'widgets/profile_sign_out_dialog.dart';
import 'widgets/profile_stats_row.dart';
import 'widgets/profile_workspace_card.dart';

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
              ProfileHeroCard(
                user: user,
                avatarColor: avatarColor,
                role: appState.currentUser.role,
                onCopyUsername: () =>
                    _copyToClipboard('@${user.username}', 'Username'),
              ),
              const SizedBox(height: 16),

              // 2. METRICS / STATS OVERVIEW
              ProfileStatsRow(user: user),
              const SizedBox(height: 16),

              // 3. PERSONAL & ACCOUNT INFORMATION
              ProfileInfoCard(
                user: user,
                onCopy: _copyToClipboard,
              ),
              const SizedBox(height: 16),

              // 4. WORKSPACE QUICK NAVIGATION
              ProfileWorkspaceCard(isAdmin: appState.isAdmin),
              const SizedBox(height: 16),

              // 5. SECURITY & SIGN OUT
              ProfileSecurityCard(
                onSignOut: () => showProfileSignOutDialog(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
