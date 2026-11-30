import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Clean empty state display for Team Invitations
class TeamInvitationsEmptyState extends StatelessWidget {
  final bool isSearching;
  final String selectedStatus;
  final VoidCallback onSendInvitation;

  const TeamInvitationsEmptyState({
    super.key,
    required this.isSearching,
    required this.selectedStatus,
    required this.onSendInvitation,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: c.accent.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.outgoing_mail,
                  size: 52,
                  color: c.accent,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isSearching
                    ? 'No matching invitations'
                    : 'No $selectedStatus invitations',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isSearching
                    ? 'Try adjusting your search terms or filter.'
                    : 'Invite members to join your team with customized roles and project access.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textMuted),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onSendInvitation,
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text(
                  'Send Team Invitation',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
