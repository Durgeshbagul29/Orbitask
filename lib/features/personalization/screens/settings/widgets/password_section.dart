import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../controllers/settings_controller.dart';

/// Redesigned Security & Password Section with live password strength meter, security checklist, and inset inputs
class PasswordSection extends StatefulWidget {
  final SettingsController controller;

  const PasswordSection({
    super.key,
    required this.controller,
  });

  @override
  State<PasswordSection> createState() => _PasswordSectionState();
}

class _PasswordSectionState extends State<PasswordSection> {
  int _strengthScore = 0;
  bool _hasMinLength = false;
  bool _hasNumberOrSymbol = false;
  bool _passwordsMatch = false;

  @override
  void initState() {
    super.initState();
    widget.controller.newPasswordController.addListener(_evaluatePassword);
    widget.controller.confirmPasswordController.addListener(_evaluatePassword);
  }

  void _evaluatePassword() {
    final password = widget.controller.newPasswordController.text;
    final confirm = widget.controller.confirmPasswordController.text;

    int score = 0;
    final minLen = password.length >= 8;
    final numOrSym = RegExp(r'[0-9!@#\$%^&*(),.?":{}|<>]').hasMatch(password);
    final match = password.isNotEmpty && password == confirm;

    if (minLen) score++;
    if (numOrSym) score++;
    if (password.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password)) score++;

    if (mounted) {
      setState(() {
        _strengthScore = score;
        _hasMinLength = minLen;
        _hasNumberOrSymbol = numOrSym;
        _passwordsMatch = match;
      });
    }
  }

  Color _getStrengthColor() {
    switch (_strengthScore) {
      case 1:
        return const Color(0xFFEF4444); // Red
      case 2:
        return const Color(0xFFF59E0B); // Amber
      case 3:
        return const Color(0xFF3B82F6); // Blue
      case 4:
        return const Color(0xFF10B981); // Emerald
      default:
        return Colors.grey.shade400;
    }
  }

  String _getStrengthLabel() {
    switch (_strengthScore) {
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Strong';
      default:
        return 'Too Short';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final controller = widget.controller;
    final isSaving = controller.isPasswordSaving;
    final fieldErrors = controller.passwordFieldErrors;
    final newPassText = controller.newPasswordController.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Security overview banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.accentSoft.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.accent.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.accent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.shield_rounded,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Account Security Protection',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                        fontFamily: 'Sora',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Your password protects all tasks, files, and chat messages.',
                      style: TextStyle(fontSize: 11.5, color: c.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // General error notice
        if (controller.passwordError != null) ...[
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
                    controller.passwordError!,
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
          const SizedBox(height: 16),
        ],

        // 1. Current Password
        _buildFieldLabel(c, 'Current Password', isRequired: true),
        _buildModernPasswordField(
          context: context,
          controller: controller.currentPasswordController,
          hintText: 'Enter current password',
          isObscured: controller.obscureCurrent,
          onToggleObscure: controller.toggleObscureCurrent,
          errorText: fieldErrors['current_password'],
          enabled: !isSaving,
        ),
        const SizedBox(height: 16),

        // 2. New Password
        _buildFieldLabel(c, 'New Password', isRequired: true),
        _buildModernPasswordField(
          context: context,
          controller: controller.newPasswordController,
          hintText: 'Enter secure new password',
          isObscured: controller.obscureNew,
          onToggleObscure: controller.toggleObscureNew,
          errorText: fieldErrors['password'],
          enabled: !isSaving,
        ),

        // Live Password Strength Meter
        if (newPassText.isNotEmpty) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: List.generate(4, (index) {
                    final isActive = index < _strengthScore;
                    return Expanded(
                      child: Container(
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: isActive
                              ? _getStrengthColor()
                              : c.border.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _getStrengthLabel(),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: _getStrengthColor(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Security Checklist
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.pageBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.border.withValues(alpha: 0.6)),
            ),
            child: Column(
              children: [
                _buildChecklistItem(
                  label: 'At least 8 characters long',
                  isMet: _hasMinLength,
                  c: c,
                ),
                const SizedBox(height: 6),
                _buildChecklistItem(
                  label: 'Includes numbers or special symbols',
                  isMet: _hasNumberOrSymbol,
                  c: c,
                ),
                if (controller.confirmPasswordController.text.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _buildChecklistItem(
                    label: 'Password and confirmation match',
                    isMet: _passwordsMatch,
                    c: c,
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),

        // 3. Confirm New Password
        _buildFieldLabel(c, 'Confirm New Password', isRequired: true),
        _buildModernPasswordField(
          context: context,
          controller: controller.confirmPasswordController,
          hintText: 'Re-enter new password',
          isObscured: controller.obscureConfirm,
          onToggleObscure: controller.toggleObscureConfirm,
          errorText: fieldErrors['password_confirmation'],
          enabled: !isSaving,
        ),
        const SizedBox(height: 24),

        // Update Password Action Button
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: isSaving ? null : () => controller.updatePassword(),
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
                      Icon(Icons.lock_reset_rounded, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Update Security Password',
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

  Widget _buildModernPasswordField({
    required BuildContext context,
    required TextEditingController controller,
    required String hintText,
    required bool isObscured,
    required VoidCallback onToggleObscure,
    required bool enabled,
    String? errorText,
  }) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: c.pageBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: errorText != null
                  ? c.danger
                  : c.border.withValues(alpha: 0.8),
            ),
          ),
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            obscureText: isObscured,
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
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: c.accent, width: 1.5),
              ),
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
                  child: Icon(Icons.key_rounded, size: 16, color: c.accent),
                ),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  isObscured
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: c.textMuted,
                  size: 18,
                ),
                onPressed: onToggleObscure,
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              errorText,
              style: TextStyle(
                  color: c.danger, fontSize: 11.5, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildChecklistItem({
    required String label,
    required bool isMet,
    required AppColors c,
  }) {
    return Row(
      children: [
        Icon(
          isMet
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 14,
          color: isMet
              ? const Color(0xFF10B981)
              : c.textMuted.withValues(alpha: 0.6),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: isMet ? c.textPrimary : c.textMuted,
              fontWeight: isMet ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}
