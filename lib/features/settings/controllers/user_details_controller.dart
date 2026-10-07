import 'package:flutter/material.dart';
import '../../../core/error/app_exception.dart';
import '../models/user_details_model.dart';
import '../services/settings_service.dart';

/// Controller for fetching and rendering User Details, Task Statistics, Projects, and Activities
class UserDetailsController extends ChangeNotifier {
  final SettingsService _service;
  final dynamic userId;

  UserDetailsController({
    required this.userId,
    SettingsService? service,
  }) : _service = service ?? const SettingsService() {
    fetchUserDetails();
  }

  bool _isLoading = true;
  String? _errorMessage;
  UserDetailsModel? _userDetails;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserDetailsModel? get userDetails => _userDetails;

  UserProfileData? get user => _userDetails?.user;
  UserTaskStats? get taskStats => _userDetails?.taskStats;
  List<UserProjectItem> get projects => _userDetails?.projects ?? [];
  List<UserActivityItem> get activities => _userDetails?.activities ?? [];

  /// Fetches complete user profile from GET /users/{userId}
  Future<void> fetchUserDetails() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final details = await _service.getUserDetails(userId);
      _userDetails = details;
      _isLoading = false;
      notifyListeners();
    } on AppException catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _errorMessage = 'Failed to load user profile. Please try again.';
      notifyListeners();
    }
  }

  /// Pull-to-refresh
  Future<void> refresh() => fetchUserDetails();
}
