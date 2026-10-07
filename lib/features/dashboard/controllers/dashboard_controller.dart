import 'package:flutter/material.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/error_messages.dart';
import '../models/dashboard_model.dart';
import '../services/dashboard_service.dart';

/// Controller managing Dashboard state, API calls, caching, and refresh operations
class DashboardController extends ChangeNotifier {
  final DashboardService _service;

  DashboardController({DashboardService? service})
      : _service = service ?? const DashboardService();

  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  DashboardData? _dashboardData;

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  DashboardData? get dashboardData => _dashboardData;
  bool get hasData => _dashboardData != null;

  /// Loads or refreshes dashboard data from API
  Future<void> fetchDashboardData({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _service.getDashboardData();
      _dashboardData = data;
      _isLoading = false;
      _isRefreshing = false;
      _errorMessage = null;
      notifyListeners();
    } on AppException catch (e) {
      _isLoading = false;
      _isRefreshing = false;
      _errorMessage = e.message;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _isRefreshing = false;
      _errorMessage = ErrorMessages.unknown;
      notifyListeners();
    }
  }
}
