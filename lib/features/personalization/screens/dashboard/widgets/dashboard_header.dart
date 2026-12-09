import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Dashboard top header displaying time-based greeting, user name, and role badge.
class DashboardHeader extends StatelessWidget {
  final String userName;
  final String roleName;

  const DashboardHeader({
    super.key,
    required this.userName,
    required this.roleName,
  });

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final firstName = userName.split(' ').first;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      '${_getGreeting()}, $firstName 👋',
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: c.accent.withAlpha(25),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: c.accent.withAlpha(60)),
                    ),
                    child: Text(
                      roleName.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: c.accent,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                "Here's what's happening across your workspace today.",
                style: TextStyle(color: c.textMuted, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
