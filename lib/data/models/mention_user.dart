import 'package:flutter/material.dart';
import 'package:projectchat/features/project/models/project_member_model.dart';
import 'package:projectchat/features/task/models/task_details_model.dart';
import '../../core/theme/app_theme.dart';
import '../models/user.dart';
import '../../features/project/models/dm_conversation_model.dart';

/// Unified model representing a user that can be mentioned (@mention)
class MentionUser {
  final dynamic id;
  final String name;
  final String username;
  final String? avatarUrl;
  final String? avatarColor;
  final String? initials;
  final String role;
  final String? title;

  const MentionUser({
    required this.id,
    required this.name,
    this.username = '',
    this.avatarUrl,
    this.avatarColor,
    this.initials,
    this.role = 'member',
    this.title,
  });

  /// The handle used when inserting the mention (e.g., @john_doe or @JohnDoe)
  String get mentionHandle {
    if (username.isNotEmpty) {
      return username.trim();
    }
    // Clean name into a valid handle if username is absent
    return name.trim().replaceAll(RegExp(r'\s+'), '_');
  }

  /// Label shown in suggestions
  String get displayName => name.isNotEmpty ? name : username;

  /// Computed initials for fallback avatar
  String get computedInitials {
    if (initials != null && initials!.trim().isNotEmpty) {
      return initials!.trim().toUpperCase();
    }
    final raw = displayName.trim();
    if (raw.isEmpty) return 'U';
    final parts = raw.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return raw.substring(0, raw.length >= 2 ? 2 : 1).toUpperCase();
  }

  Color get displayColor {
    if (avatarColor != null && avatarColor!.isNotEmpty) {
      try {
        final clean = avatarColor!.replaceAll('#', '').trim();
        if (clean.length == 6) {
          return Color(int.parse('FF$clean', radix: 16));
        } else if (clean.length == 8) {
          return Color(int.parse(clean, radix: 16));
        }
      } catch (_) {}
    }
    return colorForName(displayName);
  }

  /// Whether this user matches an active search query after '@'
  bool matches(String query) {
    if (query.isEmpty) return true;
    final q = query.toLowerCase().trim();
    final n = name.toLowerCase();
    final u = username.toLowerCase();
    return n.contains(q) || u.contains(q);
  }

  factory MentionUser.fromProjectMember(ProjectMemberModel member) {
    return MentionUser(
      id: member.id,
      name: member.name,
      username: member.username,
      avatarUrl: member.avatarUrl,
      avatarColor: member.avatarColor,
      initials: member.initials,
      role: member.role,
      title: member.title,
    );
  }

  factory MentionUser.fromDmUser(DmUser user) {
    return MentionUser(
      id: user.id,
      name: user.name,
      username: user.username,
      avatarUrl: user.avatarUrl,
      avatarColor: user.avatarColor,
      initials: user.initials,
      role: user.role,
      title: user.title,
    );
  }

  factory MentionUser.fromTaskDetailsUser(TaskDetailsUser user) {
    return MentionUser(
      id: user.id,
      name: user.name,
      username: user.username,
      avatarUrl: user.avatarUrl,
      avatarColor: user.avatarColor,
      initials: user.initials,
      role: user.role,
      title: user.title,
    );
  }

  factory MentionUser.fromTaskProjectMember(TaskProjectMember member) {
    return MentionUser(
      id: member.user.id,
      name: member.user.name,
      username: member.user.username,
      avatarUrl: member.user.avatarUrl,
      avatarColor: member.user.avatarColor,
      initials: member.user.initials,
      role: member.roleInProject,
      title: member.user.title,
    );
  }

  factory MentionUser.fromAppUser(AppUser user) {
    return MentionUser(
      id: user.id,
      name: user.name,
      username: user.name.toLowerCase().replaceAll(RegExp(r'\s+'), '_'),
      initials: user.initials,
      role: user.role.label,
      title: user.title,
    );
  }

  factory MentionUser.fromJson(Map<String, dynamic> json) {
    return MentionUser(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ??
          json['username']?.toString() ??
          'Unknown User',
      username: json['username']?.toString() ?? '',
      avatarUrl: json['avatar_url']?.toString(),
      avatarColor: json['avatar_color']?.toString(),
      initials: json['initials']?.toString(),
      role: json['role']?.toString() ?? 'member',
      title: json['title']?.toString(),
    );
  }
}
