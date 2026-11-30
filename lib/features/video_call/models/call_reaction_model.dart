/// Supported reaction option metadata and floating reaction overlay model.
class CallReactionOption {
  final String emoji;
  final String backendKey;
  final String label;

  const CallReactionOption({
    required this.emoji,
    required this.backendKey,
    required this.label,
  });

  static const List<CallReactionOption> defaults = [
    CallReactionOption(emoji: '👍', backendKey: 'thumbs_up', label: 'Thumbs Up'),
    CallReactionOption(emoji: '👏', backendKey: 'clap', label: 'Clap'),
    CallReactionOption(emoji: '❤️', backendKey: 'heart', label: 'Heart'),
    CallReactionOption(emoji: '😂', backendKey: 'laugh', label: 'Laugh'),
    CallReactionOption(emoji: '🎉', backendKey: 'celebrate', label: 'Celebrate'),
  ];

  static String emojiForKey(String key) {
    for (final item in defaults) {
      if (item.backendKey == key) return item.emoji;
    }
    return key;
  }
}

/// Floating emoji reaction event rendered over the video stage.
class FloatingReaction {
  final String id;
  final String emoji;
  final String senderName;
  final DateTime createdAt;

  const FloatingReaction({
    required this.id,
    required this.emoji,
    required this.senderName,
    required this.createdAt,
  });
}
