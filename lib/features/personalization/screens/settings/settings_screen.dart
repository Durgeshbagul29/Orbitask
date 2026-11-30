import 'package:flutter/material.dart';
import 'package:projectchat/app/app_state.dart';
import '../../../../core/storage/session_manager.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../auth/services/auth_service.dart';
import 'package:projectchat/features/auth/screens/login/login_screen.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../controllers/settings_controller.dart';
import 'widgets/avatar_section.dart';
import 'widgets/password_section.dart';
import 'widgets/preferences_section.dart';
import 'widgets/profile_form.dart';
import 'widgets/user_info_card.dart';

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

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late final SettingsController _controller;
  late int _selectedTabIndex;

  final List<({String title, IconData icon})> _tabs = const [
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
                color: c.dangerSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.logout_rounded, color: c.danger, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              'Sign Out?',
              style: TextStyle(
                color: c.textPrimary,
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to log out of your current session? You will need to sign in again to access your workspace.',
          style: TextStyle(color: c.textMuted, fontSize: 13.5, height: 1.4),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text('Cancel',
                style:
                    TextStyle(color: c.textMuted, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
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
            style: ElevatedButton.styleFrom(
              backgroundColor: c.danger,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Sign Out',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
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
          appBar: AppBar(
            backgroundColor: c.surface,
            elevation: 0,
            titleSpacing: 0,
            leading: Navigator.canPop(context)
                ? IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: c.textPrimary,
                      size: 18,
                    ),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            title: Text(
              'Account & Settings',
              style: TextStyle(
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: c.textPrimary,
              ),
            ),
            actions: [
              if (isBusy)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: c.accent,
                      ),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton(
                    icon:
                        Icon(Icons.sync_rounded, color: c.textMuted, size: 20),
                    tooltip: 'Sync with server',
                    onPressed: () {
                      AppStateScope.of(context).syncWithSession();
                      AppToast.success('Settings synchronized');
                    },
                  ),
                ),
            ],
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
                  // 1. Executive Hero Identity Card
                  _buildExecutiveHeroCard(
                    context: context,
                    c: c,
                    name: userName,
                    title: userTitle,
                    email: userEmail,
                    role: userRole,
                    avatarColor: avatarColor,
                  ),
                  const SizedBox(height: 18),

                  // 2. Animated Segmented Category Tabs
                  _buildSegmentedTabBar(c),
                  const SizedBox(height: 18),

                  // 3. Tab Content
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.02, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<int>(_selectedTabIndex),
                      child: _buildCurrentTabContent(c),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 4. Session & Workspace Footer
                  _buildAccountFooter(c),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildExecutiveHeroCard({
    required BuildContext context,
    required AppColors c,
    required String name,
    required String title,
    required String email,
    required String role,
    required Color avatarColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.border.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Top subtle decorative gradient strip
          Container(
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  avatarColor.withValues(alpha: 0.8),
                  c.accent.withValues(alpha: 0.85),
                  const Color(0xFF6366F1).withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  top: -20,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  bottom: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(6),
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
                          'Active Session',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // User info body with overlapping avatar
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Column(
              children: [
                Transform.translate(
                  offset: const Offset(0, -38),
                  child: AvatarSection(
                    controller: _controller,
                    compact: true,
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -26),
                  child: Column(
                    children: [
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: c.accentSoft,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: c.accent.withValues(alpha: 0.25)),
                            ),
                            child: Text(
                              role.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: c.accent,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: c.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.mail_outline_rounded,
                              size: 13, color: c.textMuted),
                          const SizedBox(width: 5),
                          Text(
                            email,
                            style: TextStyle(
                              fontSize: 12,
                              color: c.textMuted,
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
        ],
      ),
    );
  }

  Widget _buildSegmentedTabBar(AppColors c) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: List.generate(_tabs.length, (index) {
          final tab = _tabs[index];
          final isSelected = _selectedTabIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (_selectedTabIndex != index) {
                  setState(() => _selectedTabIndex = index);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? c.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: c.accent.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      tab.icon,
                      size: 16,
                      color: isSelected ? Colors.white : c.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tab.title,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected ? Colors.white : c.textMuted,
                        fontFamily: 'Sora',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCurrentTabContent(AppColors c) {
    switch (_selectedTabIndex) {
      case 0:
        return UserInfoCard(
          title: 'Personal Information',
          subtitle: 'Update your display name, username, and identity styling',
          icon: Icons.person_outline_rounded,
          iconColor: c.accent,
          child: ProfileForm(controller: _controller),
        );
      case 1:
        return UserInfoCard(
          title: 'App Preferences',
          subtitle: 'Configure theme, task view modes, and notifications',
          icon: Icons.tune_rounded,
          iconColor: const Color(0xFF6366F1),
          child: PreferencesSection(controller: _controller),
        );
      case 2:
        return UserInfoCard(
          title: 'Security & Access',
          subtitle: 'Update your password and review credential protection',
          icon: Icons.lock_outline_rounded,
          iconColor: const Color(0xFF10B981),
          child: PasswordSection(controller: _controller),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildAccountFooter(AppColors c) {
    return Column(
      children: [
        // Sign Out Tile
        Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border.withValues(alpha: 0.7)),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.dangerSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.logout_rounded, color: c.danger, size: 18),
            ),
            title: Text(
              'Sign Out of ProjectChat',
              style: TextStyle(
                color: c.danger,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                fontFamily: 'Sora',
              ),
            ),
            subtitle: Text(
              'Safely end active session on this device',
              style: TextStyle(color: c.textMuted, fontSize: 11.5),
            ),
            trailing: Icon(Icons.chevron_right_rounded,
                color: c.danger.withValues(alpha: 0.6), size: 20),
            onTap: () => _confirmSignOut(context),
          ),
        ),
        const SizedBox(height: 18),

        // App Version
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: c.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'ProjectChat v1.0.0 • Production Build',
              style: TextStyle(
                fontSize: 11.5,
                color: c.textMuted.withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
