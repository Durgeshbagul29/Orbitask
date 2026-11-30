import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../../../project/models/project_model.dart';
import '../../../controllers/calendar_controller.dart';
import '../../../models/calendar_event_model.dart';

/// Professional Modal Dialog for Creating or Editing Calendar Events.
class CreateEditEventDialog extends StatefulWidget {
  final CalendarController controller;
  final CalendarEventModel? initialEvent;
  final DateTime? defaultDate;

  const CreateEditEventDialog({
    super.key,
    required this.controller,
    this.initialEvent,
    this.defaultDate,
  });

  /// Displays the modal sheet and returns true if saved successfully.
  static Future<bool?> show(
    BuildContext context, {
    required CalendarController controller,
    CalendarEventModel? initialEvent,
    DateTime? defaultDate,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateEditEventDialog(
        controller: controller,
        initialEvent: initialEvent,
        defaultDate: defaultDate,
      ),
    );
  }

  @override
  State<CreateEditEventDialog> createState() => _CreateEditEventDialogState();
}

class _CreateEditEventDialogState extends State<CreateEditEventDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late DateTime _selectedDate;
  TimeOfDay? _selectedTime;
  String _selectedType = 'meeting';
  String _selectedPriority = 'normal';
  dynamic _selectedProjectId;

  bool _isSaving = false;
  String? _errorMessage;

  bool get isEdit => widget.initialEvent != null;

  static const List<Map<String, dynamic>> _typeOptions = [
    {'key': 'meeting', 'label': 'Meeting', 'icon': Icons.videocam_rounded},
    {
      'key': 'task',
      'label': 'Task',
      'icon': Icons.check_circle_outline_rounded
    },
    {'key': 'release', 'label': 'Release', 'icon': Icons.rocket_launch_rounded},
    {'key': 'milestone', 'label': 'Milestone', 'icon': Icons.flag_rounded},
    {'key': 'other', 'label': 'Other', 'icon': Icons.event_rounded},
  ];

  static const List<Map<String, dynamic>> _priorityOptions = [
    {'key': 'low', 'label': 'Low', 'color': Color(0xFF3B82F6)},
    {'key': 'normal', 'label': 'Normal', 'color': Color(0xFF10B981)},
    {'key': 'medium', 'label': 'Medium', 'color': Color(0xFFEAB308)},
    {'key': 'high', 'label': 'High', 'color': Color(0xFFF97316)},
    {'key': 'urgent', 'label': 'Urgent', 'color': Color(0xFFEF4444)},
  ];

  @override
  void initState() {
    super.initState();
    final ev = widget.initialEvent;

    _titleController = TextEditingController(text: ev?.title ?? '');
    _descriptionController = TextEditingController(text: ev?.notes ?? '');

    if (ev != null) {
      _selectedDate = ev.date;
      _selectedType = ev.type;
      _selectedPriority = ev.priority;
      _selectedProjectId = ev.project?.id;

      if (ev.eventTime != null && ev.eventTime!.isNotEmpty) {
        _selectedTime = _parseTimeOfDay(ev.eventTime!);
      }
    } else {
      _selectedDate = widget.defaultDate ?? widget.controller.selectedDate;

      // Pre-select project if active filter is not 'all'
      final activeProjId = widget.controller.selectedProjectId;
      if (activeProjId != null &&
          activeProjId.toString().toLowerCase() != 'all') {
        _selectedProjectId = activeProjId;
      } else if (widget.controller.projects.isNotEmpty) {
        _selectedProjectId = widget.controller.projects.first.id;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  TimeOfDay? _parseTimeOfDay(String raw) {
    try {
      if (raw.contains(':') && !raw.contains('T')) {
        final parts = raw.split(':');
        return TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1].split(' ').first),
        );
      }
      final dt = DateTime.parse(raw).toLocal();
      return TimeOfDay(hour: dt.hour, minute: dt.minute);
    } catch (_) {
      return null;
    }
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  String _formatTime(TimeOfDay t) {
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final min = t.minute.toString().padLeft(2, '0');
    return '$hour:$min $period';
  }

  String _dateToApiString(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  String? _timeToApiString(TimeOfDay? t) {
    if (t == null) return null;
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Color _parseProjectColor(String hex) {
    try {
      final clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) {
        return Color(int.parse('0xFF$clean'));
      }
      return const Color(0xFF209D77);
    } catch (_) {
      return const Color(0xFF209D77);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedProjectId == null ||
        _selectedProjectId.toString().toLowerCase() == 'all') {
      setState(() => _errorMessage = 'Please select a project for this event.');
      AppToast.warning('Please select a project');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final dateStr = _dateToApiString(_selectedDate);
    final timeStr = _timeToApiString(_selectedTime);

    try {
      if (isEdit) {
        await widget.controller.updateEvent(
          widget.initialEvent!.id,
          title: title,
          description: description,
          eventDate: dateStr,
          eventTime: timeStr,
          type: _selectedType,
          projectId: _selectedProjectId,
          priority: _selectedPriority,
        );
        AppToast.success('Event updated successfully');
      } else {
        await widget.controller.createEvent(
          title: title,
          description: description,
          eventDate: dateStr,
          eventTime: timeStr,
          type: _selectedType,
          projectId: _selectedProjectId,
          priority: _selectedPriority,
        );
        AppToast.success('Event created successfully');
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          final raw =
              e.toString().replaceFirst(RegExp(r'^[A-Za-z]+Exception:\s*'), '');
          _errorMessage =
              raw.isEmpty ? 'Failed to save event. Please check inputs.' : raw;
        });
        AppToast.error(_errorMessage!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final projects = widget.controller.projects;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 44,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: c.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Header
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: c.accent.withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isEdit
                            ? Icons.edit_calendar_rounded
                            : Icons.add_circle_outline_rounded,
                        color: c.accent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEdit
                                ? 'Edit Calendar Event'
                                : 'Create Calendar Event',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isEdit
                                ? 'Update event schedule and details'
                                : 'Schedule a meeting, milestone, or task deadline',
                            style: TextStyle(fontSize: 12, color: c.textMuted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(false),
                      icon: Icon(Icons.close_rounded, color: c.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Divider(height: 1, color: c.border.withAlpha(80)),
                const SizedBox(height: 18),

                // 1. Title Field
                Text(
                  'Event Title *',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  enabled: !_isSaving,
                  style: TextStyle(color: c.textPrimary, fontSize: 14.5),
                  decoration: InputDecoration(
                    hintText: 'e.g. Sprint Planning Session',
                    hintStyle: TextStyle(color: c.textMuted, fontSize: 13.5),
                    filled: true,
                    fillColor: c.pageBg,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.accent, width: 1.5),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter an event title';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // 2. Project Selection
                Text(
                  'Project *',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary),
                ),
                const SizedBox(height: 8),
                _buildProjectDropdown(c, projects),

                const SizedBox(height: 16),

                // 3. Date & Time Row
                Row(
                  children: [
                    // Date Picker
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date *',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: _isSaving ? null : _pickDate,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                              decoration: BoxDecoration(
                                color: c.pageBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: c.border),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today_rounded,
                                      size: 17, color: c.accent),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _formatDate(_selectedDate),
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Time Picker
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Time (Optional)',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: _isSaving ? null : _pickTime,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                              decoration: BoxDecoration(
                                color: c.pageBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: c.border),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.access_time_rounded,
                                      size: 17, color: c.textMuted),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _selectedTime != null
                                          ? _formatTime(_selectedTime!)
                                          : 'No time set',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: _selectedTime != null
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: _selectedTime != null
                                            ? c.textPrimary
                                            : c.textMuted,
                                      ),
                                    ),
                                  ),
                                  if (_selectedTime != null)
                                    InkWell(
                                      onTap: () =>
                                          setState(() => _selectedTime = null),
                                      child: Icon(Icons.close_rounded,
                                          size: 16, color: c.textMuted),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // 4. Event Type Selector
                Text(
                  'Event Type',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary),
                ),
                const SizedBox(height: 8),
                _buildTypeChips(c),

                const SizedBox(height: 16),

                // 5. Priority Selector
                Text(
                  'Priority',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary),
                ),
                const SizedBox(height: 8),
                _buildPriorityChips(c),

                const SizedBox(height: 16),

                // 6. Description / Notes Field
                Text(
                  'Notes / Description',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  enabled: !_isSaving,
                  maxLines: 3,
                  style: TextStyle(color: c.textPrimary, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText:
                        'Add agenda, meeting link, or additional details...',
                    hintStyle: TextStyle(color: c.textMuted, fontSize: 13),
                    filled: true,
                    fillColor: c.pageBg,
                    contentPadding: const EdgeInsets.all(12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.accent, width: 1.5),
                    ),
                  ),
                ),

                // Error message
                if (_errorMessage != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withAlpha(18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.withAlpha(60)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded,
                            color: Colors.redAccent, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: c.textPrimary,
                          side: BorderSide(color: c.border),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _handleSubmit,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Icon(
                                isEdit
                                    ? Icons.check_rounded
                                    : Icons.add_rounded,
                                size: 20),
                        label: Text(
                          _isSaving
                              ? (isEdit ? 'Updating...' : 'Creating...')
                              : (isEdit ? 'Save Changes' : 'Create Event'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.accent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProjectDropdown(AppColors c, List<ProjectModel> projects) {
    if (projects.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.pageBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.border),
        ),
        child: Text('Loading projects...',
            style: TextStyle(color: c.textMuted, fontSize: 13)),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: c.pageBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<dynamic>(
          value: _selectedProjectId,
          isExpanded: true,
          dropdownColor: c.surface,
          borderRadius: BorderRadius.circular(12),
          icon:
              Icon(Icons.arrow_drop_down_rounded, color: c.textMuted, size: 28),
          hint: Text('Select Project',
              style: TextStyle(color: c.textMuted, fontSize: 13.5)),
          items: projects.map((p) {
            return DropdownMenuItem<dynamic>(
              value: p.id,
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _parseProjectColor(p.colorHex),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: _isSaving
              ? null
              : (val) {
                  setState(() {
                    _selectedProjectId = val;
                    _errorMessage = null;
                  });
                },
        ),
      ),
    );
  }

  Widget _buildTypeChips(AppColors c) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _typeOptions.map((opt) {
          final isSelected = _selectedType == opt['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    opt['icon'] as IconData,
                    size: 15,
                    color: isSelected ? Colors.white : c.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(opt['label'] as String),
                ],
              ),
              selected: isSelected,
              selectedColor: c.accent,
              backgroundColor: c.pageBg,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : c.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 12,
              ),
              side: BorderSide(
                color: isSelected ? c.accent : c.border,
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              onSelected: _isSaving
                  ? null
                  : (selected) {
                      if (selected) {
                        setState(() => _selectedType = opt['key'] as String);
                      }
                    },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPriorityChips(AppColors c) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _priorityOptions.map((opt) {
          final isSelected = _selectedPriority == opt['key'];
          final chipColor = opt['color'] as Color;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : chipColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(opt['label'] as String),
                ],
              ),
              selected: isSelected,
              selectedColor: chipColor,
              backgroundColor: c.pageBg,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : c.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 12,
              ),
              side: BorderSide(
                color: isSelected ? chipColor : c.border,
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              onSelected: _isSaving
                  ? null
                  : (selected) {
                      if (selected) {
                        setState(
                            () => _selectedPriority = opt['key'] as String);
                      }
                    },
            ),
          );
        }).toList(),
      ),
    );
  }
}
