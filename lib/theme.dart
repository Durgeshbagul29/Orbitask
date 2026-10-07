import 'package:flutter/material.dart';

export 'core/theme/theme_colors.dart';
export 'core/theme/app_theme.dart';

/// Deterministic avatar color from a name, per the 8-color palette.
const List<Color> avatarPalette = [
  Color(0xFF6D5BD0),
  Color(0xFF209D77),
  Color(0xFFE08A2E),
  Color(0xFF3A7BD5),
  Color(0xFFD8434B),
  Color(0xFF8A4FD1),
  Color(0xFF1F9AA0),
  Color(0xFFC0568A),
];

Color colorForName(String name) {
  final hash = name.codeUnits.fold<int>(0, (a, b) => a + b);
  return avatarPalette[hash % avatarPalette.length];
}

Color statusColor(String status) {
  switch (status.toLowerCase().replaceAll(' ', '_')) {
    case 'to_do':
    case 'todo':
      return const Color(0xFF64748B);
    case 'in_progress':
    case 'active':
      return const Color(0xFF3A7BD5);
    case 'review':
      return const Color(0xFF8B5CF6);
    case 'testing':
      return const Color(0xFF06B6D4);
    case 'completed':
      return const Color(0xFF209D77);
    case 'blocked':
      return const Color(0xFFEF4444);
    case 'planning':
      return const Color(0xFF9C97B3);
    case 'delayed':
      return const Color(0xFFD8434B);
    case 'on_hold':
      return const Color(0xFFE08A2E);
    default:
      return const Color(0xFF9C97B3);
  }
}

Color priorityColor(String priority) {
  switch (priority.toLowerCase().trim()) {
    case 'low':
      return const Color(0xFF3A7BD5);
    case 'medium':
      return const Color(0xFFE08A2E);
    case 'high':
      return const Color(0xFFD8434B);
    case 'urgent':
    case 'critical':
      return const Color(0xFF9A1F27);
    default:
      return const Color(0xFF9C97B3);
  }
}
