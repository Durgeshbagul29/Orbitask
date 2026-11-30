import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/message_model.dart';

/// Top banner displayed directly above the composer input when editing an existing message.
///
/// Shows:
/// - Pencil icon
/// - "Editing message" label
/// - Message preview
/// - Cancel (✕) button
class EditMessageBar extends StatelessWidget {
  final ProjectMessage? message;
  final String? messageText;
  final VoidCallback onCancel;

  const EditMessageBar({
    super.key,
    this.message,
    this.messageText,
    required this.onCancel,
  }) : assert(message != null || messageText != null,
            'Either message or messageText must be provided');

  String get body => messageText ?? message?.body ?? '';

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          top: BorderSide(color: c.border.withAlpha(80)),
          bottom: BorderSide(color: c.border.withAlpha(80)),
        ),
      ),
      child: Row(
        children: [
          // Left Accent Indicator
          Container(
            width: 3.5,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B), // Amber / Gold for Edit
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),

          // Icon
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.edit_rounded,
              size: 16,
              color: Color(0xFFF59E0B),
            ),
          ),
          const SizedBox(width: 10),

          // Title + Preview Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Editing message',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: c.textMuted,
                  ),
                ),
              ],
            ),
          ),

          // Cancel (✕) Button
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 18),
            color: c.textMuted,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            tooltip: 'Cancel edit',
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}
