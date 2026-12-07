import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// App bar for [UserDetailsScreen] displaying the user's name and refresh action.
class UserDetailsAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isLoading;
  final VoidCallback onRefresh;

  const UserDetailsAppBar({
    super.key,
    required this.title,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AppBar(
      title: Text(title),
      centerTitle: false,
      elevation: 0,
      leading: Navigator.canPop(context)
          ? IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: c.textPrimary,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            )
          : null,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded, size: 20),
          tooltip: 'Refresh',
          onPressed: isLoading ? null : onRefresh,
        ),
      ],
    );
  }
}
