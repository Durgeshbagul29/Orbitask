import 'package:flutter/foundation.dart';
import 'package:projectchat/core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/dm_conversation_model.dart';
import '../models/dm_message_model.dart';

/// Direct Messages (DM) API Service
/// Interacts directly with the OrbiTask backend direct messaging endpoints
class DmService {
  const DmService();

  /// Fetches the complete list of users and their last DM conversations
  /// GET {{baseUrl}}/dm/conversations
  Future<List<DmConversationModel>> getConversations() async {
    final endpoint = ApiEndpoints.dmConversations;
    final res = await ApiClient.get(endpoint, requiresAuth: true);

    final rawList = res['data'] as List<dynamic>? ?? [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map((item) => DmConversationModel.fromJson(item))
        .toList();
  }

  /// Fetches conversation history with a specific user
  /// GET {{baseUrl}}/dm/{{userId}}?limit=40
  Future<DmHistoryResponse> getDmHistory(
    dynamic userId, {
    int limit = 40,
    dynamic beforeId,
  }) async {
    final endpoint =
        ApiEndpoints.dmHistory(userId, limit: limit, beforeId: beforeId);
    final res = await ApiClient.get(endpoint, requiresAuth: true);

    final data = res['data'] is Map<String, dynamic>
        ? res['data'] as Map<String, dynamic>
        : <String, dynamic>{};

    return DmHistoryResponse.fromJson(data);
  }

  /// Sends a direct message (text, poll, etc.) to a partner
  /// POST {{baseUrl}}/dm/{{userId}}
  Future<DmMessageModel> sendTextMessage(
    dynamic userId, {
    required String body,
  }) async {
    final endpoint = ApiEndpoints.sendDirectMessage(userId);
    final payload = {
      'body': body.trim(),
      'type': 'text',
    };

    final res = await ApiClient.post(
      endpoint,
      body: payload,
      requiresAuth: true,
    );

    final data = res['data'] is Map<String, dynamic>
        ? res['data'] as Map<String, dynamic>
        : res;
    return DmMessageModel.fromJson(data);
  }

  /// Sends a file or image attachment via multipart/form-data
  /// POST {{baseUrl}}/dm/{{userId}}
  Future<DmMessageModel> sendAttachment(
    dynamic userId, {
    required String filePath,
    required String type,
    String? body,
    String? mimeType,
  }) async {
    final endpoint = ApiEndpoints.sendDirectMessage(userId);
    final fileName = filePath.split(RegExp(r'[/\\]')).last;

    final fields = <String, String>{
      'body': body?.trim().isNotEmpty == true ? body!.trim() : fileName,
      'type': type,
    };

    final res = await ApiClient.postMultipart(
      endpoint,
      fields: fields,
      files: {'attachment': filePath},
      mimeType: mimeType,
      requiresAuth: true,
    );

    final data = res['data'] is Map<String, dynamic>
        ? res['data'] as Map<String, dynamic>
        : res;
    return DmMessageModel.fromJson(data);
  }

  /// Sends a voice note via multipart/form-data
  /// POST {{baseUrl}}/dm/{{userId}}
  Future<DmMessageModel> sendVoiceNote(
    dynamic userId, {
    required String filePath,
    required String duration,
  }) async {
    final endpoint = ApiEndpoints.sendDirectMessage(userId);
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

    final fields = <String, String>{
      'body': 'Voice note ($duration)',
      'type': 'voice',
      'duration': duration,
    };

    final res = await ApiClient.postMultipart(
      endpoint,
      fields: fields,
      files: {'attachment': filePath},
      mimeType: mimeType,
      requiresAuth: true,
    );

    final data = res['data'] is Map<String, dynamic>
        ? res['data'] as Map<String, dynamic>
        : res;
    return DmMessageModel.fromJson(data);
  }

  /// Sends a quick poll in DM
  /// POST {{baseUrl}}/dm/{{userId}}
  Future<DmMessageModel> sendPoll(
    dynamic userId, {
    required String question,
    required List<String> options,
  }) async {
    final endpoint = ApiEndpoints.sendDirectMessage(userId);
    final payload = {
      'type': 'text',
      'body': question.trim(),
      'metadata': {
        'question': question.trim(),
        'options': options
            .where((o) => o.trim().isNotEmpty)
            .map((o) => {'text': o.trim(), 'votes': <dynamic>[]})
            .toList(),
      },
    };

    final res = await ApiClient.post(
      endpoint,
      body: payload,
      requiresAuth: true,
    );

    final data = res['data'] is Map<String, dynamic>
        ? res['data'] as Map<String, dynamic>
        : res;
    return DmMessageModel.fromJson(data);
  }

  /// Votes on a poll option in DM
  /// POST {{baseUrl}}/dm/messages/{{messageId}}/poll-vote
  Future<void> votePoll(dynamic messageId, int optionIndex) async {
    final endpoint = ApiEndpoints.voteDmPoll(messageId);
    await ApiClient.post(
      endpoint,
      body: {'option_index': optionIndex},
      requiresAuth: true,
    );
  }

  /// Searches message history in a direct conversation
  /// GET {{baseUrl}}/dm/{{userId}}/search?q={{query}}
  Future<List<DmMessageModel>> searchConversationHistory(
    dynamic userId, {
    required String query,
  }) async {
    final endpoint = ApiEndpoints.searchDmHistory(userId, query: query);
    final res = await ApiClient.get(endpoint, requiresAuth: true);

    final rawList = res['data'] as List<dynamic>? ?? [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map((item) => DmMessageModel.fromJson(item))
        .toList();
  }

  /// Marks direct messages with a user as read
  /// POST {{baseUrl}}/dm/{{userId}}/read
  Future<void> markAsRead(dynamic userId) async {
    try {
      final endpoint = ApiEndpoints.markDmMessagesRead(userId);
      await ApiClient.post(
        endpoint,
        body: {},
        requiresAuth: true,
      );
    } catch (e) {
      debugPrint('[DmService] markAsRead silent error: $e');
    }
  }

  /// Updates an existing direct message body
  /// PUT {{baseUrl}}/dm/message/{{messageId}}
  Future<DmMessageModel> updateMessage(
    dynamic messageId, {
    required String body,
  }) async {
    final endpoint = ApiEndpoints.updateDirectMessage(messageId);
    final res = await ApiClient.put(
      endpoint,
      body: {'body': body.trim()},
      requiresAuth: true,
    );
    final data = res['data'] is Map<String, dynamic>
        ? res['data'] as Map<String, dynamic>
        : res;
    return DmMessageModel.fromJson(data);
  }

  /// Sends or toggles reaction with the selected emoji
  /// POST {{baseUrl}}/messages/{{messageId}}/react
  Future<Map<String, dynamic>> reactMessage(
    dynamic messageId,
    String emoji,
  ) async {
    final endpoint = ApiEndpoints.reactMessage(messageId);
    return await ApiClient.post(
      endpoint,
      body: {'emoji': emoji},
      requiresAuth: true,
    );
  }

  /// Deletes a direct message
  /// DELETE {{baseUrl}}/dm/message/{{messageId}}
  Future<void> deleteMessage(dynamic messageId) async {
    final endpoint = ApiEndpoints.deleteDirectMessage(messageId);
    await ApiClient.delete(
      endpoint,
      requiresAuth: true,
    );
  }
}
