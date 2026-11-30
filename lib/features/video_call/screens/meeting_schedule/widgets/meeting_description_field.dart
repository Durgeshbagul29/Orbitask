import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Meeting description input field for MeetingScheduleScreen.
class MeetingDescriptionField extends StatelessWidget {
  final TextEditingController controller;

  const MeetingDescriptionField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextFormField(
      controller: controller,
      maxLines: 3,
      style: TextStyle(color: c.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        labelText: 'Description (Optional)',
        hintText: 'Agenda, milestones, or topics to discuss...',
        alignLabelWithHint: true,
        filled: true,
        fillColor: c.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.accent, width: 1.5),
        ),
      ),
    );
  }
}
