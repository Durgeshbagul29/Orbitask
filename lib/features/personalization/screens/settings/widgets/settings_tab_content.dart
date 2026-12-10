import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../controllers/settings_controller.dart';
import 'password_section.dart';
import 'preferences_section.dart';
import 'profile_form.dart';
import 'user_info_card.dart';

/// Animated switcher displaying the active settings tab section
class SettingsTabContent extends StatelessWidget {
  final int selectedTabIndex;
  final SettingsController controller;

  const SettingsTabContent({
    super.key,
    required this.selectedTabIndex,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AnimatedSwitcher(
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
        key: ValueKey<int>(selectedTabIndex),
        child: _buildSection(c),
      ),
    );
  }

  Widget _buildSection(AppColors c) {
    switch (selectedTabIndex) {
      case 0:
        return UserInfoCard(
          title: 'Personal Information',
          subtitle: 'Update your display name, username, and identity styling',
          icon: Icons.person_outline_rounded,
          iconColor: c.accent,
          child: ProfileForm(controller: controller),
        );
      case 1:
        return UserInfoCard(
          title: 'App Preferences',
          subtitle: 'Configure theme, task view modes, and notifications',
          icon: Icons.tune_rounded,
          iconColor: const Color(0xFF6366F1),
          child: PreferencesSection(controller: controller),
        );
      case 2:
        return UserInfoCard(
          title: 'Security & Access',
          subtitle: 'Update your password and review credential protection',
          icon: Icons.lock_outline_rounded,
          iconColor: const Color(0xFF10B981),
          child: PasswordSection(controller: controller),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
