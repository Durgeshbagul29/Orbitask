import 'package:flutter/material.dart';
import '../../../theme.dart';
import '../models/message_model.dart';

/// Renders a quick-poll message card inside the chat bubble.
///
/// Displays:
/// - Poll icon + "Quick Poll" label
/// - The question
/// - All options with vote progress bars and counts
/// - Total vote summary footer
///
/// Tapping an option invokes [onVote] with the option index.
class PollMessageWidget extends StatelessWidget {
  final ProjectMessage message;
  final bool isMe;

  /// Called when the user taps a poll option.
  /// Receives the 0-based option index.
  final void Function(int optionIndex)? onVote;

  const PollMessageWidget({
    super.key,
    required this.message,
    required this.isMe,
    this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final poll = message.poll;
    final metadata = message.metadata;

    // Resolve question and options from either the legacy poll field
    // or the new metadata field (API response uses metadata).
    final String question = poll?.question.isNotEmpty == true
        ? poll!.question
        : (metadata?['question']?.toString() ?? message.body);

    final List<_PollOptionData> options = _resolveOptions(poll, metadata);
    final int totalVotes = _resolveTotalVotes(poll, options);
    final bool isClosed = poll?.isClosed ?? false;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Poll header pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: c.accent.withAlpha(22),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.poll_rounded, size: 13, color: c.accent),
                const SizedBox(width: 4),
                Text(
                  'Quick Poll',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: c.accent,
                    letterSpacing: 0.3,
                  ),
                ),
                if (isClosed) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: c.textMuted.withAlpha(25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'CLOSED',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: c.textMuted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Question
          Text(
            question,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isMe
                  ? (c.isDark ? Colors.white : const Color(0xFF064E3B))
                  : c.textPrimary,
              height: 1.3,
            ),
          ),

          const SizedBox(height: 10),

          // Options
          ...options.asMap().entries.map((entry) {
            final idx = entry.key;
            final opt = entry.value;
            return _PollOptionTile(
              option: opt,
              totalVotes: totalVotes,
              isClosed: isClosed,
              isMe: isMe,
              onTap: (isClosed || onVote == null)
                  ? null
                  : () => onVote!(idx),
              colors: c,
            );
          }),

          const SizedBox(height: 6),

          // Footer
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.how_to_vote_outlined, size: 12, color: c.textMuted),
              const SizedBox(width: 4),
              Text(
                '$totalVotes vote${totalVotes == 1 ? '' : 's'}${isClosed ? ' · Closed' : ''}',
                style: TextStyle(
                  fontSize: 11,
                  color: c.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Merges legacy `poll` field with the new API `metadata` field.
  List<_PollOptionData> _resolveOptions(
    MessagePoll? poll,
    Map<String, dynamic>? metadata,
  ) {
    // Prefer the fully parsed poll model when available
    if (poll != null && poll.options.isNotEmpty) {
      return poll.options
          .map((o) => _PollOptionData(
                text: o.title,
                votes: o.votesCount,
                votedByMe: o.votedByMe,
              ))
          .toList();
    }

    // Fall back to metadata.options (new API shape)
    final raw = metadata?['options'];
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().map((o) {
        final votes = o['votes'];
        final voteCount = votes is List
            ? votes.length
            : (votes is int
                ? votes
                : int.tryParse(votes?.toString() ?? '0') ?? 0);
        return _PollOptionData(
          text: o['text']?.toString() ?? o['option']?.toString() ?? '',
          votes: voteCount,
          votedByMe: false,
        );
      }).toList();
    }

    return [];
  }

  int _resolveTotalVotes(MessagePoll? poll, List<_PollOptionData> options) {
    if (poll != null && poll.totalVotes > 0) return poll.totalVotes;
    return options.fold<int>(0, (sum, o) => sum + o.votes);
  }
}

/// Internal data holder for a single poll option
class _PollOptionData {
  final String text;
  final int votes;
  final bool votedByMe;

  const _PollOptionData({
    required this.text,
    required this.votes,
    this.votedByMe = false,
  });
}

/// Single option row with animated progress bar
class _PollOptionTile extends StatelessWidget {
  final _PollOptionData option;
  final int totalVotes;
  final bool isClosed;
  final bool isMe;
  final VoidCallback? onTap;
  final AppColors colors;

  const _PollOptionTile({
    required this.option,
    required this.totalVotes,
    required this.isClosed,
    required this.isMe,
    required this.colors,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final double percent =
        totalVotes > 0 ? (option.votes / totalVotes).clamp(0.0, 1.0) : 0.0;
    final bool selected = option.votedByMe;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: selected
              ? c.accent.withAlpha(18)
              : (c.isDark
                  ? const Color(0xFF0F172A).withAlpha(120)
                  : Colors.black.withAlpha(6)),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected ? c.accent : c.border.withAlpha(120),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              // Progress bar fill
              if (percent > 0)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: percent,
                      child: Container(
                        decoration: BoxDecoration(
                          color: selected
                              ? c.accent.withAlpha(40)
                              : c.accent.withAlpha(15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),

              // Content
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(
                  children: [
                    // Vote indicator
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? c.accent : Colors.transparent,
                        border: Border.all(
                          color: selected ? c.accent : c.border,
                          width: 1.5,
                        ),
                      ),
                      child: selected
                          ? const Icon(Icons.check,
                              size: 10, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 10),

                    // Option text
                    Expanded(
                      child: Text(
                        option.text,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected
                              ? c.accent
                              : (isMe
                                  ? (c.isDark
                                      ? Colors.white
                                      : const Color(0xFF064E3B))
                                  : c.textPrimary),
                        ),
                      ),
                    ),

                    // Vote count + percentage
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${(percent * 100).toInt()}%',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: selected ? c.accent : c.textMuted,
                          ),
                        ),
                        Text(
                          '${option.votes}',
                          style: TextStyle(
                            fontSize: 10,
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
