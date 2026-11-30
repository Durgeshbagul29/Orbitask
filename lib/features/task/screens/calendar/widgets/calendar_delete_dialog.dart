import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../../controllers/calendar_controller.dart';
import '../../../models/calendar_event_model.dart';

/// Confirmation dialog for permanently deleting a calendar event.
class CalendarDeleteDialog extends StatefulWidget {
  final CalendarEventModel event;
  final CalendarController controller;

  const CalendarDeleteDialog({
    super.key,
    required this.event,
    required this.controller,
  });

  /// Displays the confirmation dialog and returns true if deleted successfully.
  static Future<bool?> show(
    BuildContext context, {
    required CalendarEventModel event,
    required CalendarController controller,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          CalendarDeleteDialog(event: event, controller: controller),
    );
  }

  @override
  State<CalendarDeleteDialog> createState() => _CalendarDeleteDialogState();
}

class _CalendarDeleteDialogState extends State<CalendarDeleteDialog> {
  bool _isDeleting = false;

  Future<void> _handleDelete() async {
    setState(() => _isDeleting = true);

    try {
      final success = await widget.controller.deleteEvent(widget.event.id);
      if (mounted) {
        if (success) {
          AppToast.success('Event "${widget.event.title}" deleted');
          Navigator.of(context).pop(true);
        } else {
          setState(() => _isDeleting = false);
          AppToast.error('Failed to delete event');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDeleting = false);
        final raw =
            e.toString().replaceFirst(RegExp(r'^[A-Za-z]+Exception:\s*'), '');
        AppToast.error(raw.isEmpty ? 'Failed to delete event' : raw);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final event = widget.event;

    return Dialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: c.border.withAlpha(80)),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Trash Icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.red.withAlpha(22),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red.withAlpha(50), width: 1.5),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: Colors.redAccent,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              'Delete Calendar Event',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              'Are you sure you want to permanently delete this event? This action cannot be undone.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: c.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),

            // Event Info Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.pageBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.border.withAlpha(70)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: event.typeColor.withAlpha(22),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      event.typeIcon,
                      size: 20,
                      color: event.typeColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${event.formattedDate}${event.formattedTime.isNotEmpty ? " · ${event.formattedTime}" : ""}',
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isDeleting
                        ? null
                        : () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.textPrimary,
                      side: BorderSide(color: c.border),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isDeleting ? null : _handleDelete,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isDeleting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Delete',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
