import 'package:projectchat/core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/dashboard_model.dart';

/// Service responsible for fetching Dashboard metrics, active projects, tasks, and activity logs
class DashboardService {
  const DashboardService();

  /// Fetches complete dashboard data from GET {{baseUrl}}/dashboard
  Future<DashboardData> getDashboardData() async {
    final responseMap = await ApiClient.get(
      ApiEndpoints.dashboard,
      requiresAuth: true,
    );

    final rawData = responseMap['data'] is Map<String, dynamic>
        ? responseMap['data'] as Map<String, dynamic>
        : responseMap;

    return DashboardData.fromJson(rawData);
  }
}
