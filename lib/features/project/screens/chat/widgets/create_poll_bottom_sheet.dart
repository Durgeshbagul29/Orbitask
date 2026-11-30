import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';

/// Bottom sheet for creating a Quick Poll before sending.
///
/// Exposes [onSend] callback with the question and options list.
/// Handles validation, add/remove options, and loading state.
class CreatePollBottomSheet extends StatefulWidget {
  /// Called when the user taps Send Poll.
  /// Receives the question and the list of trimmed option strings.
  final Future<void> Function(String question, List<String> options) onSend;

  const CreatePollBottomSheet({
    super.key,
    required this.onSend,
  });

  @override
  State<CreatePollBottomSheet> createState() => _CreatePollBottomSheetState();
}

class _CreatePollBottomSheetState extends State<CreatePollBottomSheet>
    with SingleTickerProviderStateMixin {
  final TextEditingController _questionCtrl = TextEditingController();
  final List<TextEditingController> _optionCtrls = [
    TextEditingController(),
    TextEditingController(),
  ];

  bool _isSending = false;
  String? _errorMsg;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _questionCtrl.dispose();
    for (final c in _optionCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    if (_optionCtrls.length >= 8) return; // max 8 options
    setState(() {
      _optionCtrls.add(TextEditingController());
      _errorMsg = null;
    });
  }

  void _removeOption(int index) {
    if (_optionCtrls.length <= 2) return; // minimum 2
    setState(() {
      _optionCtrls[index].dispose();
      _optionCtrls.removeAt(index);
      _errorMsg = null;
    });
  }

  String? _validate() {
    final question = _questionCtrl.text.trim();
    if (question.isEmpty) return 'Please enter a poll question.';

    final options = _optionCtrls.map((c) => c.text.trim()).toList();
    final nonEmpty = options.where((o) => o.isNotEmpty).toList();
    if (nonEmpty.length < 2) return 'Please provide at least 2 options.';

    // Check for empty in-between options
    for (int i = 0; i < options.length; i++) {
      if (options[i].isEmpty) return 'Option ${i + 1} is empty.';
    }

    // Duplicate check (case-insensitive)
    final lower = options.map((o) => o.toLowerCase()).toList();
    final unique = lower.toSet();
    if (unique.length < lower.length) return 'Options must be unique.';

    return null;
  }

  Future<void> _handleSend() async {
    final error = _validate();
    if (error != null) {
      setState(() => _errorMsg = error);
      return;
    }

    final question = _questionCtrl.text.trim();
    final options = _optionCtrls.map((c) => c.text.trim()).toList();

    setState(() {
      _isSending = true;
      _errorMsg = null;
    });

    try {
      await widget.onSend(question, options);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSending = false;
          _errorMsg = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return FadeTransition(
      opacity: _fadeAnim,
      child: Container(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomPadding),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(30),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: c.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: c.accent.withAlpha(22),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.poll_rounded, color: c.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create Quick Poll',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'Collect instant team opinions',
                      style: TextStyle(
                        fontSize: 12,
                        color: c.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: c.textMuted),
                  tooltip: 'Cancel',
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Error banner
            if (_errorMsg != null) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: c.dangerSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.danger.withAlpha(60)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        size: 16, color: c.danger),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMsg!,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: c.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Question field
            _SectionLabel(label: 'QUESTION', colors: c),
            const SizedBox(height: 6),
            TextField(
              controller: _questionCtrl,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              minLines: 1,
              style: TextStyle(fontSize: 14.5, color: c.textPrimary),
              decoration: InputDecoration(
                hintText: 'What do you want to ask your team?',
                hintStyle: TextStyle(color: c.textFaint, fontSize: 13.5),
                prefixIcon:
                    Icon(Icons.help_outline_rounded, color: c.accent, size: 20),
              ),
              onChanged: (_) {
                if (_errorMsg != null) setState(() => _errorMsg = null);
              },
            ),

            const SizedBox(height: 18),

            // Options label + count
            Row(
              children: [
                _SectionLabel(label: 'OPTIONS', colors: c),
                const Spacer(),
                Text(
                  '${_optionCtrls.length}/8',
                  style: TextStyle(
                    fontSize: 11,
                    color: c.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Options list (scrollable)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.35,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ...List.generate(_optionCtrls.length, (i) {
                      return _PollOptionField(
                        index: i,
                        controller: _optionCtrls[i],
                        canRemove: _optionCtrls.length > 2,
                        onRemove: () => _removeOption(i),
                        colors: c,
                        onChanged: (_) {
                          if (_errorMsg != null) {
                            setState(() => _errorMsg = null);
                          }
                        },
                      );
                    }),

                    // Add option button
                    if (_optionCtrls.length < 8) ...[
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: _addOption,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            color: c.accent.withAlpha(10),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: c.accent.withAlpha(60),
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_circle_outline_rounded,
                                  size: 17, color: c.accent),
                              const SizedBox(width: 6),
                              Text(
                                'Add Option',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: c.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Footer actions
            Row(
              children: [
                // Cancel
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _isSending ? null : () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      side: BorderSide(color: c.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: c.textMuted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Send Poll
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _isSending ? null : _handleSend,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      backgroundColor: c.accent,
                      disabledBackgroundColor: c.accent.withAlpha(120),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: _isSending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded,
                            size: 17, color: Colors.white),
                    label: Text(
                      _isSending ? 'Sending...' : 'Send Poll',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Section label used above question/options fields
class _SectionLabel extends StatelessWidget {
  final String label;
  final AppColors colors;

  const _SectionLabel({required this.label, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        color: colors.textMuted,
        letterSpacing: 1.1,
      ),
    );
  }
}

/// Single editable option row
class _PollOptionField extends StatelessWidget {
  final int index;
  final TextEditingController controller;
  final bool canRemove;
  final VoidCallback onRemove;
  final AppColors colors;
  final void Function(String)? onChanged;

  const _PollOptionField({
    required this.index,
    required this.controller,
    required this.canRemove,
    required this.onRemove,
    required this.colors,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          // Index badge
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.accent.withAlpha(18),
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: c.accent,
              ),
            ),
          ),
          const SizedBox(width: 10),

          Expanded(
            child: TextField(
              controller: controller,
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(fontSize: 14, color: c.textPrimary),
              decoration: InputDecoration(
                hintText: 'Option ${index + 1}',
                hintStyle: TextStyle(color: c.textFaint, fontSize: 13.5),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              onChanged: onChanged,
            ),
          ),

          // Remove button
          if (canRemove) ...[
            const SizedBox(width: 6),
            InkWell(
              onTap: onRemove,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(Icons.remove_circle_outline_rounded,
                    size: 20, color: c.danger),
              ),
            ),
          ] else ...[
            const SizedBox(width: 32), // keep layout balanced
          ],
        ],
      ),
    );
  }
}
