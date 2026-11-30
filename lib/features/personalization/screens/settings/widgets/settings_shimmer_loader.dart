import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import '../../../../../data/widgets/shimmer_loading.dart';

/// Shimmer skeleton loader for Settings and User Details screens
class UserDetailsShimmerLoader extends StatelessWidget {
  const UserDetailsShimmerLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Header Shimmer
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: c.pageBg,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                                width: 140,
                                height: 18,
                                decoration: BoxDecoration(
                                    color: c.pageBg,
                                    borderRadius: BorderRadius.circular(4))),
                            const SizedBox(height: 8),
                            Container(
                                width: 90,
                                height: 14,
                                decoration: BoxDecoration(
                                    color: c.pageBg,
                                    borderRadius: BorderRadius.circular(4))),
                            const SizedBox(height: 8),
                            Container(
                                width: 120,
                                height: 14,
                                decoration: BoxDecoration(
                                    color: c.pageBg,
                                    borderRadius: BorderRadius.circular(4))),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(height: 1, color: c.border),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                          child: Container(
                              height: 36,
                              decoration: BoxDecoration(
                                  color: c.pageBg,
                                  borderRadius: BorderRadius.circular(8)))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Container(
                              height: 36,
                              decoration: BoxDecoration(
                                  color: c.pageBg,
                                  borderRadius: BorderRadius.circular(8)))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Task Stats Shimmer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      width: 110,
                      height: 16,
                      decoration: BoxDecoration(
                          color: c.pageBg,
                          borderRadius: BorderRadius.circular(4))),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                          child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                  color: c.pageBg,
                                  borderRadius: BorderRadius.circular(10)))),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                  color: c.pageBg,
                                  borderRadius: BorderRadius.circular(10)))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                          child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                  color: c.pageBg,
                                  borderRadius: BorderRadius.circular(10)))),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                  color: c.pageBg,
                                  borderRadius: BorderRadius.circular(10)))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                      height: 48,
                      decoration: BoxDecoration(
                          color: c.pageBg,
                          borderRadius: BorderRadius.circular(10))),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Projects Shimmer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      width: 100,
                      height: 16,
                      decoration: BoxDecoration(
                          color: c.pageBg,
                          borderRadius: BorderRadius.circular(4))),
                  const SizedBox(height: 12),
                  Container(
                      height: 48,
                      decoration: BoxDecoration(
                          color: c.pageBg,
                          borderRadius: BorderRadius.circular(10))),
                  const SizedBox(height: 8),
                  Container(
                      height: 48,
                      decoration: BoxDecoration(
                          color: c.pageBg,
                          borderRadius: BorderRadius.circular(10))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
