import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Error state with retry action for Project Wiki load failures.
class ProjectWikiErrorView extends StatelessWidget {
  final String message;
  final Color projColor;
  final VoidCallback onRetry;

  const ProjectWikiErrorView({
    super.key,
    required this.message,
    required this.projColor,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: c.danger, size: 48),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.danger, fontSize: 14),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: projColor, foregroundColor: Colors.white),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
