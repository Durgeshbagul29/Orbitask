import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/dev/mock_data.dart';
import 'package:sarachat/core/utils/app_toast.dart';

/// Modal bottom sheet displaying recent notifications
class NotificationsSheet extends StatelessWidget {
  const NotificationsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final data = MockData.instance;
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: c.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Notifications',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  AppToast.success('All notifications marked as read');
                },
                child: const Text('Mark all read'),
              ),
            ],
          ),
          ...data.notifications.map(
            (n) => ListTile(
              leading: CircleAvatar(
                backgroundColor: c.accentSoft,
                child: Icon(
                  Icons.notifications,
                  color: c.accentStrong,
                  size: 18,
                ),
              ),
              title: Text(
                n['title']!,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              subtitle: Text(
                n['body']!,
                style: const TextStyle(fontSize: 12),
              ),
              onTap: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}
