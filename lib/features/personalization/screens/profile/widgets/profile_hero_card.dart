import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/models/user.dart';
import 'package:projectchat/features/auth/models/user_model.dart';
import 'package:projectchat/features/personalization/screens/settings/settings_screen.dart';

/// Hero profile card displaying avatar, online status, identity, role, and edit action.
class ProfileHeroCard extends StatelessWidget {
  final UserModel user;
  final Color avatarColor;
  final UserRole role;
  final VoidCallback? onCopyUsername;

  const ProfileHeroCard({
    super.key,
    required this.user,
    required this.avatarColor,
    required this.role,
    this.onCopyUsername,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border.withAlpha(120)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar with Status and Halo ring
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: avatarColor.withAlpha(100), width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: avatarColor.withAlpha(40),
                      blurRadius: 14,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 40,
                backgroundColor: avatarColor,
                child: Text(
                  user.initials,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981), // Online green
                    shape: BoxShape.circle,
                    border: Border.all(color: c.surface, width: 2.5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // User Name
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 21,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          if (user.username.isNotEmpty) ...[
            const SizedBox(height: 2),
            GestureDetector(
              onTap: onCopyUsername,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '@${user.username}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: c.accent,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.copy_rounded, size: 12, color: c.accent),
                ],
              ),
            ),
          ],
          const SizedBox(height: 6),

          // Title / Position
          if (user.title.isNotEmpty)
            Text(
              user.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: c.textMuted,
              ),
            ),
          const SizedBox(height: 12),

          // Role & Status Badges
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.accent.withAlpha(60)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(role.icon, size: 14, color: c.accentStrong),
                    const SizedBox(width: 5),
                    Text(
                      role.label,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: c.accentStrong,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFF10B981).withAlpha(80)),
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
                      'Available',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF059669),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Quick Action Button: Edit Details
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: c.accent,
              side: BorderSide(color: c.accent.withAlpha(100)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text(
              'Edit Profile & Photo',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(initialTabIndex: 0),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
