import 'package:flutter/material.dart';
import 'package:projectchat/data/widgets/shimmer_loading.dart';

/// Reusable loading shimmer list for project meetings and history screens.
class MeetingLoadingShimmer extends StatelessWidget {
  final int itemCount;
  final double itemHeight;

  const MeetingLoadingShimmer({
    super.key,
    this.itemCount = 3,
    this.itemHeight = 100,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        itemCount,
        (_) => AppShimmer(
          child: ShimmerBox(
            height: itemHeight,
            borderRadius: 16,
            margin: const EdgeInsets.only(bottom: 10),
          ),
        ),
      ),
    );
  }
}
