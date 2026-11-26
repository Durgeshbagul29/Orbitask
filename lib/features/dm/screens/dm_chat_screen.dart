import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/core/utils/app_toast.dart';
import 'package:sarachat/features/settings/screens/user_details_screen.dart';
import '../../../core/error/app_exception.dart';
import '../../chat/widgets/attachment_dialog.dart';
import '../../chat/widgets/create_poll_bottom_sheet.dart';
import '../../chat/widgets/delete_message_dialog.dart';
import '../../chat/widgets/edit_message_bar.dart';
import '../../chat/widgets/emoji_picker_dialog.dart';
import '../../chat/widgets/voice_recording_widget.dart';
import '../controllers/dm_chat_controller.dart';
import '../models/dm_conversation_model.dart';
import '../models/dm_message_model.dart';
import '../widgets/dm_message_bubble.dart';
import '../widgets/dm_shimmer_loader.dart';
import '../../../shared/models/mention_user.dart';
import '../../../shared/services/mention_service.dart';
import '../../../shared/widgets/mention_suggestion_overlay.dart';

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
  bool _isRecording = false;
  List<MentionUser> _mentionMembers = [];
  bool _isLoadingMentionMembers = false;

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
    _loadMentionMembers();
  }

  Future<void> _loadMentionMembers() async {
    setState(() => _isLoadingMentionMembers = true);
    try {
      final members = await MentionService().getDmMentionableUsers();
      if (mounted) {
        setState(() {
          _mentionMembers = members;
          _isLoadingMentionMembers = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingMentionMembers = false);
    }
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
    if (text.isEmpty) {
      AppToast.warning('Blank message cannot be sent');
      return;
    }

    _textController.clear();
    setState(() => _isComposing = false);
    final ok = await _controller.sendTextMessage(text);
    if (!ok && mounted) {
      _textController.text = text;
      setState(() => _isComposing = true);
    }
  }

  void _openEmojiDialog() {
    EmojiPickerDialog.show(
      context,
      onEmojiSelected: (emoji) {
        final text = _textController.text;
        final selection = _textController.selection;
        final newText = StringBuffer();

        if (selection.isValid &&
            selection.baseOffset >= 0 &&
            selection.extentOffset >= 0) {
          final start = selection.start;
          final end = selection.end;
          newText.write(text.substring(0, start));
          newText.write(emoji);
          newText.write(text.substring(end));
          _textController.text = newText.toString();
          _textController.selection = TextSelection.collapsed(
            offset: start + emoji.length,
          );
        } else {
          _textController.text = '$text$emoji';
          _textController.selection = TextSelection.collapsed(
            offset: _textController.text.length,
          );
        }
      },
    );
  }

  void _openAttachmentDialog() {
    _focusNode.unfocus();
    AttachmentDialog.show(
      context,
      onImage: _openImagePicker,
      onVideo: _openVideoPicker,
      onPoll: _openCreatePoll,
      onFile: _openFilePicker,
      onVoice: _openVoiceRecorder,
    );
  }

  /// Opens the video picker and uploads the selected video (.mp4) via the image attachment API.
  Future<void> _openVideoPicker() async {
    try {
      final res = await FilePicker.pickFiles(type: FileType.video);
      if (res.isEmpty) return;
      final file = res.first;
      if (file.path == null) {
        AppToast.error('Could not access video path');
        return;
      }

      // Show sending video progress overlay to prevent premature back navigation
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            content: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Color(0xFF00A884),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sending video...',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final success = await _controller.sendAttachment(
        file.path!,
        'image',
        body: file.name,
        mimeType: 'video/mp4',
      );

      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      if (!mounted) return;
      if (success) {
        AppToast.success('Video sent successfully');
      } else {
        AppToast.error(_controller.errorMessage ?? 'Failed to send video');
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).maybePop();
      }
      AppToast.error('Video picker error: $e');
    }
  }

  /// Opens the gallery/image picker and uploads the selected photo.
  Future<void> _openImagePicker() async {
    try {
      final res = await FilePicker.pickFiles(type: FileType.image);
      if (res.isEmpty) return;
      final file = res.first;
      if (file.path == null) {
        AppToast.error('Could not access image path');
        return;
      }

      AppToast.info('Uploading ${file.name}...');
      final success = await _controller.sendAttachment(
        file.path!,
        'image',
        body: file.name,
      );
      if (!mounted) return;
      if (success) {
        AppToast.success('Image sent successfully');
      } else {
        AppToast.error(_controller.errorMessage ?? 'Failed to send image');
      }
    } catch (e) {
      AppToast.error('Image picker error: $e');
    }
  }

  /// Opens the file picker and uploads the selected file.
  Future<void> _openFilePicker() async {
    try {
      final res = await FilePicker.pickFiles(type: FileType.any);
      if (res.isEmpty) return;
      final file = res.first;
      if (file.path == null) {
        AppToast.error('Could not access file path');
        return;
      }

      AppToast.info('Uploading ${file.name}...');
      final success = await _controller.sendAttachment(
        file.path!,
        'file',
        body: file.name,
      );
      if (!mounted) return;
      if (success) {
        AppToast.success('File sent successfully');
      } else {
        AppToast.error(_controller.errorMessage ?? 'Failed to send file');
      }
    } catch (e) {
      AppToast.error('File picker error: $e');
    }
  }

  /// Opens the Quick Poll creation sheet (matching Project Chat UI).
  void _openCreatePoll() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => CreatePollBottomSheet(
        onSend: (question, options) async {
          final success = await _controller.sendPoll(question, options);
          if (!success && mounted) {
            AppToast.error(_controller.errorMessage ?? 'Failed to send poll');
          }
        },
      ),
    );
  }

  /// Switches UI into voice-recording mode.
  void _openVoiceRecorder() {
    setState(() => _isRecording = true);
  }

  /// Called when the voice recording widget has a recorded file ready to send.
  Future<void> _handleVoiceReady(String filePath, String duration) async {
    setState(() => _isRecording = false);
    final success = await _controller.sendVoiceNote(filePath, duration);
    if (!success && mounted) {
      AppToast.error(_controller.errorMessage ?? 'Failed to send voice note');
    }
  }

  void _handleStartEdit(DmMessageModel message) {
    _controller.startEditing(message);
    _textController.text = message.body;
    _textController.selection = TextSelection.fromPosition(
      TextPosition(offset: message.body.length),
    );
    _focusNode.requestFocus();
  }

  void _handleCancelEdit() {
    _controller.cancelEditing();
    _textController.clear();
  }

  Future<void> _handleUpdateMessage() async {
    final editingMsg = _controller.editingMessage;
    if (editingMsg == null) return;

    final text = _textController.text.trim();
    if (text.isEmpty) {
      AppToast.error('Message cannot be empty');
      return;
    }

    if (text == editingMsg.body.trim()) {
      AppToast.info('Message content unchanged');
      _handleCancelEdit();
      return;
    }

    final success = await _controller.updateMessage(editingMsg.id, text);
    if (success) {
      _textController.clear();
      AppToast.success('Message updated');
    } else if (mounted) {
      AppToast.error(_controller.errorMessage ?? 'Failed to update message');
    }
  }

  Future<void> _handleReact(DmMessageModel message, String emoji) async {
    try {
      await _controller.reactMessage(message.id, emoji);
    } on AppException catch (e) {
      AppToast.error(e.message);
    } catch (e) {
      AppToast.error('Could not update reaction: $e');
    }
  }

  Future<void> _confirmDeleteMessage(int messageId) async {
    await DeleteMessageDialog.show(
      context,
      onConfirmDelete: () => _controller.deleteMessage(messageId),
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

              // Edit Message Banner (when editing an existing message)
              if (!_isSearching &&
                  _controller.isEditingMessage &&
                  _controller.editingMessage != null)
                EditMessageBar(
                  messageText: _controller.editingMessage!.body,
                  onCancel: _handleCancelEdit,
                ),

              // Mention Suggestion Popup (WhatsApp style)
              if (!_isSearching)
                MentionSuggestionOverlay(
                  controller: _textController,
                  focusNode: _focusNode,
                  members: _mentionMembers,
                  isLoading: _isLoadingMentionMembers,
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
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off_rounded, size: 40, color: c.textMuted),
                const SizedBox(height: 10),
                Text(
                  'No messages found for "${_controller.searchHistoryQuery}"',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: c.textMuted),
                ),
              ],
            ),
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
            onEdit: () => _handleStartEdit(msg),
            onReact: (emoji) => _handleReact(msg, emoji),
            onDelete: () => _confirmDeleteMessage(msg.id),
            onVotePoll: (optIndex) => _controller.votePoll(msg.id, optIndex),
          );
        },
      );
    }

    if (_controller.errorMessage != null && _controller.messages.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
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
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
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
          onEdit: () => _handleStartEdit(msg),
          onReact: (emoji) => _handleReact(msg, emoji),
          onDelete: () => _confirmDeleteMessage(msg.id),
          onVotePoll: (optIndex) => _controller.votePoll(msg.id, optIndex),
        );
      },
    );
  }

  Widget _buildInputBar(AppColors c) {
    if (_isRecording) {
      return VoiceRecordingWidget(
        onCancel: () => setState(() => _isRecording = false),
        onSend: _handleVoiceReady,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border.withValues(alpha: 0.6))),
      ),
      padding: EdgeInsets.fromLTRB(
        8,
        6,
        8,
        8 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // WhatsApp Style Text Input Box Capsule
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: c.pageBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: c.border.withValues(alpha: 0.7)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Emoji Picker Button
                  IconButton(
                    icon: Icon(
                      Icons.emoji_emotions_outlined,
                      color: c.textMuted,
                      size: 22,
                    ),
                    tooltip: 'Emoji',
                    onPressed: _openEmojiDialog,
                  ),

                  // Text Field
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      focusNode: _focusNode,
                      maxLines: 5,
                      minLines: 1,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      textCapitalization: TextCapitalization.sentences,
                      style: TextStyle(fontSize: 14.5, color: c.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle:
                            TextStyle(color: c.textMuted, fontSize: 14),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 10),
                        isDense: true,
                      ),
                    ),
                  ),

                  // Attachment Button
                  IconButton(
                    icon: Icon(
                      Icons.attach_file_rounded,
                      color: c.textMuted,
                      size: 22,
                    ),
                    tooltip: 'Share attachment',
                    onPressed: _openAttachmentDialog,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),

          // Action Button (Send when typing, Mic when empty, Checkmark when editing)
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _controller.isEditingMessage
                  ? const Color(0xFFF59E0B) // Amber for Edit Save
                  : c.accent,
              shape: BoxShape.circle,
            ),
            child: (_controller.isSending || _controller.isUpdatingMessage)
                ? const Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  )
                : IconButton(
                    icon: Icon(
                      _controller.isEditingMessage
                          ? Icons.check_rounded
                          : (_isComposing
                              ? Icons.send_rounded
                              : Icons.mic_rounded),
                      color: Colors.white,
                      size: 20,
                    ),
                    tooltip: _controller.isEditingMessage
                        ? 'Update message'
                        : (_isComposing
                            ? 'Send message'
                            : 'Record voice note'),
                    onPressed: _controller.isEditingMessage
                        ? _handleUpdateMessage
                        : (_isComposing
                            ? _handleSend
                            : _openVoiceRecorder),
                  ),
          ),
        ],
      ),
    );
  }
}
