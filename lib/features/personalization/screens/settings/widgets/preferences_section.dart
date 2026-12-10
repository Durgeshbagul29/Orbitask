import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../controllers/settings_controller.dart';
import 'color_theme_option_tile.dart';
import 'font_option_tile.dart';
import 'notification_toggle.dart';

/// Redesigned Preferences Section with interactive visual cards for Theme, View Mode, and categorized notification matrix
class PreferencesSection extends StatelessWidget {
  final SettingsController controller;

  const PreferencesSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final prefs = controller.preferences;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Theme Mode Section
        _buildSectionHeader(
          c: c,
          title: 'App Appearance',
          subtitle: 'Choose how ProjectChat looks on your device',
          icon: Icons.palette_outlined,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildThemeCard(
                context: context,
                label: 'System',
                subtitle: 'Match OS',
                themeKey: 'system',
                icon: Icons.brightness_auto_rounded,
                isSelected: prefs.theme == 'system',
                color: const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildThemeCard(
                context: context,
                label: 'Light',
                subtitle: 'Crisp Day',
                themeKey: 'light',
                icon: Icons.light_mode_rounded,
                isSelected: prefs.theme == 'light',
                color: const Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildThemeCard(
                context: context,
                label: 'Dark',
                subtitle: 'Midnight',
                themeKey: 'dark',
                icon: Icons.dark_mode_rounded,
                isSelected: prefs.theme == 'dark',
                color: const Color(0xFF6366F1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // 2. Theme Colour Section
        _buildSectionHeader(
          c: c,
          title: 'Theme Colour',
          subtitle: 'Select your primary accent palette across the workspace',
          icon: Icons.color_lens_outlined,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 0; i < AppColorTheme.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: ColorThemeOptionTile(
                  option: AppColorTheme.values[i],
                  selected: AppColorTheme.fromName(prefs.colorTheme) ==
                      AppColorTheme.values[i],
                  isDefault: AppColorTheme.values[i] == AppColorTheme.purple,
                  onTap: () => controller.setColorTheme(
                    AppColorTheme.values[i],
                    context,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 24),

        // 3. Font Family Section
        _buildSectionHeader(
          c: c,
          title: 'Font Family',
          subtitle: 'Choose your preferred typography across the app',
          icon: Icons.font_download_outlined,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 10.0;
            final tileWidth = (constraints.maxWidth - spacing) / 2;
            final selectedFont = AppFontOption.fromName(prefs.fontOption);
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final option in AppFontOption.values)
                  SizedBox(
                    width: tileWidth,
                    child: FontOptionTile(
                      option: option,
                      selected: selectedFont == option,
                      isDefault: option == AppFontOption.outfit,
                      onTap: () => controller.setFontOption(option, context),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),

        // 3. Default Task View Mode
        _buildSectionHeader(
          c: c,
          title: 'Default Task View',
          subtitle: 'Select the primary layout for task management',
          icon: Icons.dashboard_customize_outlined,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTaskModeCard(
                c: c,
                label: 'Kanban Board',
                subtitle: 'Visual status columns',
                modeKey: 'kanban',
                icon: Icons.view_kanban_outlined,
                isSelected: prefs.taskViewMode == 'kanban',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTaskModeCard(
                c: c,
                label: 'Task List',
                subtitle: 'Detailed list rows',
                modeKey: 'list',
                icon: Icons.format_list_bulleted_rounded,
                isSelected: prefs.taskViewMode == 'list',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // 3. Workspace Layout
        _buildSectionHeader(
          c: c,
          title: 'Workspace Layout',
          subtitle: 'Configure sidebar and navigation density',
          icon: Icons.view_sidebar_outlined,
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: c.pageBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border.withValues(alpha: 0.8)),
          ),
          child: NotificationToggleTile(
            icon: Icons.view_sidebar_rounded,
            iconColor: const Color(0xFF8B5CF6),
            title: 'Compact Navigation Rail',
            subtitle: 'Collapse sidebar to icons to maximize work screen space',
            value: prefs.compactSidebar,
            onChanged: (val) => controller.setCompactSidebar(val, context),
          ),
        ),
        const SizedBox(height: 26),

        // 4. Notification Preferences
        _buildSectionHeader(
          c: c,
          title: 'Notification Channels',
          subtitle: 'Control how and when you receive activity updates',
          icon: Icons.notifications_active_outlined,
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: c.pageBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border.withValues(alpha: 0.8)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              NotificationToggleTile(
                icon: Icons.email_rounded,
                iconColor: const Color(0xFF3B82F6),
                title: 'Email Notifications',
                subtitle: 'Important task assignments, mentions & digests',
                value: prefs.notificationsEmail,
                onChanged: controller.toggleEmailNotifications,
              ),
              _buildDivider(c),
              NotificationToggleTile(
                icon: Icons.open_in_browser_rounded,
                iconColor: const Color(0xFF6366F1),
                title: 'Browser Notifications',
                subtitle: 'Real-time alert popups while active in web tabs',
                value: prefs.notificationsBrowser,
                onChanged: controller.toggleBrowserNotifications,
              ),
              _buildDivider(c),
              NotificationToggleTile(
                icon: Icons.assignment_late_rounded,
                iconColor: const Color(0xFF10B981),
                title: 'Task Deadlines & Mentions',
                subtitle: 'Due date alerts, assignments, and blocker warnings',
                value: prefs.taskNotifications,
                onChanged: controller.toggleTaskNotifications,
              ),
              _buildDivider(c),
              NotificationToggleTile(
                icon: Icons.volume_up_rounded,
                iconColor: const Color(0xFFF59E0B),
                title: 'Sound & Audio Chimes',
                subtitle: 'Play sound for incoming messages and task mentions',
                value: prefs.soundNotifications,
                onChanged: controller.toggleSoundNotifications,
              ),
              _buildDivider(c),
              NotificationToggleTile(
                icon: Icons.desktop_windows_rounded,
                iconColor: const Color(0xFF8B5CF6),
                title: 'Desktop Push Alerts',
                subtitle: 'Native OS notification center banners',
                value: prefs.desktopNotifications,
                onChanged: controller.toggleDesktopNotifications,
              ),
              _buildDivider(c),
              NotificationToggleTile(
                icon: Icons.insert_chart_rounded,
                iconColor: const Color(0xFF14B8A6),
                title: 'Weekly Performance Digest',
                subtitle: 'Weekly overview of completed tasks & productivity',
                value: prefs.weeklySummary,
                onChanged: controller.toggleWeeklySummary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required AppColors c,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: c.accentSoft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: c.accent),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11.5, color: c.textMuted),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildThemeCard({
    required BuildContext context,
    required String label,
    required String subtitle,
    required String themeKey,
    required IconData icon,
    required bool isSelected,
    required Color color,
  }) {
    final c = context.colors;

    return GestureDetector(
      onTap: () => controller.setTheme(themeKey, context),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? c.accentSoft.withValues(alpha: 0.6) : c.pageBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? c.accent : c.border.withValues(alpha: 0.8),
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: c.accent.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isSelected ? c.accent : color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? c.accent : c.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10.5,
                color: c.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? c.accent : Colors.transparent,
                border: Border.all(
                  color: isSelected ? c.accent : c.border,
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskModeCard({
    required AppColors c,
    required String label,
    required String subtitle,
    required String modeKey,
    required IconData icon,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => controller.setTaskViewMode(modeKey),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? c.accentSoft.withValues(alpha: 0.6) : c.pageBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? c.accent : c.border.withValues(alpha: 0.8),
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: c.accent.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isSelected ? c.accent : c.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.border.withValues(alpha: 0.6)),
              ),
              child: Icon(
                icon,
                size: 20,
                color: isSelected ? Colors.white : c.accent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? c.accent : c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: c.textMuted),
                  ),
                ],
              ),
            ),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? c.accent : Colors.transparent,
                border: Border.all(
                  color: isSelected ? c.accent : c.border,
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(AppColors c) {
    return Divider(
      height: 1,
      thickness: 1,
      color: c.border.withValues(alpha: 0.5),
      indent: 52,
    );
  }
}
