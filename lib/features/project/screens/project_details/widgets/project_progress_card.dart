import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Progress card displaying the overall completion percentage, animated bar, status, and an interactive update action.
class ProjectProgressCard extends StatelessWidget {
  final int progress;
  final String status;
  final bool isUpdating;
  final VoidCallback onUpdateTap;

  const ProjectProgressCard({
    super.key,
    required this.progress,
    required this.status,
    this.isUpdating = false,
    required this.onUpdateTap,
  });

  Color _getProgressColor(BuildContext context, int val) {
    if (val < 30) return const Color(0xFFF59E0B); // Amber
    if (val < 75) return context.colors.accent; // Brand Accent Teal
    return const Color(0xFF10B981); // Emerald Green
  }

  String _getStatusText(int val) {
    if (val == 100) return 'Completed';
    if (val >= 75) return 'Nearly Done - On Track';
    if (val >= 40) return 'Active - In Progress';
    if (val > 0) return 'Early Phase';
    return 'Not Started';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final progressColor = _getProgressColor(context, progress);
    final clampedProgress = progress.clamp(0, 100);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Title & Percentage
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: progressColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.trending_up_rounded,
                        color: progressColor, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Project Progress',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        _getStatusText(clampedProgress),
                        style: TextStyle(
                          fontSize: 12,
                          color: c.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Large Percentage Indicator
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$clampedProgress',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: progressColor,
                      letterSpacing: -1,
                    ),
                  ),
                  Text(
                    '%',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: progressColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Animated Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(
                  height: 10,
                  width: double.infinity,
                  color: c.pageBg,
                ),
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  widthFactor: clampedProgress / 100.0,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          progressColor.withValues(alpha: 0.85),
                          progressColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Bottom Action Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$clampedProgress of 100% completed',
                style: TextStyle(
                  fontSize: 12,
                  color: c.textMuted,
                ),
              ),

              // Update Progress Button
              InkWell(
                onTap: isUpdating ? null : onUpdateTap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: c.pageBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isUpdating) ...[
                        SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(c.accent),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ] else ...[
                        Icon(Icons.tune_rounded,
                            size: 14, color: c.textPrimary),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        'Update',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
