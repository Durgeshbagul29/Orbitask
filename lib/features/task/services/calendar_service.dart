import 'package:flutter/foundation.dart';
import 'package:projectchat/core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/calendar_event_model.dart';

/// Service executing Calendar API operations
class CalendarService {
  const CalendarService();

  /// Fetches upcoming events, optionally filtered by projectId:
  /// GET {{baseUrl}}/calendar?project_id={{projectId}}
  Future<List<CalendarEventModel>> getUpcomingEvents(
      {dynamic projectId}) async {
    final hasProject = projectId != null &&
        projectId.toString().isNotEmpty &&
        projectId.toString().toLowerCase() != 'all';

    final endpoint = hasProject
        ? ApiEndpoints.calendar(projectId: projectId)
        : ApiEndpoints.calendar();

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('📅 [CalendarService] GET UPCOMING EVENTS API REQUEST');
    debugPrint('🌐 Method & URL: GET $endpoint');
    debugPrint(
        '🏷️ Project Filter: ${hasProject ? "Project ID: $projectId" : "All Projects"}');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final response = CalendarListResponse.fromJson(responseMap);

      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('✅ [CalendarService] GET UPCOMING EVENTS API SUCCESS');
      debugPrint('📊 Total Events: ${response.data.length}');
      for (int i = 0; i < response.data.length && i < 3; i++) {
        final e = response.data[i];
        debugPrint(
            '   • [#${e.id}] "${e.title}" (${e.type}, ${e.formattedDate}, is_task: ${e.isTask})');
      }
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      return response.data;
    } catch (e) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [CalendarService] GET UPCOMING EVENTS API FAILED: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    }
  }

  /// Fetches monthly events for the specified year and month:
  /// GET {{baseUrl}}/calendar/{{year}}/{{month}}
  Future<List<CalendarEventModel>> getMonthEvents({
    required int year,
    required int month,
  }) async {
    final endpoint = ApiEndpoints.calendarByMonth(year, month);

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('📆 [CalendarService] GET MONTHLY EVENTS API REQUEST');
    debugPrint('🌐 Method & URL: GET $endpoint');
    debugPrint('🗓️ Target: Year $year, Month $month');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final response = CalendarListResponse.fromJson(responseMap);

      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('✅ [CalendarService] GET MONTHLY EVENTS SUCCESS');
      debugPrint('📊 Events In Month: ${response.data.length}');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      return response.data;
    } catch (e) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [CalendarService] GET MONTHLY EVENTS FAILED: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    }
  }

  /// Creates a new calendar event:
  /// POST {{baseUrl}}/calendar
  Future<CalendarEventModel> createEvent({
    required String title,
    String? description,
    required String eventDate,
    String? eventTime,
    required String type,
    required dynamic projectId,
    String? priority,
  }) async {
    final endpoint = ApiEndpoints.calendar();

    final payload = <String, dynamic>{
      'title': title.trim(),
      'event_date': eventDate,
      'type': type,
      'project_id': projectId,
    };
    if (description != null && description.isNotEmpty) {
      payload['description'] = description.trim();
    }
    if (eventTime != null && eventTime.isNotEmpty) {
      payload['event_time'] = eventTime;
    }
    if (priority != null && priority.isNotEmpty) {
      payload['priority'] = priority;
    }

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('➕ [CalendarService] CREATE EVENT API REQUEST');
    debugPrint('🌐 Method & URL: POST $endpoint');
    debugPrint('📦 Payload: $payload');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final responseMap =
          await ApiClient.post(endpoint, body: payload, requiresAuth: true);
      final dataMap = responseMap['data'] as Map<String, dynamic>;
      final event = CalendarEventModel.fromJson(dataMap);

      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('✅ [CalendarService] CREATE EVENT SUCCESS');
      debugPrint(
          '📥 Status: ${responseMap['success']} | Message: "${responseMap['message']}"');
      debugPrint(
          '🎉 Created Event [#${event.id}]: "${event.title}" on ${event.eventDate}');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      return event;
    } catch (e) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [CalendarService] CREATE EVENT FAILED: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    }
  }

  /// Updates an existing calendar event:
  /// PUT {{baseUrl}}/calendar/{{eventId}}
  Future<CalendarEventModel> updateEvent(
    dynamic eventId, {
    String? title,
    String? description,
    String? eventDate,
    String? eventTime,
    String? type,
    dynamic projectId,
    String? priority,
  }) async {
    final endpoint = ApiEndpoints.calendarEventDetails(eventId);

    final payload = <String, dynamic>{};
    if (title != null) payload['title'] = title.trim();
    if (description != null) payload['description'] = description.trim();
    if (eventDate != null) payload['event_date'] = eventDate;
    if (eventTime != null) payload['event_time'] = eventTime;
    if (type != null) payload['type'] = type;
    if (projectId != null) payload['project_id'] = projectId;
    if (priority != null) payload['priority'] = priority;

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('✏️ [CalendarService] UPDATE EVENT API REQUEST');
    debugPrint('🌐 Method & URL: PUT $endpoint');
    debugPrint('🔢 Event ID: $eventId');
    debugPrint('📦 Payload: $payload');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final responseMap =
          await ApiClient.put(endpoint, body: payload, requiresAuth: true);
      final dataMap = responseMap['data'] as Map<String, dynamic>;
      final event = CalendarEventModel.fromJson(dataMap);

      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('✅ [CalendarService] UPDATE EVENT SUCCESS');
      debugPrint(
          '📥 Status: ${responseMap['success']} | Message: "${responseMap['message']}"');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      return event;
    } catch (e) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [CalendarService] UPDATE EVENT FAILED: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    }
  }

  /// Deletes a calendar event:
  /// DELETE {{baseUrl}}/calendar/{{eventId}}
  Future<bool> deleteEvent(dynamic eventId) async {
    final endpoint = ApiEndpoints.calendarEventDetails(eventId);

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('🗑️ [CalendarService] DELETE EVENT API REQUEST');
    debugPrint('🌐 Method & URL: DELETE $endpoint');
    debugPrint('🔢 Event ID: $eventId');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final responseMap = await ApiClient.delete(endpoint, requiresAuth: true);

      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('✅ [CalendarService] DELETE EVENT SUCCESS');
      debugPrint(
          '📥 Status: ${responseMap['success']} | Message: "${responseMap['message']}"');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      return responseMap['success'] == true;
    } catch (e) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [CalendarService] DELETE EVENT FAILED: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    }
  }
}
