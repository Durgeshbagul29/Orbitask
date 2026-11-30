import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Model representing a Workspace Team Invitation from GET /admin/invitations
class AdminInvitationModel {
  final dynamic id;
  final String email;
  final String role;
  final String status; // 'pending', 'accepted', 'expired', 'revoked' / 'cancelled'
  final String? token;
  final String? invitationUrl;
  final List<dynamic> projects;
  final String? invitedByName;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final DateTime? acceptedAt;

  const AdminInvitationModel({
    required this.id,
    required this.email,
    required this.role,
    this.status = 'pending',
    this.token,
    this.invitationUrl,
    this.projects = const [],
    this.invitedByName,
    this.createdAt,
    this.expiresAt,
    this.acceptedAt,
  });

  factory AdminInvitationModel.fromJson(Map<String, dynamic> json) {
    // Parse projects (can be list of ints, strings, or project objects)
    final rawProjects = json['projects'];
    final List<dynamic> parsedProjects = [];
    if (rawProjects is List) {
      parsedProjects.addAll(rawProjects);
    }

    // Extract inviter name if available
    String? inviter;
    if (json['invited_by_name'] != null) {
      inviter = json['invited_by_name']?.toString();
    } else if (json['inviter'] is Map) {
      inviter = json['inviter']['name']?.toString();
    } else if (json['invited_by'] is Map) {
      inviter = json['invited_by']['name']?.toString();
    }

    // Parse dates safely
    DateTime? parseDate(dynamic val) {
      if (val == null) return null;
      if (val is DateTime) return val;
      return DateTime.tryParse(val.toString());
    }

    return AdminInvitationModel(
      id: json['id'] ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'employee',
      status: json['status']?.toString().toLowerCase() ?? 'pending',
      token: json['token']?.toString(),
      invitationUrl: json['invitation_url']?.toString() ??
          json['invite_url']?.toString() ??
          json['url']?.toString(),
      projects: parsedProjects,
      invitedByName: inviter,
      createdAt: parseDate(json['created_at']),
      expiresAt: parseDate(json['expires_at']),
      acceptedAt: parseDate(json['accepted_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'role': role,
      'status': status,
      if (token != null) 'token': token,
      if (invitationUrl != null) 'invitation_url': invitationUrl,
      'projects': projects,
      if (invitedByName != null) 'invited_by_name': invitedByName,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (expiresAt != null) 'expires_at': expiresAt!.toIso8601String(),
      if (acceptedAt != null) 'accepted_at': acceptedAt!.toIso8601String(),
    };
  }

  AdminInvitationModel copyWith({
    dynamic id,
    String? email,
    String? role,
    String? status,
    String? token,
    String? invitationUrl,
    List<dynamic>? projects,
    String? invitedByName,
    DateTime? createdAt,
    DateTime? expiresAt,
    DateTime? acceptedAt,
  }) {
    return AdminInvitationModel(
      id: id ?? this.id,
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
      token: token ?? this.token,
      invitationUrl: invitationUrl ?? this.invitationUrl,
      projects: projects ?? this.projects,
      invitedByName: invitedByName ?? this.invitedByName,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
    );
  }

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isExpired {
    if (status == 'expired') return true;
    if (expiresAt != null && isPending) {
      return DateTime.now().isAfter(expiresAt!);
    }
    return false;
  }
  bool get isRevoked => status == 'revoked' || status == 'cancelled';

  String get effectiveStatus {
    if (isExpired) return 'expired';
    return status;
  }

  String get roleDisplayName {
    if (role.isEmpty) return 'Employee';
    return role.replaceAll('_', ' ').split(' ').map((w) {
      if (w.isEmpty) return '';
      return w[0].toUpperCase() + w.substring(1).toLowerCase();
    }).join(' ');
  }

  List<String> get projectLabels {
    return projects.map((p) {
      if (p is Map) {
        return p['name']?.toString() ?? p['title']?.toString() ?? 'Project #${p['id']}';
      }
      return 'Project #$p';
    }).toList();
  }

  Color statusColor(AppColors c) {
    if (isAccepted) return c.accent;
    if (isExpired) return c.danger;
    if (isRevoked) return c.textMuted;
    return c.warning;
  }

  IconData get statusIcon {
    if (isAccepted) return Icons.check_circle_rounded;
    if (isExpired) return Icons.timer_off_rounded;
    if (isRevoked) return Icons.block_rounded;
    return Icons.schedule_rounded;
  }
}
