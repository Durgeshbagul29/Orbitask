import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Search input field and horizontal filter chips for team invitations
class TeamInvitationsHeader extends StatelessWidget {
  final TextEditingController searchController;
  final String selectedStatus;
  final int pendingCount;
  final int acceptedCount;
  final int expiredCount;
  final int totalCount;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchCleared;

  const TeamInvitationsHeader({
    super.key,
    required this.searchController,
    required this.selectedStatus,
    required this.pendingCount,
    required this.acceptedCount,
    required this.expiredCount,
    required this.totalCount,
    required this.onStatusChanged,
    required this.onSearchChanged,
    required this.onSearchCleared,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      color: c.surface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: searchController,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search by invitee email, role or inviter...',
              hintStyle: TextStyle(fontSize: 13, color: c.textMuted),
              prefixIcon:
                  Icon(Icons.search_rounded, size: 20, color: c.textMuted),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: onSearchCleared,
                    )
                  : null,
              filled: true,
              fillColor: c.pageBg,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: c.border),
              ),
            ),
            onChanged: onSearchChanged,
          ),
          const SizedBox(height: 10),

          // Filter Chips Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  context: context,
                  label: 'Pending',
                  statusKey: 'pending',
                  badgeCount: selectedStatus == 'pending' ? pendingCount : null,
                  color: c.warning,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  context: context,
                  label: 'Accepted',
                  statusKey: 'accepted',
                  badgeCount:
                      selectedStatus == 'accepted' ? acceptedCount : null,
                  color: c.accent,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  context: context,
                  label: 'Expired',
                  statusKey: 'expired',
                  badgeCount: selectedStatus == 'expired' ? expiredCount : null,
                  color: c.danger,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  context: context,
                  label: 'All Invitations',
                  statusKey: 'all',
                  badgeCount: selectedStatus == 'all' ? totalCount : null,
                  color: c.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required BuildContext context,
    required String label,
    required String statusKey,
    required Color color,
    int? badgeCount,
  }) {
    final c = context.colors;
    final isSelected = selectedStatus == statusKey;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => onStatusChanged(statusKey),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? color : c.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? color : c.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : c.textPrimary,
                ),
              ),
              if (badgeCount != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withAlpha(50)
                        : color.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : color,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
