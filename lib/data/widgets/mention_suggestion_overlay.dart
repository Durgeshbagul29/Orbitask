import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../models/mention_user.dart';
import 'avatar.dart';

/// WhatsApp / Slack style floating mention popup displayed above composer or comment fields
class MentionSuggestionOverlay extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final List<MentionUser> members;
  final bool isLoading;
  final void Function(MentionUser user)? onMentionSelected;
  final double maxHeight;

  const MentionSuggestionOverlay({
    super.key,
    required this.controller,
    required this.members,
    this.focusNode,
    this.isLoading = false,
    this.onMentionSelected,
    this.maxHeight = 220,
  });

  /// Inserts '@' at current cursor position and requests focus (e.g., when clicking an @ icon button)
  static void triggerMention({
    required TextEditingController controller,
    FocusNode? focusNode,
  }) {
    final text = controller.text;
    final selection = controller.selection;
    int cursor = selection.baseOffset;
    if (cursor < 0 || cursor > text.length) {
      cursor = text.length;
    }

    final before = text.substring(0, cursor);
    final after = text.substring(cursor);
    // Add leading space if needed
    final needsSpace = before.isNotEmpty && !before.endsWith(' ') && !before.endsWith('\n');
    final insert = needsSpace ? ' @' : '@';
    final newText = '$before$insert$after';
    final newCursor = cursor + insert.length;

    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursor),
    );

    focusNode?.requestFocus();
  }

  @override
  State<MentionSuggestionOverlay> createState() =>
      _MentionSuggestionOverlayState();
}

class _MentionSuggestionOverlayState extends State<MentionSuggestionOverlay> {
  bool _isVisible = false;
  String _activeQuery = '';
  int _atIndex = -1;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleTextOrSelectionChange);
    _checkActiveMention();
  }

  @override
  void didUpdateWidget(covariant MentionSuggestionOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleTextOrSelectionChange);
      widget.controller.addListener(_handleTextOrSelectionChange);
      _checkActiveMention();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleTextOrSelectionChange);
    super.dispose();
  }

  void _handleTextOrSelectionChange() {
    _checkActiveMention();
  }

  void _checkActiveMention() {
    final text = widget.controller.text;
    final selection = widget.controller.selection;
    final cursor = selection.baseOffset;

    if (cursor <= 0 || cursor > text.length) {
      if (_isVisible) {
        setState(() {
          _isVisible = false;
          _activeQuery = '';
          _atIndex = -1;
        });
      }
      return;
    }

    final sub = text.substring(0, cursor);
    final lastAt = sub.lastIndexOf('@');

    if (lastAt == -1) {
      if (_isVisible) {
        setState(() {
          _isVisible = false;
          _activeQuery = '';
          _atIndex = -1;
        });
      }
      return;
    }

    // Must be preceded by start of line, space, or punctuation
    final prevChar = lastAt == 0 ? ' ' : sub[lastAt - 1];
    final isValidStart = RegExp(r'[\s\n\(\[\{\,\:\;\.\!\?]').hasMatch(prevChar);

    if (!isValidStart) {
      if (_isVisible) {
        setState(() {
          _isVisible = false;
          _activeQuery = '';
          _atIndex = -1;
        });
      }
      return;
    }

    final query = sub.substring(lastAt + 1);

    // If query contains spaces, newlines, or exceeds 30 characters, close popup
    if (query.contains(' ') || query.contains('\n') || query.length > 30) {
      if (_isVisible) {
        setState(() {
          _isVisible = false;
          _activeQuery = '';
          _atIndex = -1;
        });
      }
      return;
    }

    // Valid mention state!
    if (!_isVisible || _activeQuery != query || _atIndex != lastAt) {
      setState(() {
        _isVisible = true;
        _activeQuery = query;
        _atIndex = lastAt;
      });
    }
  }

  void _selectUser(MentionUser user) {
    final text = widget.controller.text;
    final selection = widget.controller.selection;
    int cursor = selection.baseOffset;
    if (cursor < 0 || cursor > text.length) cursor = text.length;

    final before = text.substring(0, _atIndex);
    final after = text.substring(cursor);
    final mentionInsert = '@${user.mentionHandle} ';
    final newText = '$before$mentionInsert$after';
    final newOffset = before.length + mentionInsert.length;

    widget.controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newOffset),
    );

    widget.focusNode?.requestFocus();
    widget.onMentionSelected?.call(user);

    setState(() {
      _isVisible = false;
      _activeQuery = '';
      _atIndex = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    final c = context.colors;
    final filtered = widget.members
        .where((m) => m.matches(_activeQuery))
        .toList();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      constraints: BoxConstraints(maxHeight: widget.maxHeight),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withValues(alpha: 0.9), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
          BoxShadow(
            color: c.accent.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: c.pageBg,
                border: Border(
                  bottom: BorderSide(
                    color: c.border.withValues(alpha: 0.7),
                    width: 0.8,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: c.accent.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '@',
                      style: TextStyle(
                        color: c.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Mention a member',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  if (widget.isLoading)
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: c.accent,
                      ),
                    )
                  else
                    Text(
                      '${filtered.length} member${filtered.length == 1 ? '' : 's'}',
                      style: TextStyle(
                        fontSize: 11,
                        color: c.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),

            // Members List or Empty State
            Flexible(
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 18),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_off_outlined,
                              size: 18, color: c.textMuted),
                          const SizedBox(width: 8),
                          Text(
                            widget.isLoading
                                ? 'Loading members...'
                                : 'No matching members found',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: c.textMuted,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        thickness: 0.5,
                        color: c.border.withValues(alpha: 0.5),
                        indent: 52,
                      ),
                      itemBuilder: (context, index) {
                        final member = filtered[index];
                        final roleDisplay = (member.title != null &&
                                member.title!.isNotEmpty)
                            ? member.title!
                            : member.role;

                        return InkWell(
                          onTap: () => _selectUser(member),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            child: Row(
                              children: [
                                UserAvatar(
                                  name: member.displayName,
                                  initials: member.computedInitials,
                                  avatarUrl: member.avatarUrl,
                                  avatarColor: member.avatarColor,
                                  size: 34,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              member.displayName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: c.textPrimary,
                                              ),
                                            ),
                                          ),
                                          if (member.username.isNotEmpty) ...[
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                '@${member.username}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: c.textMuted,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      if (roleDisplay.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          roleDisplay,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            color: c.accent,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.north_west_rounded,
                                  size: 14,
                                  color: c.textMuted.withValues(alpha: 0.6),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
