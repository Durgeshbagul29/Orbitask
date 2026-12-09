import 'package:flutter/material.dart';

/// User avatar widget with network image loading, error handling, and initials fallback.
class DashboardUserAvatar extends StatelessWidget {
  final String name;
  final String initials;
  final String? avatarUrl;
  final Color? bgColor;
  final double radius;

  const DashboardUserAvatar({
    super.key,
    required this.name,
    required this.initials,
    this.avatarUrl,
    this.bgColor,
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = CircleAvatar(
      radius: radius,
      backgroundColor: bgColor ?? const Color(0xFF6D5BD0),
      child: Text(
        initials.isNotEmpty
            ? initials
            : (name.isNotEmpty ? name[0].toUpperCase() : 'U'),
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.7,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    if (avatarUrl == null || avatarUrl!.trim().isEmpty) {
      return fallback;
    }

    return ClipOval(
      child: Image.network(
        avatarUrl!.trim(),
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return fallback;
        },
      ),
    );
  }
}
