import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/data/widgets/section_card.dart';
import 'package:projectchat/features/personalization/models/dashboard_model.dart';

/// Bar chart card showing daily task/activity velocity over the week.
class DashboardWeeklyActivityCard extends StatelessWidget {
  final List<WeeklyActivityItem> items;

  const DashboardWeeklyActivityCard({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final maxCount =
        items.fold<int>(1, (max, item) => item.count > max ? item.count : max);

    return SectionCard(
      title: 'Weekly Velocity',
      child: Column(
        children: [
          const SizedBox(height: 8),
          SizedBox(
            height: 115,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: items.map((item) {
                final ratio = maxCount > 0
                    ? (item.count / maxCount).clamp(0.08, 1.0)
                    : 0.08;
                final isHighlight = item.count > 0;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.count > 0)
                      Text(
                        '${item.count}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: c.accent,
                        ),
                      )
                    else
                      const SizedBox(height: 14),
                    const SizedBox(height: 4),
                    Container(
                      width: 20,
                      height: 52 * ratio,
                      decoration: BoxDecoration(
                        color: isHighlight ? c.accent : c.border.withAlpha(120),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.day,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            isHighlight ? FontWeight.w700 : FontWeight.w500,
                        color: isHighlight ? c.textPrimary : c.textMuted,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
