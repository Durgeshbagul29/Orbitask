import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/error/error_messages.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../controllers/forgot_password_controller.dart';

/// Production-ready Forgot Password Screen with inline validation,
/// dynamic backend feedback, duplicate request prevention, and success state.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _controller = ForgotPasswordController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerUpdate);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _handleSendResetLink() async {
    FocusScope.of(context).unfocus();
    _controller.clearError();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      final response = await _controller.sendResetLink(
        email: _emailController.text,
      );

      if (!mounted || response == null) return;

      AppToast.success(response.message.isNotEmpty
          ? response.message
          : 'Password reset link sent to your email.');
    } on AppException catch (e) {
      if (mounted) {
        AppToast.error(e.message);
      }
    } catch (_) {
      if (mounted) {
        AppToast.error(ErrorMessages.unknown);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isLoading = _controller.isLoading;
    final isSuccess = _controller.isSuccess;

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: c.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back to Login',
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            child:
                isSuccess ? _buildSuccessView(c) : _buildFormView(c, isLoading),
          ),
        ),
      ),
    );
  }

  /// Form View for entering email and requesting reset link
  Widget _buildFormView(AppColors c, bool isLoading) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Branding Logo
          Center(
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: c.accent.withAlpha(25),
                shape: BoxShape.circle,
                border: Border.all(
                  color: c.accent.withAlpha(50),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Image.asset(
                  'assets/logo.png',
                  width: 44,
                  height: 44,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.lock_reset_rounded,
                    size: 36,
                    color: c.accent,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            'Forgot Password?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Sora',
              color: c.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),

          // Subtitle / Instructions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              "Enter your registered email address and we'll send you a link to reset your password.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.textMuted,
                fontSize: 14,
                height: 1.45,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Email Field Label
          Text(
            'Email address',
            style: TextStyle(
              color: c.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),

          // Email Text Form Field
          TextFormField(
            controller: _emailController,
            focusNode: _emailFocusNode,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            enabled: !isLoading,
            onFieldSubmitted: (_) => _handleSendResetLink(),
            style: TextStyle(color: c.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'name@company.com',
              hintStyle:
                  TextStyle(color: c.textMuted.withAlpha(120), fontSize: 14),
              prefixIcon: Icon(Icons.mail_outline_rounded,
                  size: 20, color: c.textMuted),
              filled: true,
              fillColor: c.surface,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: c.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: c.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: c.accent, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.redAccent, width: 1),
              ),
            ),
            validator: (val) {
              final trimmed = val?.trim() ?? '';
              if (trimmed.isEmpty) {
                return ErrorMessages.emailRequired;
              }
              if (!RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$')
                  .hasMatch(trimmed)) {
                return ErrorMessages.emailInvalid;
              }
              return null;
            },
          ),

          // Controller Error Feedback if present
          if (_controller.errorMessage != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.redAccent.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.redAccent.withAlpha(80)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 16, color: Colors.redAccent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _controller.errorMessage!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 28),

          // Submit Action Button
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: isLoading ? null : _handleSendResetLink,
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                disabledBackgroundColor: c.accent.withAlpha(120),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Send Reset Link',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 20),

          // Back to Login Link
          Center(
            child: TextButton.icon(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              icon:
                  Icon(Icons.arrow_back_rounded, size: 16, color: c.textMuted),
              label: Text(
                'Back to Login',
                style: TextStyle(
                  color: c.textMuted,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Success View displayed after reset link is sent
  Widget _buildSuccessView(AppColors c) {
    final message = _controller.successMessage ??
        'We have emailed your password reset link.';
    final masked = _controller.maskedEmail;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Success Icon
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: c.accentSoft,
              shape: BoxShape.circle,
              border: Border.all(
                color: c.accent.withAlpha(60),
                width: 2,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.mark_email_read_rounded,
                size: 40,
                color: c.accentStrong,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Success Title
        Text(
          'Reset Link Sent',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Sora',
            color: c.textPrimary,
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 12),

        // Dynamic Backend Message
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),

        // Masked Email Badge
        if (masked.isNotEmpty)
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.mail_rounded, size: 14, color: c.accent),
                  const SizedBox(width: 6),
                  Text(
                    masked,
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 16),

        // Inbox Instruction
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'Please check your inbox (and spam folder) and follow the instructions to create a new password.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: c.textMuted,
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
        ),

        const SizedBox(height: 32),

        // Back to Login Primary Button
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: c.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Back to Login',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Try another email button
        Center(
          child: TextButton(
            onPressed: () => _controller.resetState(),
            child: Text(
              'Try another email',
              style: TextStyle(
                color: c.textMuted,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
