import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/personalization/controllers/role_management_controller.dart';

/// Search input and scope filter chips for Roles Management tab
class AdminConsoleRolesSearchFilter extends StatelessWidget {
  final TextEditingController searchController;
  final RoleManagementController roleController;

  const AdminConsoleRolesSearchFilter({
    super.key,
    required this.searchController,
    required this.roleController,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchController,
            onChanged: (val) => roleController.setSearchQuery(val),
            decoration: InputDecoration(
              hintText: 'Search roles by name, slug, description...',
              hintStyle: TextStyle(fontSize: 12.5, color: c.textMuted),
              prefixIcon: Icon(Icons.search_rounded, size: 20, color: c.textMuted),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        searchController.clear();
                        roleController.setSearchQuery('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: c.pageBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: c.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: c.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: c.accent, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Scope:',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.textMuted),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildScopeChip(context, 'All Scopes', 'all'),
                      const SizedBox(width: 6),
                      _buildScopeChip(context, 'System', 'system'),
                      const SizedBox(width: 6),
                      _buildScopeChip(context, 'Project', 'project'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScopeChip(BuildContext context, String label, String value) {
    final c = context.colors;
    final isSelected = roleController.selectedScope == value;

    return InkWell(
      onTap: () => roleController.setSelectedScope(value),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? c.accent : c.pageBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? c.accent : c.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : c.textPrimary,
          ),
        ),
      ),
    );
  }
}
