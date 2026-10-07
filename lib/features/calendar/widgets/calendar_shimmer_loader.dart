import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/shared/widgets/shimmer_loading.dart';

/// Shimmer loader placeholder for the Calendar screen while events load.
class CalendarShimmerLoader extends StatelessWidget {
  const CalendarShimmerLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Stats Chips Row
            Row(
              children: List.generate(4, (i) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < 3 ? 8 : 0),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),

            // 2. Month Calendar Card Shimmer
            Container(
              height: 280,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.border.withAlpha(60)),
              ),
            ),
            const SizedBox(height: 20),

            // 3. Section Header Shimmer
            Container(
              width: 140,
              height: 18,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 14),

            // 4. Event Cards Shimmer
            ...List.generate(3, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.border.withAlpha(60)),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
