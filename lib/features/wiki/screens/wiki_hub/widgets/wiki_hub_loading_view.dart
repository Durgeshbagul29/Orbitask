import 'package:flutter/material.dart';
import '../../../../../data/widgets/shimmer_loading.dart';

/// Shimmer loading skeleton displayed while Wiki Hub data is initially fetched.
class WikiHubLoadingView extends StatelessWidget {
  const WikiHubLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ShimmerBox(
            width: double.infinity,
            height: 48,
            borderRadius: 12,
          ),
          const SizedBox(height: 16),
          const ShimmerBox(
            width: double.infinity,
            height: 100,
            borderRadius: 16,
          ),
          const SizedBox(height: 24),
          ...List.generate(
            4,
            (i) => const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: ShimmerBox(
                width: double.infinity,
                height: 64,
                borderRadius: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
