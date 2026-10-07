import 'package:flutter/material.dart';
import '../../../core/storage/session_manager.dart';
import '../models/dm_message_model.dart';

/// Dedicated Interactive Poll Message Card Widget
class DmPollMessage extends StatelessWidget {
  final DmMessageModel message;
  final bool isMe;
  final void Function(int optionIndex)? onVote;

  const DmPollMessage({
    super.key,
    required this.message,
    required this.isMe,
    this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    final poll = message.pollData;
    if (poll == null) {
      return Text(
        message.body,
        style: TextStyle(color: isMe ? Colors.white : Colors.black87),
      );
    }

    final currentUserId = SessionManager.instance.currentUser?.id ?? 0;
    final totalVotes = poll.totalVotes;

    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isMe
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.poll_rounded,
                  size: 18, color: Color(0xFF10B981)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  poll.question,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isMe ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Options List
          ...poll.options.map((opt) {
            final hasVoted = opt.hasVoted(currentUserId);
            final voteCount = opt.votes.length;
            final percentage = totalVotes > 0 ? (voteCount / totalVotes) : 0.0;

            return GestureDetector(
              onTap: onVote != null ? () => onVote!(opt.index) : null,
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color:
                      isMe ? Colors.white.withValues(alpha: 0.1) : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: hasVoted
                        ? const Color(0xFF10B981)
                        : (isMe ? Colors.white24 : Colors.grey.shade300),
                    width: hasVoted ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (hasVoted) ...[
                          const Icon(Icons.check_circle_rounded,
                              size: 14, color: Color(0xFF10B981)),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            opt.text,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight:
                                  hasVoted ? FontWeight.w700 : FontWeight.w500,
                              color: isMe ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                        Text(
                          '$voteCount',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isMe ? Colors.white70 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: percentage,
                        minHeight: 4,
                        backgroundColor:
                            isMe ? Colors.white24 : Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation(
                          hasVoted
                              ? const Color(0xFF10B981)
                              : (isMe
                                  ? Colors.white70
                                  : const Color(0xFF209D77)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$totalVotes vote${totalVotes == 1 ? '' : 's'}',
                style: TextStyle(
                  fontSize: 11,
                  color: isMe ? Colors.white60 : Colors.black45,
                ),
              ),
              Text(
                'Tap to vote',
                style: TextStyle(
                  fontSize: 10.5,
                  fontStyle: FontStyle.italic,
                  color: isMe ? Colors.white60 : Colors.black45,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
