import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:projectchat/core/theme/app_theme.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/storage/session_manager.dart';
import '../../../../core/utils/app_toast.dart';
import '../../../../data/models/mention_user.dart';
import '../../../../data/services/mention_service.dart';
import '../../../../data/widgets/mention_suggestion_overlay.dart';
import '../../../../data/widgets/mention_text.dart';
import '../../../../data/widgets/shimmer_loading.dart';
import '../../models/project.dart';
import '../project_details/project_details_screen.dart';
import '../../../video_call/screens/shared/widgets/quick_start_meeting_sheet.dart';
import '../../controllers/chat_controller.dart';
import '../../models/message_model.dart';
import 'widgets/attachment_dialog.dart';
import 'widgets/convert_to_task_dialog.dart';
import 'widgets/create_poll_bottom_sheet.dart';
import 'widgets/delete_message_dialog.dart';
import 'widgets/document_message_widget.dart';
import 'widgets/edit_message_bar.dart';
import 'widgets/emoji_picker_dialog.dart';
import 'widgets/image_message_widget.dart';
import 'widgets/message_context_menu.dart';
import 'widgets/poll_message_widget.dart';
import 'widgets/video_message_widget.dart';
import 'widgets/voice_message_widget.dart';
import 'widgets/voice_recording_widget.dart';

/// Production-grade WhatsApp-style Project Chat Screen powered by live messages API
class ChatScreen extends StatefulWidget {
  final Project? initialProject;
  final dynamic projectId;
  final String? projectName;

  const ChatScreen({
    super.key,
    this.initialProject,
    this.projectId,
    this.projectName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late dynamic _projectId;
  late String _projectName;
  late ChatController _controller;
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  bool _isComposing = false;
  bool _isRecording = false;
  List<MentionUser> _mentionMembers = [];
  bool _isLoadingMentionMembers = false;

  @override
  void initState() {
    super.initState();
    _projectId = widget.projectId ?? widget.initialProject?.id ?? 1;
    _projectName =
        widget.projectName ?? widget.initialProject?.name ?? 'Project Chat';

    _controller = ChatController(projectId: _projectId);
    _controller.addListener(_onControllerUpdate);
    _controller.fetchInitialMessages();
    _controller.connectRealtime();

    _scrollController.addListener(_onScroll);
    _textController.addListener(_onTextChanged);
    _loadMentionMembers();
  }

  Future<void> _loadMentionMembers() async {
    setState(() => _isLoadingMentionMembers = true);
    try {
      final members =
          await MentionService().getProjectMentionableUsers(_projectId);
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
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onTextChanged() {
    final text = _textController.text;
    _controller.onTextChanged(text);
    final composing = text.trim().isNotEmpty;
    if (composing != _isComposing) {
      setState(() {
        _isComposing = composing;
      });
    }
  }

  void _onScroll() {
    // When scrolling towards the top of the chat (end of reverse list), trigger older messages pagination
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _controller.loadOlderMessages();
    }
  }

  /// Opens popup dialog with emojis and inserts selected emoji into text field.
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

  void _handleSendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      AppToast.warning('Blank message cannot be sent');
      return;
    }

    _textController.clear();
    final success = await _controller.sendMessage(text);
    if (!success) {
      AppToast.error(_controller.errorMessage ?? 'Failed to send message');
    } else if (_scrollController.hasClients) {
      // Scroll to newest message at bottom
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  /// Opens the WhatsApp-style floating attachment menu.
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

  /// Opens the video picker and uploads the selected video (.mp4).
  Future<void> _openVideoPicker() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.video,
      );
      if (files.isEmpty) return;
      final file = files.first;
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

      final success = await _controller.sendFileAttachment(
        file.path!,
        mimeType: file.extension != null
            ? _mimeFromExtension(file.extension!)
            : 'video/mp4',
        body: file.name,
        type: 'file',
      );

      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      if (!mounted) return;
      if (success) {
        AppToast.success('Video sent successfully');
        if (_scrollController.hasClients) {
          _scrollController.animateTo(0.0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut);
        }
      } else {
        AppToast.error(_controller.errorMessage ?? 'Failed to send video');
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).maybePop();
      }
      AppToast.error('Video picker error: ${e.toString()}');
    }
  }

  /// Opens the gallery/image picker and uploads the selected photo(s).
  Future<void> _openImagePicker() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.image,
      );
      if (files.isEmpty) return;

      final validPaths = files.map((f) => f.path).whereType<String>().toList();
      if (validPaths.isEmpty) {
        AppToast.error('Could not access selected image path(s)');
        return;
      }

      // Show sending image(s) progress overlay to prevent premature back navigation (same as video upload)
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
                        Text(
                          validPaths.length > 1
                              ? 'Sending ${validPaths.length} images...'
                              : 'Sending image...',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          validPaths.length > 1
                              ? files.map((f) => f.name).take(2).join(', ') +
                                  (files.length > 2 ? '...' : '')
                              : files.first.name,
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

      final success = await _controller.sendMultipleImages(validPaths);

      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      if (!mounted) return;
      if (success) {
        AppToast.success(validPaths.length > 1
            ? '${validPaths.length} images sent successfully'
            : 'Image sent successfully');
        if (_scrollController.hasClients) {
          _scrollController.animateTo(0.0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut);
        }
      } else {
        AppToast.error(_controller.errorMessage ?? 'Failed to send image');
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).maybePop();
      }
      AppToast.error('Image picker error: ${e.toString()}');
    }
  }

  /// Opens the Quick Poll creation sheet.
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
          } else if (success && _scrollController.hasClients) {
            _scrollController.animateTo(0.0,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut);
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
    } else if (success && _scrollController.hasClients) {
      _scrollController.animateTo(0.0,
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  /// Opens the file picker and uploads the selected file.
  Future<void> _openFilePicker() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.any,
      );
      if (files.isEmpty) return;
      final file = files.first;
      if (file.path == null) {
        AppToast.error('Could not access file path');
        return;
      }

      // Show sending file progress overlay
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
                          'Sending file...',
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

      final success = await _controller.sendFileAttachment(
        file.path!,
        mimeType:
            file.extension != null ? _mimeFromExtension(file.extension!) : null,
      );

      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      if (!mounted) return;
      if (success) {
        AppToast.success('File sent successfully');
        if (_scrollController.hasClients) {
          _scrollController.animateTo(0.0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut);
        }
      } else {
        AppToast.error(_controller.errorMessage ?? 'Failed to send file');
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).maybePop();
      }
      AppToast.error('File picker error: ${e.toString()}');
    }
  }

  String? _mimeFromExtension(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'doc':
      case 'docx':
        return 'application/msword';
      case 'xls':
      case 'xlsx':
        return 'application/vnd.ms-excel';
      case 'ppt':
      case 'pptx':
        return 'application/vnd.ms-powerpoint';
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'gif':
        return 'image/gif';
      case 'mp4':
        return 'video/mp4';
      case 'zip':
        return 'application/zip';
      case 'rar':
        return 'application/x-rar-compressed';
      default:
        return null;
    }
  }

  void _openProjectDetails() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProjectDetailsScreen(
          project: widget.initialProject,
          projectId: _projectId,
          projectName: _projectName,
        ),
      ),
    );
  }

  void _showMessageOptions(ProjectMessage message) {
    if (message.isDeleted) return;

    final currentUserId = SessionManager.instance.userId ??
        SessionManager.instance.currentUser?.id;
    final currentRole = SessionManager.instance.role.toLowerCase().trim();
    final bool isMyMessage = currentUserId != null &&
        (message.userId == currentUserId || message.user.id == currentUserId);
    final bool isAdminOrManager =
        currentRole == 'admin' || currentRole == 'manager';

    MessageContextMenu.show(
      context,
      message: message,
      onReact: (emoji) => _handleReact(message, emoji),
      onReply: () {
        _controller.setReplyingTo(message);
        _focusNode.requestFocus();
      },
      onConvertToTask: (isMyMessage && isAdminOrManager)
          ? () => _handleConvertToTask(message)
          : null,
      onEdit: () => _handleStartEdit(message),
      onDelete: () => _handleConfirmDelete(message),
      onTogglePin: () => _controller.togglePinMessage(message.id),
    );
  }

  Future<void> _handleReact(ProjectMessage message, String emoji) async {
    try {
      await _controller.reactMessage(message.id, emoji);
    } on AppException catch (e) {
      AppToast.error(e.message);
    } catch (e) {
      AppToast.error('Could not update reaction: $e');
    }
  }

  Future<void> _handleConvertToTask(ProjectMessage message) async {
    await ConvertToTaskDialog.show(
      context,
      message: message,
      onConvert: ({
        required String title,
        required String priority,
        String? deadline,
      }) async {
        return await _controller.convertMessageToTask(
          message.id,
          title: title,
          priority: priority,
          deadline: deadline,
        );
      },
    );
  }

  void _handleStartEdit(ProjectMessage message) {
    _controller.startEditingMessage(message);
    _textController.text = message.body;
    _textController.selection = TextSelection.fromPosition(
      TextPosition(offset: message.body.length),
    );
    _focusNode.requestFocus();
  }

  void _handleCancelEdit() {
    _controller.cancelEditingMessage();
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

  Future<void> _handleConfirmDelete(ProjectMessage message) async {
    final confirmed = await DeleteMessageDialog.show(
      context,
      onConfirmDelete: () => _controller.deleteMessage(message.id),
    );

    if (confirmed == true) {
      AppToast.success('Message deleted');
    } else if (confirmed == false &&
        _controller.errorMessage != null &&
        mounted) {
      AppToast.error(_controller.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final currentUserId = SessionManager.instance.currentUser?.id;
    final messages = _controller.messages;
    final pinned = _controller.pinnedMessages;

    return Scaffold(
      backgroundColor:
          c.isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
      appBar: AppBar(
        titleSpacing: 0,
        title: InkWell(
          onTap: _openProjectDetails,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: c.accent,
                  child: Text(
                    _projectName.isNotEmpty
                        ? _projectName.substring(0, 1).toUpperCase()
                        : 'P',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _projectName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        _controller.someoneTyping
                            ? '${_controller.typingUsers.join(', ')} is typing...'
                            : _controller.onlineCount > 0
                                ? '${_controller.onlineCount} online · live updates'
                                : 'Project Channel · live updates',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: _controller.someoneTyping
                              ? c.accent
                              : (_controller.onlineCount > 0
                                  ? const Color(0xFF10B981)
                                  : c.textMuted),
                          fontWeight: _controller.someoneTyping ||
                                  _controller.onlineCount > 0
                              ? FontWeight.w600
                              : FontWeight.w500,
                          fontStyle: _controller.someoneTyping
                              ? FontStyle.italic
                              : FontStyle.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Tooltip(
              message: 'Start video meeting',
              child: InkWell(
                onTap: () => QuickStartMeetingSheet.show(
                  context,
                  projectId: _projectId,
                  projectName: _projectName,
                ),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: c.accentSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.video_call_rounded,
                    color: c.accentStrong,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            tooltip: 'Project details',
            onPressed: _openProjectDetails,
          ),
        ],
      ),
      body: Column(
        children: [
          // Pinned Message Banner
          if (pinned.isNotEmpty) _buildPinnedBanner(c, pinned.first),

          // Message Stream Area
          Expanded(
            child: _buildMessagesArea(c, messages, currentUserId),
          ),

          // Typing indicator banner
          if (_controller.someoneTyping) _buildTypingIndicator(c),

          // Edit message preview bar OR Replying to preview bar
          if (_controller.isEditingMessage)
            EditMessageBar(
              message: _controller.editingMessage!,
              onCancel: _handleCancelEdit,
            )
          else if (_controller.replyingTo != null)
            _buildReplyingBanner(c, _controller.replyingTo!),

          // Mention Suggestion Popup (WhatsApp style)
          MentionSuggestionOverlay(
            controller: _textController,
            focusNode: _focusNode,
            members: _mentionMembers,
            isLoading: _isLoadingMentionMembers,
          ),

          // Composer Bar
          _buildComposer(c),
        ],
      ),
    );
  }

  Widget _buildPinnedBanner(AppColors c, ProjectMessage pinnedMsg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.border.withAlpha(100))),
      ),
      child: Row(
        children: [
          Icon(Icons.push_pin_rounded, size: 16, color: c.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Pinned Message (${pinnedMsg.user.name})',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: c.accent,
                  ),
                ),
                Text(
                  pinnedMsg.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: c.textPrimary),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 16),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => _controller.togglePinMessage(pinnedMsg.id),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator(AppColors c) {
    final users = _controller.typingUsers.join(', ');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border.withAlpha(60))),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: c.accent,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$users is typing...',
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: c.accent,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyingBanner(AppColors c, ProjectMessage replyMsg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border.withAlpha(100))),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 32,
            decoration: BoxDecoration(
              color: c.accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Replying to ${replyMsg.user.name}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.accent,
                  ),
                ),
                Text(
                  replyMsg.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 18),
            onPressed: () => _controller.setReplyingTo(null),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesArea(
    AppColors c,
    List<ProjectMessage> messages,
    int? currentUserId,
  ) {
    if (_controller.isLoadingInitial && messages.isEmpty) {
      return _buildLoadingSkeleton(c);
    }

    if (_controller.errorMessage != null && messages.isEmpty) {
      return _buildErrorState(c, _controller.errorMessage!);
    }

    if (messages.isEmpty) {
      return _buildEmptyState(c);
    }

    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      itemCount: messages.length + (_controller.isLoadingOlder ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == messages.length && _controller.isLoadingOlder) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: SizedBox(
                width: 20,
                height: 20,
                child:
                    CircularProgressIndicator(strokeWidth: 2, color: c.accent),
              ),
            ),
          );
        }

        final message = messages[index];
        final isMe = message.isMe(currentUserId);

        // Date grouping logic
        final isLastInGroup = index == messages.length - 1 ||
            messages[index + 1].dateGroupKey != message.dateGroupKey;

        return Column(
          children: [
            if (isLastInGroup) _buildDateHeader(c, message.dateGroupKey),
            _buildMessageBubble(c, message, isMe),
          ],
        );
      },
    );
  }

  Widget _buildDateHeader(AppColors c, String dateKey) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4.5),
      decoration: BoxDecoration(
        color: c.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        dateKey,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: c.textMuted,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildMessageBubble(AppColors c, ProjectMessage message, bool isMe) {
    final bubbleColor = isMe ? c.chatBubbleSend : c.surface;
    final textColor = isMe ? c.chatBubbleSendText : c.textPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Sender avatar for received messages
          if (!isMe) ...[
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: message.user.color.withAlpha(40),
                  child: Text(
                    message.user.initials,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: message.user.color,
                    ),
                  ),
                ),
                if (_controller.isUserOnline(message.userId))
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        shape: BoxShape.circle,
                        border: Border.all(color: c.surface, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 8),
          ],

          // Bubble Box
          Flexible(
            child: GestureDetector(
              onLongPress:
                  message.isDeleted ? null : () => _showMessageOptions(message),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.78,
                ),
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(14),
                    topRight: const Radius.circular(14),
                    bottomLeft: Radius.circular(isMe ? 14 : 2),
                    bottomRight: Radius.circular(isMe ? 2 : 14),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(c.isDark ? 30 : 8),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                      isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    // Sender Name Header (for other users)
                    if (!isMe) ...[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            message.user.name,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: message.user.color,
                            ),
                          ),
                          if (message.user.role == 'manager' ||
                              message.user.role == 'admin') ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: message.user.color.withAlpha(20),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                message.user.role.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  color: message.user.color,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],

                    // Replied-to Reference Box
                    if (message.replyTo != null) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: c.isDark
                              ? Colors.black26
                              : Colors.black.withAlpha(10),
                          borderRadius: BorderRadius.circular(6),
                          border: Border(
                            left: BorderSide(color: c.accent, width: 3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              message.replyTo!.userName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: c.accent,
                              ),
                            ),
                            Text(
                              message.replyTo!.body,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  TextStyle(fontSize: 11, color: c.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Message Body / File / Poll / Voice / Deleted
                    if (message.isDeleted)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.block_rounded,
                            size: 15,
                            color: isMe
                                ? (c.isDark
                                    ? Colors.white60
                                    : const Color(0xFF065F46).withAlpha(160))
                                : c.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'This message was deleted',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontStyle: FontStyle.italic,
                              color: isMe
                                  ? (c.isDark
                                      ? Colors.white70
                                      : const Color(0xFF065F46).withAlpha(180))
                                  : c.textMuted,
                            ),
                          ),
                        ],
                      )
                    else if (message.isVideo)
                      VideoMessageWidget.fromProject(
                        message: message,
                        isMe: isMe,
                      )
                    else if (message.type == 'voice' ||
                        message.type == 'audio' ||
                        (message.attachment != null &&
                            message.attachment!.isVoice))
                      VoiceMessageWidget(
                        message: message,
                        isMe: isMe,
                      )
                    else if (message.isImage && message.type != 'poll')
                      ImageMessageWidget(
                        message: message,
                        isMe: isMe,
                      )
                    else if (message.type == 'file' ||
                        message.type == 'document' ||
                        (message.type != 'poll' && message.attachment != null))
                      DocumentMessageWidget(
                        message: message,
                        isMe: isMe,
                      )
                    else if (message.type == 'poll')
                      PollMessageWidget(
                        message: message,
                        isMe: isMe,
                        onVote: (optIdx) =>
                            _controller.votePoll(message.id, optIdx),
                      )
                    else
                      MentionText(
                        message.body,
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.35,
                          color: textColor,
                        ),
                        mentionStyle: TextStyle(
                          fontSize: 14.5,
                          color: isMe ? Colors.white : c.accent,
                          fontWeight: FontWeight.w700,
                        ),
                        selectable: true,
                      ),

                    const SizedBox(height: 3),

                    // Timestamp & Meta Footer
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Task Conversion Badge Indicator
                        if (message.isConvertedToTask ||
                            message.taskId != null) ...[
                          Container(
                            margin: const EdgeInsets.only(right: 5),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFF10B981)
                                    .withValues(alpha: 0.35),
                                width: 0.8,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.task_alt_rounded,
                                    size: 10.5, color: Color(0xFF10B981)),
                                SizedBox(width: 3),
                                Text(
                                  'Task',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF10B981),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (message.isPinned) ...[
                          Icon(Icons.push_pin_rounded,
                              size: 11, color: c.textMuted),
                          const SizedBox(width: 3),
                        ],
                        if (message.isEdited) ...[
                          Text(
                            'edited ',
                            style: TextStyle(
                              fontSize: 10,
                              fontStyle: FontStyle.italic,
                              color: c.textMuted,
                            ),
                          ),
                        ],
                        Text(
                          message.formattedTime,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: isMe
                                ? (c.isDark
                                    ? Colors.white70
                                    : const Color(0xFF047857))
                                : c.textMuted,
                          ),
                        ),
                        if (isMe) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.done_all_rounded,
                            size: 14,
                            color: c.isDark
                                ? Colors.white70
                                : const Color(0xFF059669),
                          ),
                        ],
                      ],
                    ),

                    // Emoji Reactions Badges
                    if (message.reactions.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        children: message.reactions.map((r) {
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _handleReact(message, r.emoji),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: r.reactedByMe
                                      ? c.accent.withAlpha(30)
                                      : (c.isDark
                                          ? const Color(0xFF334155)
                                          : const Color(0xFFE2E8F0)),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: r.reactedByMe
                                        ? c.accent
                                        : Colors.transparent,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(r.emoji,
                                        style: const TextStyle(fontSize: 12)),
                                    const SizedBox(width: 3),
                                    Text(
                                      '${r.count}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: r.reactedByMe
                                            ? c.accent
                                            : c.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// WhatsApp-style Composer Area (or voice recording bar when recording)
  Widget _buildComposer(AppColors c) {
    // Show recording bar instead of normal composer
    if (_isRecording) {
      return VoiceRecordingWidget(
        onCancel: () => setState(() => _isRecording = false),
        onSend: _handleVoiceReady,
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border.withAlpha(80))),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Text Input Box
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: c.pageBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: c.border.withAlpha(100)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: Icon(Icons.emoji_emotions_outlined,
                          color: c.textMuted, size: 22),
                      tooltip: 'Emoji',
                      onPressed: _openEmojiDialog,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        focusNode: _focusNode,
                        maxLines: 5,
                        minLines: 1,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        textCapitalization: TextCapitalization.sentences,
                        style: TextStyle(color: c.textPrimary, fontSize: 14.5),
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle:
                              TextStyle(color: c.textMuted, fontSize: 14),
                          // Remove all borders — including the green focus outline
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.attach_file_rounded,
                          color: c.textMuted, size: 22),
                      onPressed: _openAttachmentDialog,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Action Button (Send / Mic / Update Checkmark)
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
                              ? _handleSendMessage
                              : _openVoiceRecorder),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// Shimmer Skeleton for Chat Bubbles
  Widget _buildLoadingSkeleton(AppColors c) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Align(
            alignment: Alignment.centerLeft,
            child: ShimmerBox(width: 220, height: 50, borderRadius: 14),
          ),
          SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ShimmerBox(width: 180, height: 42, borderRadius: 14),
          ),
          SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: ShimmerBox(width: 260, height: 70, borderRadius: 14),
          ),
          SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ShimmerBox(width: 210, height: 48, borderRadius: 14),
          ),
          SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: ShimmerBox(width: 190, height: 45, borderRadius: 14),
          ),
        ],
      ),
    );
  }

  /// Empty Chat State
  Widget _buildEmptyState(AppColors c) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: c.accent.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.chat_bubble_outline_rounded,
                  size: 48, color: c.accent),
            ),
            const SizedBox(height: 16),
            Text(
              'No messages yet',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Start the conversation with your team in $_projectName.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: c.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  /// API Error State with Retry
  Widget _buildErrorState(AppColors c, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded, size: 48, color: c.danger),
            const SizedBox(height: 16),
            Text(
              'Unable to load messages',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textMuted, fontSize: 13.5),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _controller.fetchInitialMessages(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
