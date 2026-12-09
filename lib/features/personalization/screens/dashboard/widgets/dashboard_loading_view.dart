import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/shimmer_loading.dart';

/// Shimmer skeleton loading view displayed while fetching initial dashboard data.
class DashboardLoadingView extends StatelessWidget {
  const DashboardLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Header Greeting Skeleton
          const Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ShimmerBox(width: 160, height: 24, borderRadius: 6),
                      SizedBox(width: 8),
                      ShimmerBox(width: 55, height: 20, borderRadius: 6),
                    ],
                  ),
                  SizedBox(height: 6),
                  ShimmerBox(width: 240, height: 14, borderRadius: 4),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 2x2 KPI Stat Cards Grid Skeleton
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.38,
            children: List.generate(
              4,
              (index) => Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border.withAlpha(80)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ShimmerBox(width: 75, height: 12, borderRadius: 4),
                        ShimmerCircle(size: 26),
                      ],
                    ),
                    ShimmerBox(width: 50, height: 24, borderRadius: 6),
                    ShimmerBox(width: 85, height: 10, borderRadius: 4),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Weekly Velocity Chart Skeleton
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border.withAlpha(80)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBox(width: 120, height: 16, borderRadius: 4),
                const SizedBox(height: 20),
                const SizedBox(
                  height: 90,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ShimmerBox(width: 20, height: 35, borderRadius: 5),
                      ShimmerBox(width: 20, height: 60, borderRadius: 5),
                      ShimmerBox(width: 20, height: 45, borderRadius: 5),
                      ShimmerBox(width: 20, height: 75, borderRadius: 5),
                      ShimmerBox(width: 20, height: 30, borderRadius: 5),
                      ShimmerBox(width: 20, height: 50, borderRadius: 5),
                      ShimmerBox(width: 20, height: 25, borderRadius: 5),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(
                    7,
                    (i) => const ShimmerBox(
                        width: 20, height: 10, borderRadius: 3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Active Projects Section Skeleton
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border.withAlpha(80)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerBox(width: 110, height: 16, borderRadius: 4),
                    ShimmerBox(width: 60, height: 14, borderRadius: 4),
                  ],
                ),
                const SizedBox(height: 16),
                ...List.generate(
                  2,
                  (i) => const Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        ShimmerBox(width: 10, height: 38, borderRadius: 4),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShimmerBox(
                                  width: 140, height: 14, borderRadius: 4),
                              SizedBox(height: 8),
                              ShimmerBox(height: 5, borderRadius: 4),
                              SizedBox(height: 8),
                              ShimmerBox(
                                  width: 110, height: 10, borderRadius: 4),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
