import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/settings/screens/user_details_screen.dart';
import '../controllers/dm_chat_controller.dart';
import '../models/dm_conversation_model.dart';
import '../widgets/dm_message_bubble.dart';
import '../widgets/dm_shimmer_loader.dart';

/// Production-ready Direct Messages (DM) Chat Screen
/// Consumes all Direct Message APIs:
/// - GET {{baseUrl}}/dm/{{userId}}?limit=40 (Chat History)
/// - POST {{baseUrl}}/dm/{{userId}} (Send Text, File, Voice, Poll)
/// - POST {{baseUrl}}/dm/messages/{{messageId}}/poll-vote (Vote on Poll)
/// - POST {{baseUrl}}/dm/{{userId}}/read (Mark Messages as Read)
/// - GET {{baseUrl}}/dm/{{userId}}/search?q={{query}} (Search History)
/// - DELETE {{baseUrl}}/dm/message/{{messageId}} (Delete Message)
class DmChatScreen extends StatefulWidget {
  final dynamic userId;
  final DmUser? initialPartner;

  const DmChatScreen({
    super.key,
    required this.userId,
    this.initialPartner,
  });

  @override
  State<DmChatScreen> createState() => _DmChatScreenState();
}

class _DmChatScreenState extends State<DmChatScreen> {
  late final DmChatController _controller;
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isComposing = false;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _controller = DmChatController(
      partnerId: widget.userId,
      initialPartner: widget.initialPartner,
    );
    _controller.fetchHistory();
    _controller.startPolling();
    _textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.stopPolling();
    _controller.dispose();
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final composing = _textController.text.trim().isNotEmpty;
    if (composing != _isComposing) {
      setState(() => _isComposing = composing);
    }
  }

  Color _parseHexColor(String? hexString, Color fallback) {
    if (hexString == null || hexString.isEmpty) return fallback;
    var hex = hexString.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    try {
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return fallback;
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase().trim()) {
      case 'available':
      case 'online':
        return const Color(0xFF10B981);
      case 'busy':
      case 'dnd':
      case 'in_meeting':
        return const Color(0xFFEF4444);
      case 'away':
      case 'idle':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF9CA3AF);
    }
  }

  Future<void> _handleSend() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();
    final ok = await _controller.sendTextMessage(text);
    if (!ok && mounted) {
      _textController.text = text;
    }
  }

  Future<void> _pickAndSendFile(String type) async {
    try {
      final res = await FilePicker.pickFiles(
        type: type == 'image' ? FileType.image : FileType.any,
      );
      if (res.isEmpty) return;
      final file = res.first;
      if (file.path == null) return;

      AppToast.info('Uploading ${file.name}...');
      await _controller.sendAttachment(
        file.path!,
        type,
        body: file.name,
      );
    } catch (e) {
      AppToast.error('Failed to pick file: $e');
    }
  }

  void _showAttachmentOptions() {
    final c = context.colors;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: c.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Share Attachment',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildAttachOption(
                    icon: Icons.image_rounded,
                    color: const Color(0xFF3B82F6),
                    label: 'Photo',
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      _pickAndSendFile('image');
                    },
                  ),
                  _buildAttachOption(
                    icon: Icons.insert_drive_file_rounded,
                    color: const Color(0xFF10B981),
                    label: 'Document',
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      _pickAndSendFile('file');
                    },
                  ),
                  _buildAttachOption(
                    icon: Icons.poll_rounded,
                    color: const Color(0xFF8B5CF6),
                    label: 'Quick Poll',
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      _showCreatePollDialog();
                    },
                  ),
                  _buildAttachOption(
                    icon: Icons.mic_rounded,
                    color: const Color(0xFFF59E0B),
                    label: 'Voice Note',
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      _controller.sendTextMessage('🎤 Voice audio note');
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttachOption({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  void _showCreatePollDialog() {
    final qCtrl = TextEditingController();
    final opt1Ctrl = TextEditingController();
    final opt2Ctrl = TextEditingController();
    final c = context.colors;

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.poll_rounded,
                  color: Color(0xFF8B5CF6), size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Send Quick Poll',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: qCtrl,
                decoration: const InputDecoration(
                    labelText: 'Question / Topic',
                    hintText: 'e.g. Lunch today?'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: opt1Ctrl,
                decoration: const InputDecoration(
                    labelText: 'Option 1', hintText: 'e.g. Italian 🍕'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: opt2Ctrl,
                decoration: const InputDecoration(
                    labelText: 'Option 2', hintText: 'e.g. Mexican 🌮'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final q = qCtrl.text.trim();
              final o1 = opt1Ctrl.text.trim();
              final o2 = opt2Ctrl.text.trim();
              if (q.isNotEmpty && o1.isNotEmpty && o2.isNotEmpty) {
                Navigator.pop(dialogCtx);
                _controller.sendPoll(q, [o1, o2]);
              } else {
                AppToast.error('Please enter question and both options');
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: c.accent, foregroundColor: Colors.white),
            child: const Text('Send Poll'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteMessage(int messageId) {
    final c = context.colors;

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: c.dangerSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  Icon(Icons.delete_outline_rounded, color: c.danger, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              'Delete Message?',
              style: TextStyle(
                color: c.textPrimary,
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to permanently delete this direct message? This action cannot be undone.',
          style: TextStyle(color: c.textMuted, fontSize: 13, height: 1.4),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text('Cancel',
                style:
                    TextStyle(color: c.textMuted, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              _controller.deleteMessage(messageId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: c.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _openPartnerProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserDetailsScreen(userId: widget.userId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final partner = _controller.partner ?? widget.initialPartner;
        final partnerName = partner?.name ?? 'Chat';
        final partnerStatus = partner?.status ?? 'offline';
        final statusColor = _getStatusColor(partnerStatus);
        final avatarColor = _parseHexColor(partner?.avatarColor, c.accent);
        final initials = partner?.initials ?? 'U';

        return Scaffold(
          backgroundColor: c.pageBg,
          appBar: AppBar(
            backgroundColor: c.surface,
            elevation: 0.5,
            leadingWidth: 40,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: c.textPrimary,
                size: 18,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            titleSpacing: 4,
            title: _isSearching
                ? TextField(
                    controller: _searchController,
                    autofocus: true,
                    style: TextStyle(color: c.textPrimary, fontSize: 14.5),
                    decoration: InputDecoration(
                      hintText: 'Search in conversation...',
                      hintStyle: TextStyle(color: c.textMuted, fontSize: 13.5),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    onChanged: (val) => _controller.searchHistory(val),
                  )
                : InkWell(
                    onTap: _openPartnerProfile,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 2),
                      child: Row(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: avatarColor,
                                  shape: BoxShape.circle,
                                ),
                                child: ClipOval(
                                  child: partner?.avatarUrl != null &&
                                          partner!.avatarUrl!.isNotEmpty
                                      ? Image.network(
                                          partner.avatarUrl!,
                                          width: 38,
                                          height: 38,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Center(
                                            child: Text(
                                              initials,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        )
                                      : Center(
                                          child: Text(
                                            initials,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                              Positioned(
                                right: -1,
                                bottom: -1,
                                child: Container(
                                  width: 11,
                                  height: 11,
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    shape: BoxShape.circle,
                                    border:
                                        Border.all(color: c.surface, width: 2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  partnerName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Sora',
                                    color: c.textPrimary,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      partnerStatus.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: statusColor,
                                      ),
                                    ),
                                    if (partner?.title != null &&
                                        partner!.title!.isNotEmpty) ...[
                                      Text(' • ',
                                          style: TextStyle(
                                              color: c.textMuted,
                                              fontSize: 10)),
                                      Flexible(
                                        child: Text(
                                          partner.title!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                              fontSize: 11, color: c.textMuted),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            actions: [
              IconButton(
                icon: Icon(
                  _isSearching ? Icons.close_rounded : Icons.search_rounded,
                  color: c.textPrimary,
                  size: 21,
                ),
                tooltip: _isSearching ? 'Close search' : 'Search chat history',
                onPressed: () {
                  setState(() {
                    _isSearching = !_isSearching;
                    if (!_isSearching) {
                      _searchController.clear();
                      _controller.clearHistorySearch();
                    }
                  });
                },
              ),
              if (!_isSearching) ...[
                IconButton(
                  icon: Icon(Icons.info_outline_rounded,
                      color: c.textMuted, size: 21),
                  tooltip: 'Profile Info',
                  onPressed: _openPartnerProfile,
                ),
                IconButton(
                  icon:
                      Icon(Icons.refresh_rounded, color: c.textMuted, size: 21),
                  tooltip: 'Refresh chat',
                  onPressed: () => _controller.fetchHistory(isRefresh: true),
                ),
              ],
            ],
          ),
          body: Column(
            children: [
              // In-Chat Search Query Header
              if (_isSearching && _controller.searchHistoryQuery.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: c.accentSoft.withValues(alpha: 0.5),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, size: 16, color: c.accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _controller.isSearchingHistory
                              ? 'Searching...'
                              : 'Found ${_controller.searchResults.length} matching message${_controller.searchResults.length == 1 ? '' : 's'}',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: c.accent),
                        ),
                      ),
                    ],
                  ),
                ),

              // Message list area
              Expanded(
                child: _buildMessagesArea(c, partnerName),
              ),

              // Bottom Chat Input Bar (hidden during active search)
              if (!_isSearching) _buildInputBar(c),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessagesArea(AppColors c, String partnerName) {
    if (_controller.isLoading) {
      return const DmShimmerLoader(itemCount: 12, isChat: true);
    }

    // When searching history
    if (_isSearching && _controller.searchHistoryQuery.isNotEmpty) {
      if (_controller.isSearchingHistory) {
        return const Center(child: CircularProgressIndicator());
      }
      if (_controller.searchResults.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off_rounded, size: 40, color: c.textMuted),
              const SizedBox(height: 10),
              Text(
                'No messages found for "${_controller.searchHistoryQuery}"',
                style: TextStyle(fontSize: 14, color: c.textMuted),
              ),
            ],
          ),
        );
      }
      return ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: _controller.searchResults.length,
        itemBuilder: (context, index) {
          final msg = _controller.searchResults[index];
          final isMe = msg.senderId == _controller.currentUserId;

          return DmMessageBubble(
            message: msg,
            isMe: isMe,
            onDelete: () => _confirmDeleteMessage(msg.id),
            onVotePoll: (optIndex) => _controller.votePoll(msg.id, optIndex),
          );
        },
      );
    }

    if (_controller.errorMessage != null && _controller.messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded, size: 48, color: c.danger),
              const SizedBox(height: 12),
              Text(
                'Failed to load messages',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                  fontFamily: 'Sora',
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _controller.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _controller.fetchHistory(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: c.accent, foregroundColor: Colors.white),
              ),
            ],
          ),
        ),
      );
    }

    if (_controller.messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.forum_outlined, color: c.accent, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                'No messages yet',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Sora',
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Start a conversation with $partnerName',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _controller.scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: _controller.messages.length,
      itemBuilder: (context, index) {
        final msg = _controller.messages[index];
        final isMe = msg.senderId == _controller.currentUserId;

        return DmMessageBubble(
          message: msg,
          isMe: isMe,
          onDelete: () => _confirmDeleteMessage(msg.id),
          onVotePoll: (optIndex) => _controller.votePoll(msg.id, optIndex),
        );
      },
    );
  }

  Widget _buildInputBar(AppColors c) {
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border.withValues(alpha: 0.6))),
      ),
      padding: EdgeInsets.fromLTRB(
        10,
        8,
        10,
        8 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Attachment Button (+)
          IconButton(
            icon: Icon(Icons.add_circle_outline_rounded,
                color: c.accent, size: 26),
            tooltip: 'Add attachment',
            onPressed: _showAttachmentOptions,
          ),

          // Text Field
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: c.pageBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.border.withValues(alpha: 0.7)),
              ),
              child: TextField(
                controller: _textController,
                focusNode: _focusNode,
                maxLines: 5,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(fontSize: 14, color: c.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(color: c.textMuted, fontSize: 13.5),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
          ),

          // Send / Mic Button
          IconButton(
            icon: Icon(
              _isComposing ? Icons.send_rounded : Icons.mic_rounded,
              color: c.accent,
              size: 24,
            ),
            tooltip: _isComposing ? 'Send message' : 'Voice message',
            onPressed: _isComposing ? _handleSend : _showAttachmentOptions,
          ),
        ],
      ),
    );
  }
}
