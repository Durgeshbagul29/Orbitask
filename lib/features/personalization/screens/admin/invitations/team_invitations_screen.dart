import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/controllers/admin_invitation_controller.dart';
import 'widgets/invitation_card.dart';
import 'widgets/send_invitation_sheet.dart';
import 'widgets/team_invitations_empty_state.dart';
import 'widgets/team_invitations_error_state.dart';
import 'widgets/team_invitations_header.dart';
import 'widgets/team_invitations_kpi_banner.dart';

/// Screen listing team invitations with filter by status (pending, accepted, expired)
/// and full invitation dispatch/resend/revoke capabilities
class TeamInvitationsScreen extends StatefulWidget {
  const TeamInvitationsScreen({super.key});

  @override
  State<TeamInvitationsScreen> createState() => _TeamInvitationsScreenState();
}

class _TeamInvitationsScreenState extends State<TeamInvitationsScreen> {
  final AdminInvitationController _controller =
      AdminInvitationController.instance;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.fetchInvitations();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openSendInvitationSheet() {
    SendInvitationSheet.show(context).then((sent) {
      if (sent == true) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final filteredList = _controller.filteredInvitations;

        return Scaffold(
          backgroundColor: c.pageBg,
          appBar: AppBar(
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: c.textPrimary,
                size: 20,
              ),
              tooltip: 'Back',
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Team Invitations',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Manage workspace onboarding links & invite requests',
                  style: TextStyle(
                    fontSize: 11,
                    color: c.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh Invitations',
                icon: const Icon(Icons.refresh_rounded, size: 20),
                onPressed: () => _controller.fetchInvitations(isRefresh: true),
              ),
              IconButton(
                tooltip: 'Send Invitation',
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 22),
                onPressed: _openSendInvitationSheet,
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              // Search & Filter Header Widget
              TeamInvitationsHeader(
                searchController: _searchCtrl,
                selectedStatus: _controller.selectedStatus,
                pendingCount: _controller.pendingCount,
                acceptedCount: _controller.acceptedCount,
                expiredCount: _controller.expiredCount,
                totalCount: _controller.totalCount,
                onStatusChanged: (status) =>
                    _controller.setStatusFilter(status),
                onSearchChanged: (val) =>
                    _controller.setSearchQuery(val.trim()),
                onSearchCleared: () {
                  _searchCtrl.clear();
                  _controller.setSearchQuery('');
                },
              ),
              const Divider(height: 1, thickness: 1),

              // KPI Summary Banner Widget
              TeamInvitationsKpiBanner(
                pendingCount: _controller.pendingCount,
                acceptedCount: _controller.acceptedCount,
                expiredCount: _controller.expiredCount,
              ),
              const Divider(height: 1, thickness: 1),

              // Invitation Cards List / States
              Expanded(
                child: _controller.isLoading && !_controller.isRefreshing
                    ? const Center(child: CircularProgressIndicator())
                    : _controller.hasError && !_controller.hasData
                        ? TeamInvitationsErrorState(
                            errorMessage: _controller.errorMessage,
                            onRetry: () => _controller.fetchInvitations(),
                          )
                        : RefreshIndicator(
                            onRefresh: () =>
                                _controller.fetchInvitations(isRefresh: true),
                            child: filteredList.isEmpty
                                ? TeamInvitationsEmptyState(
                                    isSearching: _searchCtrl.text.isNotEmpty,
                                    selectedStatus: _controller.selectedStatus,
                                    onSendInvitation: _openSendInvitationSheet,
                                  )
                                : ListView.separated(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.fromLTRB(
                                        16, 14, 16, 84),
                                    itemCount: filteredList.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) {
                                      final item = filteredList[index];
                                      return InvitationCard(
                                        invitation: item,
                                        onRefreshNeeded: () => setState(() {}),
                                      );
                                    },
                                  ),
                          ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'send_invitation_fab',
            onPressed: _openSendInvitationSheet,
            backgroundColor: c.accent,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.send_rounded, size: 20),
            label: const Text(
              'Invite Member',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        );
      },
    );
  }
}
