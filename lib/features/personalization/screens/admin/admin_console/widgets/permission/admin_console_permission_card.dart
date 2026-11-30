import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/models/permission_model.dart';

/// Clean, modern card component for individual permission items
class AdminConsolePermissionCard extends StatelessWidget {
  final PermissionModel permission;

  const AdminConsolePermissionCard({
    super.key,
    required this.permission,
  });

  Color _getScopeColor(String scope) {
    switch (scope.toLowerCase()) {
      case 'system':
        return const Color(0xFF6366F1); // Indigo
      case 'project':
        return const Color(0xFF0EA5E9); // Ocean Blue / Sky
      case 'both':
        return const Color(0xFF10B981); // Emerald Green
      default:
        return const Color(0xFF8B5CF6);
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'N/A';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final m = months[dt.month - 1];
    return '$m ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final scopeColor = _getScopeColor(permission.scope);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(4),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Title and Scope Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  permission.displayName,
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Scope Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: scopeColor.withAlpha(22),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: scopeColor.withAlpha(70),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  permission.scope.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: scopeColor,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),

          // Row 2: Identifier Code Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: c.pageBg,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: c.border, width: 0.7),
            ),
            child: Text(
              permission.name,
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: c.accentStrong,
              ),
            ),
          ),

          if (permission.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              permission.description,
              style: TextStyle(
                fontSize: 12,
                color: c.textMuted,
                height: 1.35,
              ),
            ),
          ],

          const SizedBox(height: 8),
          Divider(height: 1, color: c.border.withAlpha(120)),
          const SizedBox(height: 6),

          // Row 3: Meta info (Permission ID and Created Date)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ID: #${permission.id}',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: c.textMuted,
                ),
              ),
              if (permission.createdAt != null)
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 11,
                      color: c.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDate(permission.createdAt),
                      style: TextStyle(
                        fontSize: 10.5,
                        color: c.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
