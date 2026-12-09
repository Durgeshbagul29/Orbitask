import 'package:flutter/material.dart';

/// Parses a hex color string (e.g. `#RRGGBB` or `#AARRGGBB`), returning [fallback] if invalid.
Color parseDashboardHexColor(String hex, Color fallback) {
  try {
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      return Color(int.parse('FF$clean', radix: 16));
    } else if (clean.length == 8) {
      return Color(int.parse(clean, radix: 16));
    }
  } catch (_) {}
  return fallback;
}

/// Formats an ISO date string into `M/D`, returning the raw string on parse failure.
String formatDashboardDate(String? dateStr) {
  if (dateStr == null || dateStr.isEmpty) return '';
  try {
    final dt = DateTime.parse(dateStr);
    return '${dt.month}/${dt.day}';
  } catch (_) {
    return dateStr;
  }
}

/// Formats an ISO timestamp into a relative time string (`Xm ago`, `Xh ago`, `Xd ago`, or `M/D`).
String formatDashboardRelativeTime(String? dateStr) {
  if (dateStr == null || dateStr.isEmpty) return '';
  try {
    final dt = DateTime.parse(dateStr);
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.month}/${dt.day}';
  } catch (_) {
    return dateStr;
  }
}
