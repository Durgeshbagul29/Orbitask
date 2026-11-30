import 'package:flutter/material.dart';
import 'package:projectchat/data/widgets/shimmer_loading.dart';
import 'package:projectchat/core/theme/app_theme.dart';

class FileShimmerLoader extends StatelessWidget {
  final bool isGrid;

  const FileShimmerLoader({super.key, this.isGrid = true});

  @override
  Widget build(BuildContext context) {
    return isGrid ? const _GridShimmer() : const _ListShimmer();
  }
}

class _GridShimmer extends StatelessWidget {
  const _GridShimmer();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppShimmer(
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.86,
        ),
        itemCount: 8,
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border.withAlpha(80)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(height: 64, borderRadius: 12),
                SizedBox(height: 10),
                ShimmerBox(height: 14, width: 110, borderRadius: 4),
                SizedBox(height: 6),
                ShimmerBox(height: 12, width: 70, borderRadius: 4),
                Spacer(),
                Row(
                  children: [
                    ShimmerCircle(size: 20),
                    SizedBox(width: 8),
                    ShimmerBox(height: 10, width: 50, borderRadius: 4),
                    Spacer(),
                    ShimmerBox(height: 10, width: 35, borderRadius: 4),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ListShimmer extends StatelessWidget {
  const _ListShimmer();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppShimmer(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: 8,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.border.withAlpha(80)),
            ),
            child: const Row(
              children: [
                ShimmerBox(height: 48, width: 48, borderRadius: 12),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(height: 14, width: 140, borderRadius: 4),
                      SizedBox(height: 6),
                      Row(
                        children: [
                          ShimmerBox(height: 12, width: 60, borderRadius: 4),
                          SizedBox(width: 8),
                          ShimmerBox(height: 12, width: 80, borderRadius: 4),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                ShimmerCircle(size: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}
