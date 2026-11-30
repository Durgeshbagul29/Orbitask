import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import '../../../../../../../data/widgets/shimmer_loading.dart';

/// Shimmer loading skeleton rows for notifications screen
class NotificationShimmer extends StatelessWidget {
  final int count;

  const NotificationShimmer({
    super.key,
    this.count = 7,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AppShimmer(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: count,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.border.withValues(alpha: 0.4)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 40, height: 40, borderRadius: 12),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(width: 170, height: 14, borderRadius: 4),
                      SizedBox(height: 8),
                      ShimmerBox(
                          width: double.infinity, height: 12, borderRadius: 4),
                      SizedBox(height: 6),
                      ShimmerBox(width: 120, height: 12, borderRadius: 4),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          ShimmerBox(width: 80, height: 14, borderRadius: 4),
                          SizedBox(width: 8),
                          ShimmerBox(width: 50, height: 10, borderRadius: 4),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
