import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

enum AdminEmptyStateType {
  empty,
  noResults,
  error,
}

/// Professional empty, no-results, or error state display
class AdminConsoleEmptyState extends StatelessWidget {
  final AdminEmptyStateType type;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;

  const AdminConsoleEmptyState({
    super.key,
    this.type = AdminEmptyStateType.empty,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.icon,
  });

  factory AdminConsoleEmptyState.noPermissions({VoidCallback? onRefresh}) {
    return AdminConsoleEmptyState(
      type: AdminEmptyStateType.empty,
      icon: Icons.shield_outlined,
      title: 'No Permissions Found',
      message: 'Permissions will appear here when they are available.',
      actionLabel: onRefresh != null ? 'Refresh' : null,
      onAction: onRefresh,
    );
  }

  factory AdminConsoleEmptyState.noResults({VoidCallback? onClearFilters}) {
    return AdminConsoleEmptyState(
      type: AdminEmptyStateType.noResults,
      icon: Icons.search_off_rounded,
      title: 'No Matching Permissions',
      message: 'No permissions match your current search and filter criteria.',
      actionLabel: 'Clear Filters',
      onAction: onClearFilters,
    );
  }

  factory AdminConsoleEmptyState.error({
    required String message,
    required VoidCallback onRetry,
  }) {
    return AdminConsoleEmptyState(
      type: AdminEmptyStateType.error,
      icon: Icons.error_outline_rounded,
      title: 'Failed to Load Permissions',
      message: message,
      actionLabel: 'Retry',
      onAction: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    IconData displayIcon = icon ?? Icons.folder_open_rounded;
    Color iconColor = c.textMuted;
    Color iconBg = c.border.withAlpha(80);

    if (type == AdminEmptyStateType.error) {
      displayIcon = icon ?? Icons.error_outline_rounded;
      iconColor = c.danger;
      iconBg = c.danger.withAlpha(20);
    } else if (type == AdminEmptyStateType.noResults) {
      displayIcon = icon ?? Icons.search_off_rounded;
      iconColor = c.accent;
      iconBg = c.accent.withAlpha(20);
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(displayIcon, size: 36, color: iconColor),
            ),
            const SizedBox(height: 16),
            Text(
              title ?? 'No Data Found',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: TextStyle(
                  fontSize: 13,
                  color: c.textMuted,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: Icon(
                  type == AdminEmptyStateType.error
                      ? Icons.refresh_rounded
                      : (type == AdminEmptyStateType.noResults
                          ? Icons.filter_alt_off_rounded
                          : Icons.refresh_rounded),
                  size: 16,
                ),
                label: Text(actionLabel!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: type == AdminEmptyStateType.error
                      ? c.danger
                      : c.accent,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
