import 'package:flutter/material.dart';
import 'package:projectchat/data/widgets/shimmer_loading.dart';

/// Shimmer loading skeleton displayed while Wiki Page Detail data is fetched.
class WikiDetailLoadingView extends StatelessWidget {
  const WikiDetailLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const ShimmerBox(width: 60, height: 60, borderRadius: 16),
          const SizedBox(height: 20),
          const ShimmerBox(width: double.infinity, height: 28, borderRadius: 6),
          const SizedBox(height: 8),
          const ShimmerBox(width: 200, height: 20, borderRadius: 6),
          const SizedBox(height: 24),
          ...List.generate(
            4,
            (i) => const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: ShimmerBox(
                  width: double.infinity, height: 50, borderRadius: 8),
            ),
          ),
        ],
      ),
    );
  }
}
