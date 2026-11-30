import 'package:flutter/foundation.dart';
import 'package:projectchat/core/error/app_exception.dart';
import 'package:projectchat/features/personalization/models/admin_invitation_model.dart';
import 'package:projectchat/features/personalization/services/admin_service.dart';

/// Controller managing Workspace Team Invitations, Onboarding Links, and Dispatches
class AdminInvitationController extends ChangeNotifier {
  final AdminService _service;

  AdminInvitationController({AdminService? service})
      : _service = service ?? const AdminService();

  static final AdminInvitationController instance =
      AdminInvitationController();

  List<AdminInvitationModel> _invitations = [];
  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _isSubmitting = false;
  dynamic _actionLoadingId;
  String? _errorMessage;

  String _selectedStatus = 'pending'; // 'pending', 'accepted', 'expired', 'all'
  String _searchQuery = '';

  // Getters
  List<AdminInvitationModel> get invitations =>
      List.unmodifiable(_invitations);

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isSubmitting => _isSubmitting;
  dynamic get actionLoadingId => _actionLoadingId;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null && _errorMessage!.isNotEmpty;
  bool get hasData => _invitations.isNotEmpty;

  String get selectedStatus => _selectedStatus;
  String get searchQuery => _searchQuery;

  // Counts based on live loaded items
  int get pendingCount => _invitations.where((i) => i.isPending && !i.isExpired).length;
  int get acceptedCount => _invitations.where((i) => i.isAccepted).length;
  int get expiredCount => _invitations.where((i) => i.isExpired).length;
  int get totalCount => _invitations.length;

  /// Returns invitations filtered by current search query
  List<AdminInvitationModel> get filteredInvitations {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _invitations;

    return _invitations.where((inv) {
      final emailMatch = inv.email.toLowerCase().contains(query);
      final roleMatch = inv.role.toLowerCase().contains(query) ||
          inv.roleDisplayName.toLowerCase().contains(query);
      final inviterMatch =
          inv.invitedByName?.toLowerCase().contains(query) ?? false;
      return emailMatch || roleMatch || inviterMatch;
    }).toList();
  }

  /// Sets status filter and refetches invitations
  Future<void> setStatusFilter(String status) async {
    if (_selectedStatus == status) return;
    _selectedStatus = status;
    notifyListeners();
    await fetchInvitations();
  }

  /// Sets live search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// 1. Fetches invitations: GET /admin/invitations?status={status}
  Future<void> fetchInvitations({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final statusParam = _selectedStatus == 'all' ? null : _selectedStatus;
      final fetched = await _service.getInvitations(status: statusParam);
      _invitations = fetched;
    } catch (e) {
      if (e is AppException) {
        _errorMessage = e.message;
      } else {
        _errorMessage = 'Failed to load invitations: ${e.toString()}';
      }
      debugPrint('AdminInvitationController.fetchInvitations error: $e');
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// 2. Dispatches a new invitation: POST /admin/invitations
  Future<AdminInvitationModel?> sendInvitation({
    required String email,
    required String role,
    List<int>? projectIds,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newInvite = await _service.sendInvitation(
        email: email,
        role: role,
        projectIds: projectIds,
      );

      // Refresh list to show newly created pending invitation
      await fetchInvitations(isRefresh: true);
      return newInvite;
    } catch (e) {
      if (e is AppException) {
        _errorMessage = e.firstValidationError ?? e.message;
      } else {
        _errorMessage = 'Failed to send invitation. Please try again.';
      }
      rethrow;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// 3. Resends an invitation link: POST /admin/invitations/{id}/resend
  Future<bool> resendInvitation(dynamic inviteId) async {
    _actionLoadingId = inviteId;
    notifyListeners();

    try {
      final success = await _service.resendInvitation(inviteId);
      if (success) {
        await fetchInvitations(isRefresh: true);
      }
      return success;
    } catch (e) {
      debugPrint('AdminInvitationController.resendInvitation error: $e');
      rethrow;
    } finally {
      _actionLoadingId = null;
      notifyListeners();
    }
  }

  /// 4. Cancels/revokes an invitation: DELETE /admin/invitations/{id}
  Future<bool> revokeInvitation(dynamic inviteId) async {
    _actionLoadingId = inviteId;
    notifyListeners();

    try {
      final success = await _service.revokeInvitation(inviteId);
      if (success) {
        _invitations.removeWhere((i) => i.id == inviteId);
      }
      return success;
    } catch (e) {
      debugPrint('AdminInvitationController.revokeInvitation error: $e');
      rethrow;
    } finally {
      _actionLoadingId = null;
      notifyListeners();
    }
  }
}
