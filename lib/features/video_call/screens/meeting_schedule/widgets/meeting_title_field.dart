import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Meeting title input field for MeetingScheduleScreen.
class MeetingTitleField extends StatelessWidget {
  final TextEditingController controller;

  const MeetingTitleField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextFormField(
      controller: controller,
      textInputAction: TextInputAction.next,
      style: TextStyle(color: c.textPrimary, fontSize: 15),
      decoration: InputDecoration(
        labelText: 'Meeting Title',
        hintText: 'e.g. Architecture Review',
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
      validator: (val) {
        if (val == null || val.trim().isEmpty) {
          return 'Please enter a meeting title.';
        }
        if (val.trim().length < 3) {
          return 'Title must be at least 3 characters.';
        }
        return null;
      },
    );
  }
}
