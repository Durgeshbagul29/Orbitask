import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

class TasksSelectionBottomBar extends StatelessWidget {
  final bool isActionDisabled;
  final VoidCallback onBulkUpdate;
  final VoidCallback onBulkDelete;

  const TasksSelectionBottomBar({
    super.key,
    required this.isActionDisabled,
    required this.onBulkUpdate,
    required this.onBulkDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isActionDisabled ? null : onBulkUpdate,
                icon: const Icon(Icons.drive_file_rename_outline_rounded,
                    size: 18),
                label: const Text('Bulk Update',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: isActionDisabled ? null : onBulkDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Bulk Delete',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
