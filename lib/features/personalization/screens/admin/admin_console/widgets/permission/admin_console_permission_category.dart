import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/models/permission_model.dart';
import 'admin_console_permission_card.dart';

/// Expandable category section grouping permission cards
class AdminConsolePermissionCategory extends StatelessWidget {
  final String category;
  final List<PermissionModel> permissions;
  final bool isExpanded;
  final VoidCallback onToggle;

  const AdminConsolePermissionCategory({
    super.key,
    required this.category,
    required this.permissions,
    required this.isExpanded,
    required this.onToggle,
  });

  static IconData getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'communication':
        return Icons.chat_bubble_outline_rounded;
      case 'governance':
        return Icons.verified_user_outlined;
      case 'issues':
        return Icons.bug_report_outlined;
      case 'projects':
        return Icons.folder_outlined;
      case 'tasks':
        return Icons.task_alt_outlined;
      case 'wiki':
        return Icons.menu_book_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  static Color getCategoryColor(String category, BuildContext context) {
    switch (category.toLowerCase()) {
      case 'communication':
        return const Color(0xFF0284C7); // Sky blue
      case 'governance':
        return const Color(0xFF7C3AED); // Purple
      case 'issues':
        return const Color(0xFFE11D48); // Rose
      case 'projects':
        return const Color(0xFFD97706); // Amber
      case 'tasks':
        return const Color(0xFF059669); // Emerald
      case 'wiki':
        return const Color(0xFF4F46E5); // Indigo
      default:
        return context.colors.accent;
    }
  }

  static String getCategoryTitle(String category) {
    if (category.isEmpty) return 'General';
    return category[0].toUpperCase() + category.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final catColor = getCategoryColor(category, context);
    final catTitle = getCategoryTitle(category);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isExpanded ? catColor.withAlpha(60) : c.border,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isExpanded ? 6 : 3),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onToggle,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: catColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          getCategoryIcon(category),
                          size: 18,
                          color: catColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              catTitle,
                              style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${permissions.length} ${permissions.length == 1 ? 'permission' : 'permissions'}',
                              style: TextStyle(
                                fontSize: 11,
                                color: c.textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: c.textMuted,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Collapsible Content
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Container(
                decoration: BoxDecoration(
                  color: c.pageBg.withAlpha(120),
                  border: Border(
                    top: BorderSide(color: c.border, width: 1),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                child: Column(
                  children: permissions
                      .map((p) => AdminConsolePermissionCard(permission: p))
                      .toList(),
                ),
              ),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 220),
            ),
          ],
        ),
      ),
    );
  }
}
