import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/personalization/controllers/admin_invitation_controller.dart';
import 'package:projectchat/features/personalization/models/admin_invitation_model.dart';

/// Card displaying team invitation metadata and management actions
class InvitationCard extends StatelessWidget {
  final AdminInvitationModel invitation;
  final VoidCallback? onRefreshNeeded;

  const InvitationCard({
    super.key,
    required this.invitation,
    this.onRefreshNeeded,
  });

  void _confirmRevoke(BuildContext context) {
    final c = context.colors;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: c.danger.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.cancel_outlined, color: c.danger, size: 22),
            ),
            const SizedBox(width: 12),
            const Text('Revoke Invitation?'),
          ],
        ),
        content: Text(
          'Are you sure you want to revoke the invitation for "${invitation.email}"? The token will immediately become invalid.',
          style: const TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep Active'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: c.danger),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await AdminInvitationController.instance
                    .revokeInvitation(invitation.id);
                AppToast.success('Invitation for ${invitation.email} revoked');
                onRefreshNeeded?.call();
              } catch (e) {
                AppToast.error('Failed to revoke invitation');
              }
            },
            child: const Text('Revoke Link'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleResend(BuildContext context) async {
    try {
      await AdminInvitationController.instance.resendInvitation(invitation.id);
      AppToast.success('Invitation email resent to ${invitation.email}');
      onRefreshNeeded?.call();
    } catch (e) {
      AppToast.error('Failed to resend invitation: ${e.toString()}');
    }
  }

  void _copyInviteToken(BuildContext context) {
    final textToCopy = invitation.invitationUrl ??
        invitation.token ??
        invitation.email;
    Clipboard.setData(ClipboardData(text: textToCopy));
    AppToast.info(invitation.token != null
        ? 'Invitation token copied to clipboard'
        : 'Invitation info copied');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final controller = AdminInvitationController.instance;
    final isActionInProgress = controller.actionLoadingId == invitation.id;

    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    if (invitation.isAccepted) {
      statusColor = c.accent;
      statusLabel = 'Accepted';
      statusIcon = Icons.check_circle_rounded;
    } else if (invitation.isExpired) {
      statusColor = c.danger;
      statusLabel = 'Expired';
      statusIcon = Icons.timer_off_rounded;
    } else if (invitation.isRevoked) {
      statusColor = c.textMuted;
      statusLabel = 'Revoked';
      statusIcon = Icons.block_rounded;
    } else {
      statusColor = c.warning;
      statusLabel = 'Pending';
      statusIcon = Icons.schedule_rounded;
    }

    // Role color
    Color roleColor = c.accent;
    final roleLower = invitation.role.toLowerCase();
    if (roleLower == 'admin') {
      roleColor = c.secondary;
    } else if (roleLower == 'manager') {
      roleColor = c.info;
    }

    final createdAtStr = invitation.createdAt != null
        ? '${invitation.createdAt!.year}-${invitation.createdAt!.month.toString().padLeft(2, '0')}-${invitation.createdAt!.day.toString().padLeft(2, '0')}'
        : null;

    final expiresAtStr = invitation.expiresAt != null
        ? '${invitation.expiresAt!.year}-${invitation.expiresAt!.month.toString().padLeft(2, '0')}-${invitation.expiresAt!.day.toString().padLeft(2, '0')}'
        : null;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Avatar, Email, Status Badge
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: statusColor.withAlpha(30),
                  child: Icon(
                    invitation.isAccepted
                        ? Icons.person_rounded
                        : Icons.mark_email_unread_outlined,
                    color: statusColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        invitation.email,
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          // Role Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: roleColor.withAlpha(25),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: roleColor.withAlpha(70)),
                            ),
                            child: Text(
                              invitation.roleDisplayName,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: roleColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Status Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: statusColor.withAlpha(25),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: statusColor.withAlpha(70)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon, size: 10, color: statusColor),
                                const SizedBox(width: 4),
                                Text(
                                  statusLabel,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (invitation.token != null || invitation.invitationUrl != null)
                  IconButton(
                    icon: Icon(Icons.copy_rounded, size: 18, color: c.textMuted),
                    tooltip: 'Copy Token / Link',
                    onPressed: () => _copyInviteToken(context),
                  ),
              ],
            ),
          ),

          // Project Assignments
          if (invitation.projects.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: invitation.projectLabels.map((pLabel) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: c.pageBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: c.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.folder_outlined,
                            size: 11, color: c.textMuted),
                        const SizedBox(width: 4),
                        Text(
                          pLabel,
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: c.textPrimary),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
          ],

          const Divider(height: 1, thickness: 1),

          // Metadata & Action buttons footer
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (createdAtStr != null)
                        Text(
                          'Sent on $createdAtStr',
                          style: TextStyle(fontSize: 11, color: c.textMuted),
                        ),
                      if (invitation.isPending && expiresAtStr != null)
                        Text(
                          'Expires $expiresAtStr',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: c.warning),
                        )
                      else if (invitation.isExpired && expiresAtStr != null)
                        Text(
                          'Expired on $expiresAtStr',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: c.danger),
                        )
                      else if (invitation.invitedByName != null)
                        Text(
                          'Invited by ${invitation.invitedByName}',
                          style: TextStyle(fontSize: 11, color: c.textMuted),
                        ),
                    ],
                  ),
                ),

                if (isActionInProgress)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else ...[
                  // Resend Button (for pending or expired)
                  if (invitation.isPending || invitation.isExpired)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: () => _handleResend(context),
                      icon: Icon(Icons.refresh_rounded,
                          size: 14, color: c.accent),
                      label: Text(
                        'Resend',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.accent),
                      ),
                    ),

                  // Revoke / Cancel Button (for pending)
                  if (invitation.isPending)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: () => _confirmRevoke(context),
                      icon: Icon(Icons.close_rounded,
                          size: 14, color: c.danger),
                      label: Text(
                        'Revoke',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.danger),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
