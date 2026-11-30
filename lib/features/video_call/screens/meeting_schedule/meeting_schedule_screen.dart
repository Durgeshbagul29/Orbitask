import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';

import '../../controllers/meeting_controller.dart';
import 'widgets/meeting_schedule_form.dart';

/// Screen to schedule a future project video meeting.
class MeetingScheduleScreen extends StatefulWidget {
  final dynamic projectId;
  final String projectName;
  final MeetingController? controller;

  const MeetingScheduleScreen({
    super.key,
    required this.projectId,
    required this.projectName,
    this.controller,
  });

  @override
  State<MeetingScheduleScreen> createState() => _MeetingScheduleScreenState();
}

class _MeetingScheduleScreenState extends State<MeetingScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  late final MeetingController _controller;
  late final bool _ownsController;

  DateTime _selectedDate = DateTime.now().add(const Duration(hours: 1));
  TimeOfDay _selectedTime = TimeOfDay.fromDateTime(
    DateTime.now().add(const Duration(hours: 1)),
  );
  int _durationMinutes = 45;
  bool _createCalendarEvent = true;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? MeetingController(projectId: widget.projectId);
    _controller.addListener(_onUpdate);
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onUpdate);
    if (_ownsController) _controller.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _formatScheduledAt(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $h:$min:00';
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final combined = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    if (combined.isBefore(DateTime.now().subtract(const Duration(minutes: 1)))) {
      AppToast.warning('Please select a future date and time.');
      return;
    }

    try {
      await _controller.scheduleMeeting(
        title: _titleController.text,
        scheduledAt: _formatScheduledAt(combined),
        durationMinutes: _durationMinutes,
        description: _descriptionController.text,
        createCalendarEvent: _createCalendarEvent,
      );
      if (!mounted) return;
      AppToast.success('Meeting scheduled successfully.');
      Navigator.pop(context, true);
    } catch (e) {
      AppToast.error(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        backgroundColor: c.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: c.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Schedule Meeting',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            Text(
              widget.projectName,
              style: TextStyle(fontSize: 12, color: c.textMuted),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: MeetingScheduleForm(
            formKey: _formKey,
            titleController: _titleController,
            descriptionController: _descriptionController,
            selectedDate: _selectedDate,
            selectedTime: _selectedTime,
            durationMinutes: _durationMinutes,
            createCalendarEvent: _createCalendarEvent,
            isSubmitting: _controller.isSubmitting,
            onDateChanged: (d) => setState(() => _selectedDate = d),
            onTimeChanged: (t) => setState(() => _selectedTime = t),
            onDurationChanged: (m) => setState(() => _durationMinutes = m),
            onCalendarOptionChanged: (v) =>
                setState(() => _createCalendarEvent = v),
            onSubmit: _submit,
          ),
        ),
      ),
    );
  }
}
