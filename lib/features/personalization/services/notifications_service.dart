import 'package:projectchat/core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/notification_response.dart';

/// Service responsible for fetching, paginating, and updating notifications via API
class NotificationsService {
  const NotificationsService();

  /// Fetches paginated notifications (all or unread only)
  Future<NotificationResponse> getNotifications({
    bool unreadOnly = false,
    int page = 1,
  }) async {
    final url = ApiEndpoints.notifications(unreadOnly: unreadOnly, page: page);
    final response = await ApiClient.get(url);
    return NotificationResponse.fromJson(response);
  }

  /// Retrieves current unread notifications count
  Future<int> getUnreadCount() async {
    final response = await ApiClient.get(ApiEndpoints.notificationCount);
    if (response['data'] is Map<String, dynamic>) {
      final data = response['data'] as Map<String, dynamic>;
      return (data['unread_count'] as num?)?.toInt() ?? 0;
    }
    return (response['unread_count'] as num?)?.toInt() ?? 0;
  }

  /// Marks a single notification as read
  Future<void> markAsRead(int notificationId) async {
    await ApiClient.post(ApiEndpoints.markNotificationRead(notificationId));
  }

  /// Marks all notifications as read for current user
  Future<void> markAllAsRead() async {
    await ApiClient.post(ApiEndpoints.markAllNotificationsRead);
  }
}
