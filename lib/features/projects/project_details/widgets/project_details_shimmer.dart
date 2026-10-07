import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/shared/widgets/shimmer_loading.dart';

/// WhatsApp group details-style Shimmer Skeleton loader.
/// Renders an accurate collapsing header, quick actions, tab bar, and participant rows.
class ProjectDetailsShimmer extends StatelessWidget {
  const ProjectDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            // 1. WhatsApp Group Details Header Shimmer
            Container(
              color: c.surface,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
              child: Column(
                children: [
                  const ShimmerCircle(size: 76),
                  const SizedBox(height: 14),
                  const ShimmerBox(width: 180, height: 20, borderRadius: 6),
                  const SizedBox(height: 8),
                  const ShimmerBox(width: 130, height: 13, borderRadius: 4),
                  const SizedBox(height: 6),
                  const ShimmerBox(width: 100, height: 12, borderRadius: 4),
                  const SizedBox(height: 18),

                  // Quick Action Buttons Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildQuickActionShimmer(c),
                      const SizedBox(width: 16),
                      _buildQuickActionShimmer(c),
                      const SizedBox(width: 16),
                      _buildQuickActionShimmer(c),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 2. Tab Bar Pills Shimmer
            Container(
              color: c.surface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: const Row(
                children: [
                  ShimmerBox(width: 90, height: 34, borderRadius: 20),
                  SizedBox(width: 10),
                  ShimmerBox(width: 80, height: 34, borderRadius: 20),
                  SizedBox(width: 10),
                  ShimmerBox(width: 75, height: 34, borderRadius: 20),
                  SizedBox(width: 10),
                  ShimmerBox(width: 70, height: 34, borderRadius: 20),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 3. Participants / Members Section Card Shimmer
            Container(
              color: c.surface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ShimmerBox(width: 140, height: 16, borderRadius: 4),
                      ShimmerBox(width: 24, height: 24, borderRadius: 12),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Add Participant Shimmer Tile
                  const Row(
                    children: [
                      ShimmerCircle(size: 44),
                      SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerBox(width: 120, height: 15, borderRadius: 4),
                          SizedBox(height: 6),
                          ShimmerBox(width: 80, height: 12, borderRadius: 4),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 14),

                  // Member Row Skeletons
                  ...List.generate(5, (index) {
                    return const Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          ShimmerCircle(size: 44),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ShimmerBox(
                                    width: 130, height: 15, borderRadius: 4),
                                SizedBox(height: 6),
                                ShimmerBox(
                                    width: 90, height: 12, borderRadius: 4),
                              ],
                            ),
                          ),
                          ShimmerBox(width: 70, height: 22, borderRadius: 6),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Bottom Danger Zone Shimmer
            Container(
              color: c.surface,
              padding: const EdgeInsets.all(16),
              child: const Row(
                children: [
                  ShimmerCircle(size: 36),
                  SizedBox(width: 14),
                  ShimmerBox(width: 120, height: 16, borderRadius: 4),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionShimmer(AppColors c) {
    return const Column(
      children: [
        ShimmerCircle(size: 48),
        SizedBox(height: 8),
        ShimmerBox(width: 44, height: 11, borderRadius: 4),
      ],
    );
  }
}
