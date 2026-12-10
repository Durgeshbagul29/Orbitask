import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// AppBar for the Account & Settings screen with busy indicator and sync action
class SettingsAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isBusy;
  final VoidCallback onSync;

  const SettingsAppBar({
    super.key,
    required this.isBusy,
    required this.onSync,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AppBar(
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
              icon: Icon(Icons.sync_rounded, color: c.textMuted, size: 20),
              tooltip: 'Sync with server',
              onPressed: onSync,
            ),
          ),
      ],
    );
  }
}
