import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../controllers/calendar_controller.dart';
import '../../../models/calendar_event_model.dart';

/// Professional Month Grid Calendar Widget with event dots and date selection.
class MonthCalendarWidget extends StatelessWidget {
  final CalendarController controller;
  final VoidCallback? onAddEvent;

  const MonthCalendarWidget({
    super.key,
    required this.controller,
    this.onAddEvent,
  });

  static const List<String> _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final selectedMonth = controller.selectedMonth;
    final selectedDate = controller.selectedDate;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final monthName = _monthNames[selectedMonth.month - 1];
    final year = selectedMonth.year;

    // Calculate grid dates
    final firstDayOfMonth =
        DateTime(selectedMonth.year, selectedMonth.month, 1);
    final daysInMonth =
        DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;

    // Monday is 1, Sunday is 7 in Dart DateTime
    final startWeekday = firstDayOfMonth.weekday; // 1 = Mon ... 7 = Sun
    final daysBefore = startWeekday - 1;

    final daysInPrevMonth =
        DateTime(selectedMonth.year, selectedMonth.month, 0).day;

    final List<DateTime> gridDates = [];

    // 1. Previous month trailing days
    for (int i = daysBefore - 1; i >= 0; i--) {
      gridDates.add(DateTime(
          selectedMonth.year, selectedMonth.month - 1, daysInPrevMonth - i));
    }

    // 2. Current month days
    for (int i = 1; i <= daysInMonth; i++) {
      gridDates.add(DateTime(selectedMonth.year, selectedMonth.month, i));
    }

    // 3. Next month leading days (to complete 5 or 6 weeks)
    final totalCells = (gridDates.length / 7).ceil() * 7;
    final daysAfter = totalCells - gridDates.length;
    for (int i = 1; i <= daysAfter; i++) {
      gridDates.add(DateTime(selectedMonth.year, selectedMonth.month + 1, i));
    }

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withAlpha(80)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        children: [
          // 1. Header: Navigation & Today button
          Row(
            children: [
              // Month Year Title
              Text(
                '$monthName $year',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              if (controller.isMonthLoading) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: c.accent),
                ),
              ],
              const Spacer(),

              // "Today" button
              InkWell(
                onTap: controller.goToToday,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.pageBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.border),
                  ),
                  child: Text(
                    'Today',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Prev Month Button
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded, size: 22),
                tooltip: 'Previous month',
                splashRadius: 18,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: controller.previousMonth,
              ),

              // Next Month Button
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded, size: 22),
                tooltip: 'Next month',
                splashRadius: 18,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: controller.nextMonth,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 2. Weekday Names
          Row(
            children: _weekdays.map((w) {
              return Expanded(
                child: Center(
                  child: Text(
                    w,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.textMuted,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 8),
          Divider(height: 1, color: c.border.withAlpha(60)),
          const SizedBox(height: 8),

          // 3. Dates Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: gridDates.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.05,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemBuilder: (ctx, i) {
              final date = gridDates[i];
              final isCurrentMonth = date.month == selectedMonth.month;
              final isSelected = date.year == selectedDate.year &&
                  date.month == selectedDate.month &&
                  date.day == selectedDate.day;
              final isToday = date.year == today.year &&
                  date.month == today.month &&
                  date.day == today.day;

              final events = controller.eventsOn(date);

              return _buildDayCell(
                c,
                date: date,
                isCurrentMonth: isCurrentMonth,
                isSelected: isSelected,
                isToday: isToday,
                events: events,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(
    AppColors c, {
    required DateTime date,
    required bool isCurrentMonth,
    required bool isSelected,
    required bool isToday,
    required List<CalendarEventModel> events,
  }) {
    Color textColor;
    if (isSelected) {
      textColor = Colors.white;
    } else if (isToday) {
      textColor = c.accent;
    } else if (isCurrentMonth) {
      textColor = c.textPrimary;
    } else {
      textColor = c.textMuted.withAlpha(90);
    }

    return InkWell(
      onTap: () => controller.selectDate(date),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: isSelected ? c.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: isToday && !isSelected
              ? Border.all(color: c.accent, width: 1.5)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight:
                    isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                color: textColor,
              ),
            ),
            const SizedBox(height: 3),

            // Event dots container
            if (events.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: events.take(3).map((e) {
                  final dotColor = isSelected ? Colors.white : e.typeColor;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1.2),
                    width: 4.5,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  );
                }).toList(),
              )
            else
              const SizedBox(height: 4.5),
          ],
        ),
      ),
    );
  }
}
