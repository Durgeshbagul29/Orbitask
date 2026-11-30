import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Scope selector cards for System vs Project governance
class CreateEditRoleScopeSelector extends StatelessWidget {
  final String selectedScope;
  final ValueChanged<String> onScopeChanged;

  const CreateEditRoleScopeSelector({
    super.key,
    required this.selectedScope,
    required this.onScopeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Governance Scope *',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: c.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildScopeOption(
                context,
                title: 'System',
                subtitle: 'Workspace-wide governance',
                value: 'system',
                icon: Icons.settings_suggest_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildScopeOption(
                context,
                title: 'Project',
                subtitle: 'Project-level governance',
                value: 'project',
                icon: Icons.folder_shared_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildScopeOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String value,
    required IconData icon,
  }) {
    final c = context.colors;
    final isSelected = selectedScope == value;

    return InkWell(
      onTap: () => onScopeChanged(value),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? c.accent.withAlpha(20) : c.pageBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? c.accent : c.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? c.accent : c.textMuted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? c.accent : c.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 10.5, color: c.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
