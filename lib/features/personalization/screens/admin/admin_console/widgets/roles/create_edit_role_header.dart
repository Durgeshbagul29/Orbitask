import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Header for Create / Edit Role Dialog
class CreateEditRoleHeader extends StatelessWidget {
  final bool isEditing;
  final Color selectedColor;
  final VoidCallback onClose;

  const CreateEditRoleHeader({
    super.key,
    required this.isEditing,
    required this.selectedColor,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: selectedColor.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isEditing ? Icons.edit_rounded : Icons.security_rounded,
              color: selectedColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Edit Role Profile' : 'Create Custom Role',
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  isEditing
                      ? 'Update name, description and badge color'
                      : 'Configure dynamic RBAC permissions & scope',
                  style: TextStyle(fontSize: 11.5, color: c.textMuted),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 20),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
