import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/data/models/user.dart';

/// Production-ready User Avatar supporting Network Image, Initials, and dynamic Color
class UserAvatar extends StatelessWidget {
  final AppUser? user;
  final String? name;
  final String? initials;
  final double size;
  final String? avatarUrl;
  final String? avatarColor;

  const UserAvatar({
    super.key,
    this.user,
    this.name,
    this.initials,
    this.size = 36,
    this.avatarUrl,
    this.avatarColor,
  });

  Color _parseAvatarColor(String? colorHex, String fallbackName) {
    if (colorHex != null && colorHex.isNotEmpty) {
      try {
        final clean = colorHex.replaceAll('#', '').trim();
        if (clean.length == 6) {
          return Color(int.parse('FF$clean', radix: 16));
        } else if (clean.length == 8) {
          return Color(int.parse(clean, radix: 16));
        }
      } catch (_) {}
    }
    return colorForName(fallbackName);
  }

  String _calculateInitials(String rawName) {
    final parts = rawName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (rawName.isNotEmpty) {
      return rawName.substring(0, rawName.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'U';
  }

  @override
  Widget build(BuildContext context) {
    final displayName = name ?? user?.name ?? 'User';
    final displayInitials =
        initials ?? user?.initials ?? _calculateInitials(displayName);

    // Check if current user has an avatar URL from active session
    final sessionUser = SessionManager.instance.currentUser;
    final isSessionUser = sessionUser != null &&
        ((user != null && sessionUser.id.toString() == user!.id) ||
            sessionUser.name.toLowerCase() == displayName.toLowerCase());

    final effectiveUrl =
        avatarUrl ?? (isSessionUser ? sessionUser.avatarUrl : null);

    final effectiveColor = _parseAvatarColor(
      avatarColor ?? (isSessionUser ? sessionUser.avatarColor : null),
      displayName,
    );

    if (effectiveUrl != null && effectiveUrl.trim().isNotEmpty) {
      return ClipOval(
        child: Image.network(
          effectiveUrl.trim(),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              _buildInitials(effectiveColor, displayInitials),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return _buildInitials(effectiveColor, displayInitials);
          },
        ),
      );
    }

    return _buildInitials(effectiveColor, displayInitials);
  }

  Widget _buildInitials(Color bgColor, String textInitials) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: bgColor,
      child: Text(
        textInitials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.38,
        ),
      ),
    );
  }
}
