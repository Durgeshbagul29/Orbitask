import 'notification_model.dart';

/// Full API response for GET /notifications
class NotificationResponse {
  final bool success;
  final String message;
  final int unreadCount;
  final List<NotificationModel> data;
  final NotificationPagination pagination;

  NotificationResponse({
    required this.success,
    required this.message,
    required this.unreadCount,
    required this.data,
    required this.pagination,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'] as List? ?? [];
    final paginationMap = json['pagination'] as Map<String, dynamic>? ?? {};

    return NotificationResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      data: rawList
          .whereType<Map<String, dynamic>>()
          .map((item) => NotificationModel.fromJson(item))
          .toList(),
      pagination: NotificationPagination.fromJson(paginationMap),
    );
  }
}

/// Pagination metadata for notifications list
class NotificationPagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMore;

  NotificationPagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.hasMore,
  });

  factory NotificationPagination.fromJson(Map<String, dynamic> json) {
    return NotificationPagination(
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 25,
      total: (json['total'] as num?)?.toInt() ?? 0,
      hasMore: json['has_more'] == true,
    );
  }

  static NotificationPagination initial() {
    return NotificationPagination(
      currentPage: 1,
      lastPage: 1,
      perPage: 25,
      total: 0,
      hasMore: false,
    );
  }
}
