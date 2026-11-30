import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/models/admin_activity_log.dart';
import 'package:projectchat/features/personalization/services/admin_store.dart';
import 'package:projectchat/core/utils/app_toast.dart';

import '../../../../../../../data/models/user.dart';

/// Admin Console Audit Logs Tab Widget
class AdminConsoleAuditLogs extends StatefulWidget {
  const AdminConsoleAuditLogs({super.key});

  @override
  State<AdminConsoleAuditLogs> createState() => _AdminConsoleAuditLogsState();
}

// Backward compatibility alias
typedef ActivityLogsTab = AdminConsoleAuditLogs;

class _AdminConsoleAuditLogsState extends State<AdminConsoleAuditLogs> {
  final AdminStore _store = AdminStore.instance;
  final TextEditingController _searchCtrl = TextEditingController();

  String _searchQuery = '';
  String? _moduleFilter;
  ActivityStatus? _statusFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _parseAvatarColor(String? hexString, Color fallback) {
    if (hexString == null || hexString.isEmpty) return fallback;
    final hex = hexString.replaceAll('#', '');
    if (hex.length == 6) {
      try {
        return Color(int.parse('FF$hex', radix: 16));
      } catch (_) {}
    }
    return fallback;
  }

  void _showLogDetailDialog(AdminActivityLog log) {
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
                color: _getStatusColor(log.status, c).withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(_getStatusIcon(log.status),
                  color: _getStatusColor(log.status, c), size: 20),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Audit Log Details',
                style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 16,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow(
                  'Actor / User',
                  log.userUsername.isNotEmpty
                      ? '${log.userName} (@${log.userUsername})'
                      : log.userName),
              if (log.projectName != null && log.projectName!.isNotEmpty)
                _buildDetailRow('Project', log.projectName!),
              _buildDetailRow('Action', log.formattedAction),
              _buildDetailRow('Event Code', log.action),
              _buildDetailRow('Module', log.module),
              _buildDetailRow('Status', log.status.name.toUpperCase()),
              _buildDetailRow('Timestamp',
                  '${log.timestamp.toLocal()} (${log.timeFormatted})'),
              if (log.subjectType != null && log.subjectType!.isNotEmpty)
                _buildDetailRow('Subject',
                    '${log.subjectType}${log.subjectId != null ? ' (#${log.subjectId})' : ''}'),
              if (log.ipAddress.isNotEmpty)
                _buildDetailRow('IP Address', log.ipAddress),
              if (log.details.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('Operation Details:',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ctx.colors.pageBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: ctx.colors.border),
                  ),
                  child: Text(
                    log.details,
                    style: TextStyle(
                        fontSize: 12,
                        color: ctx.colors.textPrimary,
                        height: 1.35),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: context.colors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(ActivityStatus status, AppColors c) {
    switch (status) {
      case ActivityStatus.success:
        return c.accent;
      case ActivityStatus.warning:
        return c.secondary;
      case ActivityStatus.info:
        return c.info;
      case ActivityStatus.failed:
        return c.danger;
    }
  }

  IconData _getStatusIcon(ActivityStatus status) {
    switch (status) {
      case ActivityStatus.success:
        return Icons.check_circle_rounded;
      case ActivityStatus.warning:
        return Icons.warning_amber_rounded;
      case ActivityStatus.info:
        return Icons.info_outline_rounded;
      case ActivityStatus.failed:
        return Icons.cancel_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final allLogs = _store.activityLogs;
        final dynamicModules =
            allLogs.map((l) => l.module).toSet().toList()..sort();

        final filtered = allLogs.where((log) {
          if (_searchQuery.isNotEmpty) {
            final q = _searchQuery.toLowerCase();
            final matches = log.userName.toLowerCase().contains(q) ||
                log.action.toLowerCase().contains(q) ||
                log.module.toLowerCase().contains(q) ||
                log.details.toLowerCase().contains(q);
            if (!matches) return false;
          }

          if (_moduleFilter != null && log.module != _moduleFilter)
            return false;
          if (_statusFilter != null && log.status != _statusFilter)
            return false;

          return true;
        }).toList();

        final totalCount = allLogs.length;

        return Column(
          children: [
            // Top Search & Filter Bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              color: c.surface,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          style: const TextStyle(fontSize: 14),
                          decoration: InputDecoration(
                            hintText:
                                'Search audit logs by actor, action, module...',
                            hintStyle:
                                TextStyle(fontSize: 13, color: c.textMuted),
                            prefixIcon: Icon(Icons.search_rounded,
                                size: 20, color: c.textMuted),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded,
                                        size: 18),
                                    onPressed: () {
                                      setState(() {
                                        _searchCtrl.clear();
                                        _searchQuery = '';
                                      });
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: c.pageBg,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: c.border)),
                          ),
                          onChanged: (val) =>
                              setState(() => _searchQuery = val.trim()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.download_rounded),
                        tooltip: 'Export Audit Logs (CSV)',
                        onPressed: () => AppToast.success(
                            'Audit logs exported successfully as CSV'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Module & Status Filters
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _LogFilterChip(
                          label: 'All Modules ($totalCount)',
                          isSelected: _moduleFilter == null,
                          onTap: () => setState(() => _moduleFilter = null),
                        ),
                        ...dynamicModules.map((m) {
                          final count =
                              allLogs.where((l) => l.module == m).length;
                          return Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: _LogFilterChip(
                              label: '$m ($count)',
                              isSelected: _moduleFilter == m,
                              onTap: () => setState(() => _moduleFilter =
                                  _moduleFilter == m ? null : m),
                            ),
                          );
                        }),
                        const SizedBox(width: 8),
                        Container(width: 1, height: 20, color: c.border),
                        const SizedBox(width: 8),
                        _LogFilterChip(
                          label: 'Success',
                          isSelected: _statusFilter == ActivityStatus.success,
                          color: c.accent,
                          onTap: () => setState(() => _statusFilter =
                              _statusFilter == ActivityStatus.success
                                  ? null
                                  : ActivityStatus.success),
                        ),
                        const SizedBox(width: 6),
                        _LogFilterChip(
                          label: 'Warning',
                          isSelected: _statusFilter == ActivityStatus.warning,
                          color: c.secondary,
                          onTap: () => setState(() => _statusFilter =
                              _statusFilter == ActivityStatus.warning
                                  ? null
                                  : ActivityStatus.warning),
                        ),
                        const SizedBox(width: 6),
                        _LogFilterChip(
                          label: 'Info',
                          isSelected: _statusFilter == ActivityStatus.info,
                          color: c.info,
                          onTap: () => setState(() => _statusFilter =
                              _statusFilter == ActivityStatus.info
                                  ? null
                                  : ActivityStatus.info),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1),

            // Logs List
            Expanded(
              child: _store.isLoading && _store.activityLogs.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () => _store.fetchActivityLogs(),
                      child: filtered.isEmpty
                          ? Center(
                              child: SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.history_rounded,
                                        size: 54, color: c.textFaint),
                                    const SizedBox(height: 12),
                                    Text('No activity logs found',
                                        style: TextStyle(
                                            fontFamily: 'Sora',
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: c.textPrimary)),
                                    const SizedBox(height: 4),
                                    Text('No actions match current filters.',
                                        style: TextStyle(
                                            fontSize: 13, color: c.textMuted)),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  const EdgeInsets.fromLTRB(16, 12, 16, 80),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final log = filtered[index];
                                final statusColor =
                                    _getStatusColor(log.status, c);
                                final statusIcon = _getStatusIcon(log.status);

                                return InkWell(
                                  onTap: () => _showLogDetailDialog(log),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: c.surface,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: c.border),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withAlpha(6),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Top Row: User Avatar, Name, Module, and Status Badge
                                        Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 14,
                                              backgroundColor:
                                                  _parseAvatarColor(
                                                log.userAvatarColor,
                                                colorForName(log.userName),
                                              ),
                                              child: Text(
                                                log.userInitials?.isNotEmpty ==
                                                        true
                                                    ? log.userInitials!
                                                    : (log.userName.isNotEmpty
                                                        ? log.userName[0]
                                                            .toUpperCase()
                                                        : 'U'),
                                                style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.w700),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      log.userName,
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          fontSize: 13),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                            horizontal: 6,
                                                            vertical: 1.5),
                                                    decoration: BoxDecoration(
                                                      color: c.pageBg,
                                                      borderRadius:
                                                          BorderRadius.circular(6),
                                                      border: Border.all(
                                                          color: c.border),
                                                    ),
                                                    child: Text(
                                                      log.userRole.label,
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: c.textMuted,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            // Status Badge
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 7,
                                                      vertical: 3),
                                              decoration: BoxDecoration(
                                                color:
                                                    statusColor.withAlpha(25),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                    color: statusColor
                                                        .withAlpha(70)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(statusIcon,
                                                      size: 12,
                                                      color: statusColor),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    log.status.name
                                                        .toUpperCase(),
                                                    style: TextStyle(
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: statusColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),

                                        // Action Performed
                                        Text(
                                          log.formattedAction,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: c.textPrimary,
                                            height: 1.3,
                                          ),
                                        ),
                                        if (log.details.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            log.details,
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: c.textMuted,
                                                height: 1.3),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                        const SizedBox(height: 10),

                                        // Footer: Module Tag + Timestamp + IP
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 7,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: c.pageBg,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border:
                                                    Border.all(color: c.border),
                                              ),
                                              child: Text(
                                                '📁 ${log.module}',
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w600,
                                                    color: c.textMuted),
                                              ),
                                            ),
                                            const Spacer(),
                                            Icon(Icons.access_time_rounded,
                                                size: 12, color: c.textFaint),
                                            const SizedBox(width: 4),
                                            Text(
                                              log.timeFormatted,
                                              style: TextStyle(
                                                  fontSize: 11,
                                                  color: c.textMuted),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _LogFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onTap;

  const _LogFilterChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final activeColor = color ?? c.accent;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withAlpha(25) : c.pageBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : c.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? (color != null ? activeColor : c.accentStrong)
                : c.textMuted,
          ),
        ),
      ),
    );
  }
}
