import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

class _Pill extends StatelessWidget {
  final String label;
  final Color color;

  const _Pill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String status;
  const StatusPill(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    return _Pill(label: status, color: statusColor(status));
  }
}

class PriorityPill extends StatelessWidget {
  final String priority;
  const PriorityPill(this.priority, {super.key});

  @override
  Widget build(BuildContext context) {
    return _Pill(label: priority, color: priorityColor(priority));
  }
}

class ProgressBarLine extends StatelessWidget {
  final int progress; // 0-100
  const ProgressBarLine(this.progress, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: progress / 100,
        minHeight: 6,
        backgroundColor: c.border,
        valueColor: AlwaysStoppedAnimation(c.accent),
      ),
    );
  }
}
