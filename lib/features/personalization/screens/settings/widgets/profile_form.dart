import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../controllers/settings_controller.dart';

/// Redesigned Profile Form with inset inputs, icon badges, interactive avatar color studio, and action button
class ProfileForm extends StatelessWidget {
  final SettingsController controller;

  const ProfileForm({
    super.key,
    required this.controller,
  });

  Color _parseHexColor(String hexString) {
    var hex = hexString.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    try {
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return const Color(0xFF6D5BD0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isSaving = controller.isProfileSaving;
    final initials = controller.currentUser?.initials ?? 'AU';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (controller.profileError != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: c.dangerSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.danger.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline_rounded, size: 20, color: c.danger),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    controller.profileError!,
                    style: TextStyle(
                      color: c.danger,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],

        // Full Name Field
        _buildFieldLabel(c, 'Full Name', isRequired: true),
        _buildModernInputField(
          context: context,
          controller: controller.nameController,
          hintText: 'e.g. Admin User',
          icon: Icons.person_rounded,
          enabled: !isSaving,
        ),
        const SizedBox(height: 16),

        // Username Field
        _buildFieldLabel(c, 'Username', isRequired: true),
        _buildModernInputField(
          context: context,
          controller: controller.usernameController,
          hintText: 'e.g. adminuser',
          icon: Icons.alternate_email_rounded,
          enabled: !isSaving,
          prefixText: '@',
        ),
        const SizedBox(height: 16),

        // Email Address Field
        _buildFieldLabel(c, 'Email Address', isRequired: true),
        _buildModernInputField(
          context: context,
          controller: controller.emailController,
          hintText: 'admin@sarachat.io',
          icon: Icons.mail_rounded,
          keyboardType: TextInputType.emailAddress,
          enabled: !isSaving,
        ),
        const SizedBox(height: 16),

        // Two Column row for Job Title and Phone
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel(c, 'Job Title'),
                  _buildModernInputField(
                    context: context,
                    controller: controller.titleController,
                    hintText: 'e.g. Architect',
                    icon: Icons.badge_rounded,
                    enabled: !isSaving,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel(c, 'Phone'),
                  _buildModernInputField(
                    context: context,
                    controller: controller.phoneController,
                    hintText: '+1 555-0100',
                    icon: Icons.phone_rounded,
                    keyboardType: TextInputType.phone,
                    enabled: !isSaving,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Avatar Color Studio
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.pageBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border.withValues(alpha: 0.7)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: _parseHexColor(controller.selectedAvatarColor),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _parseHexColor(controller.selectedAvatarColor)
                              .withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Sora',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Avatar Accent Color',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                            fontFamily: 'Sora',
                          ),
                        ),
                        Text(
                          'Fallback color for your initials and theme badges',
                          style: TextStyle(fontSize: 11.5, color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: c.border),
                    ),
                    child: Text(
                      controller.selectedAvatarColor.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: SettingsController.avatarColorPalette.map((hex) {
                  final isSelected =
                      controller.selectedAvatarColor.toLowerCase() ==
                          hex.toLowerCase();
                  final color = _parseHexColor(hex);

                  return GestureDetector(
                    onTap: isSaving
                        ? null
                        : () => controller.selectAvatarColor(hex),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? c.surface : Colors.transparent,
                          width: 2.5,
                        ),
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: color.withValues(alpha: 0.5),
                              blurRadius: 10,
                              spreadRadius: 1.5,
                            )
                          else
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                        ],
                      ),
                      child: isSelected
                          ? const Center(
                              child: Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Save Profile Button
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed:
                isSaving ? null : () => controller.updateProfile(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: c.accent,
              foregroundColor: Colors.white,
              elevation: 2,
              shadowColor: c.accent.withValues(alpha: 0.35),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save_rounded, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Save Profile Changes',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Sora',
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(AppColors c, String label,
      {bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 2),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
              letterSpacing: -0.1,
            ),
          ),
          if (isRequired)
            Text(
              ' *',
              style: TextStyle(
                color: c.accent,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildModernInputField({
    required BuildContext context,
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool enabled = true,
    TextInputType keyboardType = TextInputType.text,
    String? prefixText,
  }) {
    final c = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: c.pageBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border.withValues(alpha: 0.8)),
      ),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        style: TextStyle(
          color: c.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: c.accent, width: 1.5),
          ),
          disabledBorder: InputBorder.none,
          hintText: hintText,
          hintStyle: TextStyle(
            color: c.textMuted.withValues(alpha: 0.7),
            fontSize: 13,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.all(8),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: c.border.withValues(alpha: 0.5)),
              ),
              child: Icon(icon, size: 16, color: c.accent),
            ),
          ),
          prefixText: prefixText,
          prefixStyle: TextStyle(
            color: c.accent,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
