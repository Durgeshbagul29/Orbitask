import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import 'calendar_event_option.dart';
import 'meeting_description_field.dart';
import 'meeting_duration_selector.dart';
import 'meeting_title_field.dart';
import 'schedule_date_picker.dart';
import 'schedule_time_picker.dart';

/// Form coordinating all meeting scheduling inputs and validation.
class MeetingScheduleForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final int durationMinutes;
  final bool createCalendarEvent;
  final bool isSubmitting;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final ValueChanged<int> onDurationChanged;
  final ValueChanged<bool> onCalendarOptionChanged;
  final VoidCallback onSubmit;

  const MeetingScheduleForm({
    super.key,
    required this.formKey,
    required this.titleController,
    required this.descriptionController,
    required this.selectedDate,
    required this.selectedTime,
    required this.durationMinutes,
    required this.createCalendarEvent,
    required this.isSubmitting,
    required this.onDateChanged,
    required this.onTimeChanged,
    required this.onDurationChanged,
    required this.onCalendarOptionChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MeetingTitleField(controller: titleController),
          const SizedBox(height: 16),
          MeetingDescriptionField(controller: descriptionController),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ScheduleDatePicker(
                  selectedDate: selectedDate,
                  onDateSelected: onDateChanged,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ScheduleTimePicker(
                  selectedTime: selectedTime,
                  onTimeSelected: onTimeChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          MeetingDurationSelector(
            durationMinutes: durationMinutes,
            onChanged: onDurationChanged,
          ),
          const SizedBox(height: 18),
          CalendarEventOption(
            value: createCalendarEvent,
            onChanged: onCalendarOptionChanged,
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: isSubmitting ? null : onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.event_available_rounded, size: 20),
              label: Text(
                isSubmitting ? 'Scheduling...' : 'Schedule Meeting',
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
