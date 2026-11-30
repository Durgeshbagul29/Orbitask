import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:projectchat/core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/message_model.dart';

/// Service executing Project Chat and Message API operations
class ChatService {
  const ChatService();

  /// Fetches paginated messages for a given project ID
  Future<ProjectMessagesResponse> getProjectMessages(
    dynamic projectId, {
    int perPage = 30,
    int page = 1,
  }) async {
    final endpoint =
        ApiEndpoints.projectMessages(projectId, perPage: perPage, page: page);
    final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
    return ProjectMessagesResponse.fromJson(responseMap);
  }

  /// Sends a new message in project chat.
  /// Pass [socketId] (from RealtimeChatService) to include X-Socket-ID header,
  /// so the backend does NOT echo the message back to the sender via WebSocket.
  Future<ProjectMessage> sendMessage(
    dynamic projectId, {
    required String body,
    String type = 'text',
    int? parentId,
    String? socketId,
  }) async {
    final endpoint = ApiEndpoints.projectMessages(projectId);
    final payload = <String, dynamic>{
      'body': body,
      'type': type,
      'reply_to_id': parentId,
      if (parentId != null) 'parent_id': parentId,
    };

    final extraHeaders = socketId != null && socketId.isNotEmpty
        ? <String, String>{'X-Socket-ID': socketId}
        : null;

    debugPrint(
        '[ChatService] POST $endpoint - payload: $payload, headers: $extraHeaders');

    final responseMap = await ApiClient.post(
      endpoint,
      body: payload,
      headers: extraHeaders,
      requiresAuth: true,
    );

    debugPrint('[ChatService] Message sent response: $responseMap');

    final raw = responseMap['data'] is Map<String, dynamic>
        ? responseMap['data']
        : responseMap;
    return ProjectMessage.fromJson(raw as Map<String, dynamic>);
  }

  /// Votes on a poll option in project chat.
  /// API requires `option_index` (0-based index of the selected option).
  Future<void> votePoll(dynamic messageId, int optionIndex) async {
    final endpoint = ApiEndpoints.voteChatPoll(messageId);
    await ApiClient.post(
      endpoint,
      body: {'option_index': optionIndex},
      requiresAuth: true,
    );
  }

  /// Reacts with an emoji to a chat message (or toggles reaction)
  /// POST {{baseUrl}}/messages/{{messageId}}/react
  Future<Map<String, dynamic>> reactMessage(
      dynamic messageId, String emoji) async {
    final endpoint = ApiEndpoints.reactMessage(messageId);
    return await ApiClient.post(
      endpoint,
      body: {'emoji': emoji},
      requiresAuth: true,
    );
  }

  /// Converts a chat message to a project task
  /// POST {{baseUrl}}/messages/{{messageId}}/convert-task
  Future<Map<String, dynamic>> convertMessageToTask(
    dynamic messageId, {
    required String title,
    required String priority,
    String? deadline,
  }) async {
    final endpoint = ApiEndpoints.convertMessageToTask(messageId);
    final body = <String, dynamic>{
      'title': title,
      'priority': priority.toLowerCase(),
      if (deadline != null && deadline.trim().isNotEmpty)
        'deadline': deadline.trim(),
    };
    return await ApiClient.post(
      endpoint,
      body: body,
      requiresAuth: true,
    );
  }

  /// Fetches single message details: GET /messages/{messageId}
  Future<ProjectMessage?> getMessageDetails(dynamic messageId) async {
    try {
      final endpoint = ApiEndpoints.messageDetails(messageId);
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final raw = responseMap['data'] is Map<String, dynamic>
          ? responseMap['data']
          : responseMap['message'] is Map<String, dynamic>
              ? responseMap['message']
              : responseMap;
      if (raw is Map<String, dynamic>) {
        return ProjectMessage.fromJson(raw);
      }
    } catch (_) {}
    return null;
  }

  /// Pins/unpins a chat message
  Future<void> togglePinMessage(dynamic messageId) async {
    final endpoint = ApiEndpoints.togglePinMessage(messageId);
    await ApiClient.post(
      endpoint,
      requiresAuth: true,
    );
  }

  /// Sends a quick poll message to the project chat.
  ///
  /// Posts `type: "poll"`, `body` (the question), and `metadata`
  /// containing the question and option list to the same messages endpoint.
  /// Pass [socketId] to prevent WebSocket echo-back to the sender.
  Future<ProjectMessage> sendPoll(
    dynamic projectId, {
    required String question,
    required List<String> options,
    String? socketId,
  }) async {
    final endpoint = ApiEndpoints.projectMessages(projectId);
    final payload = <String, dynamic>{
      'type': 'poll',
      'body': question,
      'metadata': {
        'question': question,
        'options': options
            .map(
                (text) => <String, dynamic>{'text': text, 'votes': <dynamic>[]})
            .toList(),
      },
    };

    final extraHeaders = socketId != null && socketId.isNotEmpty
        ? <String, String>{'X-Socket-ID': socketId}
        : null;

    debugPrint(
        '[ChatService] POST poll $endpoint - question: "$question", options: $options');

    final responseMap = await ApiClient.post(
      endpoint,
      body: payload,
      headers: extraHeaders,
      requiresAuth: true,
    );

    debugPrint('[ChatService] Poll sent response: $responseMap');

    final raw = responseMap['data'] is Map<String, dynamic>
        ? responseMap['data']
        : responseMap;
    return ProjectMessage.fromJson(raw as Map<String, dynamic>);
  }

  /// Sends a voice note via multipart/form-data.
  ///
  /// [filePath] — local path to the recorded voice file (.webm or .m4a).
  /// [duration] — human-readable duration like "0:14".
  Future<ProjectMessage> sendVoiceNote(
    dynamic projectId, {
    required String filePath,
    required String duration,
    String? socketId,
  }) async {
    final endpoint = ApiEndpoints.projectMessages(projectId);

    final extraHeaders = socketId != null && socketId.isNotEmpty
        ? <String, String>{'X-Socket-ID': socketId}
        : null;

    debugPrint(
        '[ChatService] POST voice multipart $endpoint duration=$duration');

    // Derive MIME type from file extension
    final ext = filePath.split('.').last.toLowerCase();
    final mimeType = ext == 'webm'
        ? 'audio/webm'
        : ext == 'opus'
            ? 'audio/ogg'
            : ext == 'mp3'
                ? 'audio/mpeg'
                : ext == 'wav'
                    ? 'audio/wav'
                    : 'audio/m4a';

    debugPrint('[ChatService] Uploading voice note as $mimeType (ext: .$ext)');

    final responseMap = await ApiClient.postMultipart(
      endpoint,
      fields: {
        'body': 'Voice message ($duration)',
        'duration': duration,
      },
      files: {'attachment': filePath},
      mimeType: mimeType,
      headers: extraHeaders,
      requiresAuth: true,
    );

    debugPrint('[ChatService] Voice note sent: $responseMap');

    final raw = responseMap['data'] is Map<String, dynamic>
        ? responseMap['data']
        : responseMap;
    return ProjectMessage.fromJson(raw as Map<String, dynamic>);
  }

  /// Sends a file attachment via multipart/form-data.
  ///
  /// [filePath] — local path to the selected file.
  /// [mimeType] — optional MIME type (e.g. 'application/pdf').
  Future<ProjectMessage> sendFileAttachment(
    dynamic projectId, {
    required String filePath,
    String? mimeType,
    String? socketId,
    String? body,
    String? type,
  }) async {
    final endpoint = ApiEndpoints.projectMessages(projectId);

    final extraHeaders = socketId != null && socketId.isNotEmpty
        ? <String, String>{'X-Socket-ID': socketId}
        : null;

    final fileName = filePath.split(RegExp(r'[/\\]')).last;
    final isVideo = (mimeType != null && mimeType.startsWith('video/')) ||
        fileName.toLowerCase().endsWith('.mp4') ||
        fileName.toLowerCase().endsWith('.mov') ||
        fileName.toLowerCase().endsWith('.webm');
    final isImage = (mimeType != null && mimeType.startsWith('image/')) ||
        fileName.toLowerCase().endsWith('.jpg') ||
        fileName.toLowerCase().endsWith('.png') ||
        fileName.toLowerCase().endsWith('.jpeg');

    final resolvedBody = body != null && body.trim().isNotEmpty
        ? body.trim()
        : fileName;
    final resolvedType =
        type ?? (isVideo ? 'file' : (isImage ? 'image' : 'file'));

    final fields = <String, String>{
      'body': resolvedBody,
      'type': resolvedType,
    };

    debugPrint(
        '[ChatService] POST file multipart $endpoint path=$filePath fields=$fields');

    final responseMap = await ApiClient.postMultipart(
      endpoint,
      fields: fields,
      files: {'attachment': filePath},
      mimeType: mimeType,
      headers: extraHeaders,
      requiresAuth: true,
    );

    debugPrint('[ChatService] File sent: $responseMap');

    final raw = responseMap['data'] is Map<String, dynamic>
        ? responseMap['data']
        : responseMap;
    return ProjectMessage.fromJson(raw as Map<String, dynamic>);
  }

  /// Sends multiple images via multipart/form-data in a single request.
  Future<ProjectMessage> sendMultipleImages(
    dynamic projectId, {
    required List<String> filePaths,
    String? socketId,
    String? body,
  }) async {
    final endpoint = ApiEndpoints.projectMessages(projectId);

    final extraHeaders = socketId != null && socketId.isNotEmpty
        ? <String, String>{'X-Socket-ID': socketId}
        : null;

    final fields = <String, String>{
      'body': (body != null && body.trim().isNotEmpty) ? body.trim() : 'Images',
      'type': 'image',
    };

    final List<http.MultipartFile> customFiles = [];
    for (int i = 0; i < filePaths.length; i++) {
      final path = filePaths[i];
      final ext = path.split('.').last.toLowerCase();
      final mime = ext == 'png'
          ? 'image/png'
          : ext == 'gif'
              ? 'image/gif'
              : ext == 'webp'
                  ? 'image/webp'
                  : 'image/jpeg';

      customFiles.add(await http.MultipartFile.fromPath(
        'images[]',
        path,
        contentType: ApiClient.parseMimeType(mime),
      ));

      customFiles.add(await http.MultipartFile.fromPath(
        'attachments[]',
        path,
        contentType: ApiClient.parseMimeType(mime),
      ));

      if (i == 0) {
        customFiles.add(await http.MultipartFile.fromPath(
          'attachment',
          path,
          contentType: ApiClient.parseMimeType(mime),
        ));
      }
    }

    debugPrint(
        '[ChatService] POST multiple images multipart $endpoint count=${filePaths.length}');

    final responseMap = await ApiClient.postMultipart(
      endpoint,
      fields: fields,
      customFiles: customFiles,
      headers: extraHeaders,
      requiresAuth: true,
    );

    debugPrint('[ChatService] Multiple images sent: $responseMap');

    final raw = responseMap['data'] is Map<String, dynamic>
        ? responseMap['data']
        : responseMap;
    return ProjectMessage.fromJson(raw as Map<String, dynamic>);
  }

  /// Updates an existing message's body via PUT /messages/{messageId}.
  /// Pass [socketId] to prevent WebSocket echo-back.
  Future<ProjectMessage> updateMessage(
    dynamic messageId, {
    required String body,
    String? socketId,
  }) async {
    final endpoint = ApiEndpoints.updateMessage(messageId);
    final extraHeaders = socketId != null && socketId.isNotEmpty
        ? <String, String>{'X-Socket-ID': socketId}
        : null;

    final responseMap = await ApiClient.put(
      endpoint,
      body: {'body': body},
      headers: extraHeaders,
      requiresAuth: true,
    );

    final raw = responseMap['data'] is Map<String, dynamic>
        ? responseMap['data']
        : (responseMap['message'] is Map<String, dynamic>
            ? responseMap['message']
            : responseMap);
    return ProjectMessage.fromJson(raw as Map<String, dynamic>);
  }

  /// Deletes a message via DELETE /messages/{messageId}.
  /// Pass [socketId] to prevent WebSocket echo-back.
  Future<bool> deleteMessage(
    dynamic messageId, {
    String? socketId,
  }) async {
    final endpoint = ApiEndpoints.deleteMessage(messageId);
    final extraHeaders = socketId != null && socketId.isNotEmpty
        ? <String, String>{'X-Socket-ID': socketId}
        : null;

    final responseMap = await ApiClient.delete(
      endpoint,
      headers: extraHeaders,
      requiresAuth: true,
    );

    return responseMap['success'] == true ||
        responseMap['status'] == 'success' ||
        responseMap['message'] != null;
  }
}
