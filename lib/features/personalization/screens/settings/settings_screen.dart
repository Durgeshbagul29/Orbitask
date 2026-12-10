import 'package:flutter/material.dart';
import 'package:projectchat/app/app_state.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../../../core/storage/session_manager.dart';
import '../../controllers/settings_controller.dart';
import 'widgets/settings_account_footer.dart';
import 'widgets/settings_app_bar.dart';
import 'widgets/settings_hero_card.dart';
import 'widgets/settings_tab_bar.dart';
import 'widgets/settings_tab_content.dart';
import 'widgets/sign_out_dialog.dart';

/// State-of-the-art Redesigned Settings & Profile Screen
class SettingsScreen extends StatefulWidget {
  final int initialTabIndex;

  const SettingsScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsController _controller;
  late int _selectedTabIndex;

  static const List<SettingsTabItem> _tabs = [
    (title: 'Profile', icon: Icons.person_rounded),
    (title: 'Preferences', icon: Icons.tune_rounded),
    (title: 'Security', icon: Icons.shield_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _selectedTabIndex = widget.initialTabIndex.clamp(0, 2);
    _controller = SettingsController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final user = SessionManager.instance.currentUser;
    final userRole = user?.role ?? 'Member';
    final userEmail = user?.email ?? 'user@orbitask.com';
    final userTitle = user?.title ?? 'OrbiTask Member';
    final userName = user?.name ?? 'Account User';
    final avatarColor = _parseHexColor(user?.avatarColor, c.accent);

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final isBusy = _controller.isPreferencesSaving ||
            _controller.isProfileSaving ||
            _controller.isAvatarUploading ||
            _controller.isAvatarRemoving ||
            _controller.isPasswordSaving;

        return Scaffold(
          backgroundColor: c.pageBg,
          appBar: SettingsAppBar(
            isBusy: isBusy,
            onSync: () {
              AppStateScope.of(context).syncWithSession();
              AppToast.success('Settings synchronized');
            },
          ),
          body: RefreshIndicator(
            color: c.accent,
            onRefresh: () async {
              final curr = SessionManager.instance.currentUser;
              if (curr != null && mounted) {
                AppStateScope.of(context).syncWithSession();
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                56 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingsHeroCard(
                    controller: _controller,
                    name: userName,
                    title: userTitle,
                    email: userEmail,
                    role: userRole,
                    avatarColor: avatarColor,
                  ),
                  const SizedBox(height: 18),
                  SettingsTabBar(
                    tabs: _tabs,
                    selectedIndex: _selectedTabIndex,
                    onTabSelected: (index) {
                      setState(() => _selectedTabIndex = index);
                    },
                  ),
                  const SizedBox(height: 18),
                  SettingsTabContent(
                    selectedTabIndex: _selectedTabIndex,
                    controller: _controller,
                  ),
                  const SizedBox(height: 28),
                  SettingsAccountFooter(
                    onSignOut: () => SignOutDialog.show(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
