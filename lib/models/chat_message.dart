class ChatMessage {
  final String id;
  final String projectId;
  final String senderId;
  final String text;
  final String time;
  final bool pinned;
  final String? attachmentName; // file chip
  final String? attachmentSize;
  final bool hasImage;
  final Map<String, int> reactions; // emoji -> count
  bool reactedByMe;

  ChatMessage({
    required this.id,
    required this.projectId,
    required this.senderId,
    required this.text,
    required this.time,
    this.pinned = false,
    this.attachmentName,
    this.attachmentSize,
    this.hasImage = false,
    Map<String, int>? reactions,
    this.reactedByMe = false,
  }) : reactions = reactions ?? {};
}
