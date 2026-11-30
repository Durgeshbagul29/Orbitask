import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// WhatsApp-style floating attachment menu anchored right on top of the text input bar.
///
/// Features:
/// - Positioned directly above the composer text field (NOT centered on screen)
/// - WhatsApp signature circular gradient action buttons (Document, Gallery, Audio, Poll)
/// - Crisp typography labels beneath each circle
/// - WhatsApp pop-up spring scale & slide animation
/// - Dismissible by tapping outside the card
class AttachmentDialog extends StatelessWidget {
  final VoidCallback? onImage;
  final VoidCallback? onVideo;
  final VoidCallback? onPoll;
  final VoidCallback? onFile;
  final VoidCallback? onVoice;

  const AttachmentDialog({
    super.key,
    this.onImage,
    this.onVideo,
    this.onPoll,
    this.onFile,
    this.onVoice,
  });

  /// Displays the WhatsApp-style attachment menu floating above the text field.
  static Future<void> show(
    BuildContext context, {
    VoidCallback? onImage,
    VoidCallback? onVideo,
    VoidCallback? onPoll,
    VoidCallback? onFile,
    VoidCallback? onVoice,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'AttachmentMenu',
      barrierColor: Colors.black26,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (ctx, anim1, anim2) {
        final mediaQuery = MediaQuery.of(ctx);
        // Sits right on top of the bottom composer bar (approx 68px) + insets
        final bottomOffset =
            mediaQuery.viewInsets.bottom + mediaQuery.padding.bottom + 68.0;

        return Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: bottomOffset,
              left: 14,
              right: 14,
            ),
            child: Material(
              color: Colors.transparent,
              child: AttachmentDialog(
                onImage: onImage,
                onVideo: onVideo,
                onPoll: onPoll,
                onFile: onFile,
                onVoice: onVoice,
              ),
            ),
          ),
        );
      },
      transitionBuilder: (ctx, anim, secondaryAnim, child) {
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.25),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.85, end: 1.0).animate(curved),
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: c.isDark ? const Color(0xFF1F2C34) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: c.isDark ? const Color(0xFF2A3942) : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(c.isDark ? 90 : 25),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _WhatsAppAttachItem(
            icon: Icons.insert_drive_file_rounded,
            label: 'Document',
            gradient: const LinearGradient(
              colors: [Color(0xFF5F66CD), Color(0xFF4338CA)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            onTap: () {
              Navigator.pop(context);
              onFile?.call();
            },
          ),
          _WhatsAppAttachItem(
            icon: Icons.photo_library_rounded,
            label: 'Gallery',
            gradient: const LinearGradient(
              colors: [Color(0xFFD946EF), Color(0xFFA855F7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            onTap: () {
              Navigator.pop(context);
              onImage?.call();
            },
          ),
          _WhatsAppAttachItem(
            icon: Icons.videocam_rounded,
            label: 'Video',
            gradient: const LinearGradient(
              colors: [Color(0xFFE11D48), Color(0xFFBE123C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            onTap: () {
              Navigator.pop(context);
              onVideo?.call();
            },
          ),
          _WhatsAppAttachItem(
            icon: Icons.headset_rounded,
            label: 'Audio',
            gradient: const LinearGradient(
              colors: [Color(0xFFFF7A59), Color(0xFFEA580C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            onTap: () {
              Navigator.pop(context);
              onVoice?.call();
            },
          ),
          _WhatsAppAttachItem(
            icon: Icons.poll_rounded,
            label: 'Poll',
            gradient: const LinearGradient(
              colors: [Color(0xFF00A884), Color(0xFF059669)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            onTap: () {
              Navigator.pop(context);
              onPoll?.call();
            },
          ),
        ],
      ),
    );
  }
}

/// WhatsApp-style circular colored button with label underneath
class _WhatsAppAttachItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback onTap;

  const _WhatsAppAttachItem({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // WhatsApp circular gradient icon button
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: gradient,
                  boxShadow: [
                    BoxShadow(
                      color: gradient.colors.first.withAlpha(75),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(height: 6),
              // WhatsApp clean label beneath icon
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: c.isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF475569),
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
