import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import '../../../../../../data/widgets/shimmer_loading.dart';

/// Loading skeleton for Admin Console and Permission Catalog
class AdminConsoleLoading extends StatelessWidget {
  final bool showStats;
  final int categoryCount;

  const AdminConsoleLoading({
    super.key,
    this.showStats = true,
    this.categoryCount = 3,
  });

  Widget _buildBox({
    required double width,
    required double height,
    double radius = 8,
    Color? color,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  Widget _buildStatSkeleton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBox(width: 80, height: 12),
              _buildBox(width: 28, height: 28, radius: 8),
            ],
          ),
          const SizedBox(height: 12),
          _buildBox(width: 48, height: 22),
        ],
      ),
    );
  }

  Widget _buildCategorySkeleton(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                _buildBox(width: 32, height: 32, radius: 8),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBox(width: 120, height: 14),
                    const SizedBox(height: 6),
                    _buildBox(width: 70, height: 10),
                  ],
                ),
                const Spacer(),
                _buildBox(width: 20, height: 20, radius: 10),
              ],
            ),
          ),
          Divider(height: 1, color: context.colors.border),
          // Skeletons of permission cards
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildCardSkeleton(context),
                const SizedBox(height: 8),
                _buildCardSkeleton(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardSkeleton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.pageBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBox(width: 140, height: 14),
              _buildBox(width: 60, height: 18, radius: 6),
            ],
          ),
          const SizedBox(height: 8),
          _buildBox(width: 90, height: 12, radius: 4),
          const SizedBox(height: 6),
          _buildBox(width: double.infinity, height: 12),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBox(width: 50, height: 10),
              _buildBox(width: 80, height: 10),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showStats) ...[
              // Stats grid
              Row(
                children: [
                  Expanded(child: _buildStatSkeleton(context)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildStatSkeleton(context)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildStatSkeleton(context)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildStatSkeleton(context)),
                ],
              ),
              const SizedBox(height: 18),
            ],
            // Search skeleton
            _buildBox(width: double.infinity, height: 42, radius: 10),
            const SizedBox(height: 16),
            // Categories skeletons
            for (int i = 0; i < categoryCount; i++)
              _buildCategorySkeleton(context),
          ],
        ),
      ),
    );
  }
}
