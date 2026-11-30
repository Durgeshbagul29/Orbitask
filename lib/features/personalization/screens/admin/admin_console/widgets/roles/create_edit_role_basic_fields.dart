import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Text fields for Role Display Name, Slug Identifier, and Description
class CreateEditRoleBasicFields extends StatelessWidget {
  final TextEditingController displayNameController;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final bool isEditing;
  final ValueChanged<String> onDisplayNameChanged;

  const CreateEditRoleBasicFields({
    super.key,
    required this.displayNameController,
    required this.nameController,
    required this.descriptionController,
    required this.isEditing,
    required this.onDisplayNameChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Display Name
        Text(
          'Display Name *',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: c.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: displayNameController,
          onChanged: onDisplayNameChanged,
          decoration: _inputDecoration(c, 'e.g. QA Lead, Release Manager'),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return 'Display name is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Role Identifier Slug (Only when creating)
        if (!isEditing) ...[
          Text(
            'Role Identifier (Slug) *',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: nameController,
            decoration: _inputDecoration(c, 'e.g. qa_lead, release_manager'),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Role identifier is required';
              }
              if (!RegExp(r'^[a-z0-9_]+$').hasMatch(val.trim())) {
                return 'Only lowercase letters, numbers, and underscores';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
        ],

        // Description
        Text(
          'Description',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: c.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: descriptionController,
          maxLines: 2,
          decoration: _inputDecoration(
            c,
            'Describe roles, responsibilities, and permissions...',
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(AppColors c, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12.5, color: c.textMuted),
      filled: true,
      fillColor: c.pageBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
    );
  }
}
