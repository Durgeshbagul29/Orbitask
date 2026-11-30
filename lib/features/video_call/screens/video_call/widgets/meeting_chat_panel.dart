import 'package:flutter/material.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/data/widgets/avatar.dart';

import '../../../controllers/video_call_controller.dart';

/// In-call chat bottom sheet panel with message list, auto-scroll, loading/empty/error states.
class MeetingChatPanel extends StatefulWidget {
  final VideoCallController controller;

  const MeetingChatPanel({super.key, required this.controller});

  static void show(BuildContext context, VideoCallController controller) {
    final c = context.colors;
    controller.fetchMessages();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.65,
          child: MeetingChatPanel(controller: controller),
        ),
      ),
    );
  }

  @override
  State<MeetingChatPanel> createState() => _MeetingChatPanelState();
}

class _MeetingChatPanelState extends State<MeetingChatPanel> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onUpdate);
    _lastCount = widget.controller.messages.length;
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _onUpdate() {
    if (!mounted) return;
    setState(() {});
    if (widget.controller.messages.length != _lastCount) {
      _lastCount = widget.controller.messages.length;
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onUpdate);
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _textController.text.trim();
    if (body.isEmpty) return;
    _textController.clear();
    try {
      await widget.controller.sendChatMessage(body);
    } catch (e) {
      AppToast.error('Failed to send message: $e');
    }
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour == 0
        ? 12
        : (local.hour > 12 ? local.hour - 12 : local.hour);
    final m = local.minute.toString().padLeft(2, '0');
    final amPm = local.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $amPm';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ctrl = widget.controller;
    final myId = SessionManager.instance.userId;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: c.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
            child: Row(
              children: [
                Text(
                  'In-Call Messages',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: c.textMuted),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: c.border.withValues(alpha: 0.6)),
          Expanded(
            child: ctrl.isLoadingMessages && ctrl.messages.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ctrl.messagesError != null && ctrl.messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(ctrl.messagesError!,
                                style: TextStyle(color: c.textMuted)),
                            TextButton(
                              onPressed: ctrl.fetchMessages,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : ctrl.messages.isEmpty
                        ? Center(
                            child: Text(
                              'No messages yet. Say hello!',
                              style:
                                  TextStyle(color: c.textMuted, fontSize: 13.5),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(14),
                            itemCount: ctrl.messages.length,
                            itemBuilder: (_, i) {
                              final msg = ctrl.messages[i];
                              final isMe = msg.userId == myId;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    UserAvatar(
                                      name: msg.senderName,
                                      avatarUrl: msg.senderAvatarUrl,
                                      avatarColor: msg.senderAvatarColor,
                                      size: 32,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                isMe ? 'You' : msg.senderName,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: c.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                _formatTime(msg.createdAt),
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: c.textMuted,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            msg.body,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              color: c.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 10, 12),
            decoration: BoxDecoration(
              color: c.pageBg,
              border: Border(
                top: BorderSide(color: c.border.withValues(alpha: 0.6)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    style: TextStyle(color: c.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Send a message to everyone...',
                      hintStyle: TextStyle(color: c.textMuted, fontSize: 13.5),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: ctrl.isSendingMessage ? null : _send,
                  icon: Icon(Icons.send_rounded, color: c.accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
