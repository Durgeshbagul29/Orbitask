import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../../models/message_model.dart';

/// Modal dialog for converting a chat message into a project task.
///
/// Collects:
/// - Task Title (required, pre-filled from message body)
/// - Priority (low, medium, high)
/// - Deadline (optional, formatted as YYYY-MM-DD)
class ConvertToTaskDialog extends StatefulWidget {
  final ProjectMessage message;
  final Future<bool> Function({
    required String title,
    required String priority,
    String? deadline,
  }) onConvert;

  const ConvertToTaskDialog({
    super.key,
    required this.message,
    required this.onConvert,
  });

  /// Static helper to display the conversion dialog.
  static Future<bool?> show(
    BuildContext context, {
    required ProjectMessage message,
    required Future<bool> Function({
      required String title,
      required String priority,
      String? deadline,
    }) onConvert,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ConvertToTaskDialog(
        message: message,
        onConvert: onConvert,
      ),
    );
  }

  @override
  State<ConvertToTaskDialog> createState() => _ConvertToTaskDialogState();
}

class _ConvertToTaskDialogState extends State<ConvertToTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  String _selectedPriority = 'medium';
  DateTime? _selectedDeadline;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    String initialTitle = widget.message.body.trim();
    if (initialTitle.isEmpty || widget.message.isDeleted) {
      if (widget.message.attachment != null) {
        initialTitle = 'Review ${widget.message.attachment!.name}';
      } else {
        initialTitle = 'Task from message #${widget.message.id}';
      }
    }
    // Limit pre-filled title to 100 chars for clean UX
    if (initialTitle.length > 100) {
      initialTitle = '${initialTitle.substring(0, 97)}...';
    }
    _titleController = TextEditingController(text: initialTitle);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final initialDate = _selectedDeadline ?? now.add(const Duration(days: 3));

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(now) ? now : initialDate,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        final c = context.colors;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: c.accentStrong,
                  onPrimary: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() => _selectedDeadline = picked);
    }
  }

  String? get _formattedDeadlineApi {
    if (_selectedDeadline == null) return null;
    final y = _selectedDeadline!.year.toString().padLeft(4, '0');
    final m = _selectedDeadline!.month.toString().padLeft(2, '0');
    final d = _selectedDeadline!.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String get _formattedDeadlineDisplay {
    if (_selectedDeadline == null) return 'No deadline set';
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
    return '${_selectedDeadline!.day} ${months[_selectedDeadline!.month - 1]} ${_selectedDeadline!.year}';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final success = await widget.onConvert(
        title: _titleController.text.trim(),
        priority: _selectedPriority,
        deadline: _formattedDeadlineApi,
      );

      if (success && mounted) {
        Navigator.of(context).pop(true);
        AppToast.success('Message converted to task');
      }
    } catch (e) {
      if (mounted) {
        AppToast.error(e.toString().replaceAll('Exception:', '').trim());
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Dialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.add_task_rounded,
                        color: Color(0xFF10B981),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Convert to Task',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                              letterSpacing: -0.2,
                            ),
                          ),
                          Text(
                            'Create a task from message #${widget.message.id}',
                            style: TextStyle(fontSize: 12, color: c.textMuted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded,
                          color: c.textMuted, size: 20),
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(false),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Original Message Quote Box
                if (widget.message.body.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: c.pageBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border(
                        left: BorderSide(color: c.accentStrong, width: 3),
                      ),
                    ),
                    child: Text(
                      widget.message.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: c.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // 1. Task Title Field
                Text(
                  'Task Title *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _titleController,
                  enabled: !_isSubmitting,
                  style: TextStyle(fontSize: 14, color: c.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Enter task title',
                    hintStyle: TextStyle(
                        color: c.textMuted.withValues(alpha: 0.6),
                        fontSize: 13.5),
                    filled: true,
                    fillColor: c.pageBg,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          BorderSide(color: c.border.withValues(alpha: 0.6)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          BorderSide(color: c.border.withValues(alpha: 0.6)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.accentStrong, width: 1.5),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please provide a task title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // 2. Priority Selection
                Text(
                  'Priority',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildPriorityChip(
                        'low', 'Low', const Color(0xFF3B82F6), c),
                    const SizedBox(width: 8),
                    _buildPriorityChip(
                        'medium', 'Medium', const Color(0xFFF59E0B), c),
                    const SizedBox(width: 8),
                    _buildPriorityChip(
                        'high', 'High', const Color(0xFFEF4444), c),
                  ],
                ),
                const SizedBox(height: 16),

                // 3. Deadline Picker
                Text(
                  'Deadline (Optional)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _isSubmitting ? null : _pickDeadline,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: c.pageBg,
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: c.border.withValues(alpha: 0.6)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 16,
                          color: _selectedDeadline != null
                              ? c.accentStrong
                              : c.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _formattedDeadlineDisplay,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: _selectedDeadline != null
                                  ? c.textPrimary
                                  : c.textMuted,
                              fontWeight: _selectedDeadline != null
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (_selectedDeadline != null && !_isSubmitting)
                          IconButton(
                            icon: Icon(Icons.close_rounded,
                                size: 16, color: c.textMuted),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () =>
                                setState(() => _selectedDeadline = null),
                            tooltip: 'Clear deadline',
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Action Buttons Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(false),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                            color: c.textMuted, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.accentStrong,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Convert to Task',
                              style: TextStyle(
                                  fontSize: 13.5, fontWeight: FontWeight.w600),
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

  Widget _buildPriorityChip(
      String key, String label, Color color, AppColors c) {
    final isSelected = _selectedPriority == key;

    return Expanded(
      child: InkWell(
        onTap: _isSubmitting
            ? null
            : () => setState(() => _selectedPriority = key),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.15) : c.pageBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? color : c.border.withValues(alpha: 0.6),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? color : c.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
