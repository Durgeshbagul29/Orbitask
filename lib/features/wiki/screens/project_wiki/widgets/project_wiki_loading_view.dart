import 'package:flutter/material.dart';
import 'package:projectchat/data/widgets/shimmer_loading.dart';

/// Shimmer loading skeleton for the Project Wiki screen.
class ProjectWikiLoadingView extends StatelessWidget {
  const ProjectWikiLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ShimmerBox(
              width: double.infinity, height: 44, borderRadius: 12),
          const SizedBox(height: 16),
          const ShimmerBox(
              width: double.infinity, height: 80, borderRadius: 12),
          const SizedBox(height: 20),
          ...List.generate(
            5,
            (i) => const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: ShimmerBox(
                width: double.infinity,
                height: 48,
                borderRadius: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
