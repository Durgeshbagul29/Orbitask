import 'package:flutter/foundation.dart';
import 'package:projectchat/core/error/app_exception.dart';
import 'package:projectchat/core/error/error_messages.dart';
import 'package:projectchat/features/personalization/models/role_model.dart';
import 'package:projectchat/features/personalization/services/admin_service.dart';

/// Controller managing Dynamic RBAC Roles, Capability Matrix, and Permission assignments
class RoleManagementController extends ChangeNotifier {
  final AdminService _service;

  RoleManagementController({AdminService? service})
      : _service = service ?? const AdminService();

  static final RoleManagementController instance = RoleManagementController();

  List<RoleModel> _roles = [];
  RoleModel? _selectedRole;

  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _isSaving = false;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedScope = 'all'; // 'all', 'system', 'project'

  // Getters
  List<RoleModel> get roles => List.unmodifiable(_roles);
  RoleModel? get selectedRole => _selectedRole;

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null && _errorMessage!.isNotEmpty;
  bool get hasData => _roles.isNotEmpty;

  String get searchQuery => _searchQuery;
  String get selectedScope => _selectedScope;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty || _selectedScope != 'all';

  // Statistics
  int get totalRoles => _roles.length;
  int get systemRolesCount =>
      _roles.where((r) => r.scope.toLowerCase() == 'system').length;
  int get projectRolesCount =>
      _roles.where((r) => r.scope.toLowerCase() == 'project').length;
  int get customRolesCount => _roles.where((r) => !r.isSystem).length;

  List<String> get availableScopes => const ['all', 'system', 'project'];

  /// Filtered roles list based on scope and search query
  List<RoleModel> get filteredRoles {
    final query = _searchQuery.trim().toLowerCase();
    final scopeFilter = _selectedScope.toLowerCase();

    return _roles.where((role) {
      if (scopeFilter != 'all' && role.scope.toLowerCase() != scopeFilter) {
        return false;
      }

      if (query.isNotEmpty) {
        final matchDisplay = role.displayName.toLowerCase().contains(query);
        final matchName = role.name.toLowerCase().contains(query);
        final matchDesc = role.description.toLowerCase().contains(query);
        if (!matchDisplay && !matchName && !matchDesc) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  void selectRole(RoleModel? role) {
    _selectedRole = role;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      notifyListeners();
    }
  }

  void setSelectedScope(String scope) {
    if (_selectedScope != scope) {
      _selectedScope = scope;
      notifyListeners();
    }
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedScope = 'all';
    notifyListeners();
  }

  /// 1. Fetches all roles from GET /admin/roles?scope=system|project
  Future<void> fetchRoles({bool isRefresh = false, String? scope}) async {
    if (_isLoading && !isRefresh) return;

    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await _service.getRoles(
        scope: scope ?? (_selectedScope != 'all' ? _selectedScope : null),
      );
      _roles = fetched;

      // Maintain or default selected role
      if (_selectedRole != null) {
        final currentId = _selectedRole!.id;
        final matching = _roles.where((r) => r.id == currentId);
        _selectedRole = matching.isNotEmpty ? matching.first : (_roles.isNotEmpty ? _roles.first : null);
      } else if (_roles.isNotEmpty) {
        _selectedRole = _roles.first;
      }

      _errorMessage = null;
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      debugPrint('RoleManagementController.fetchRoles error: $e');
      _errorMessage = ErrorMessages.unknown;
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// 2. Creates a custom role via POST /admin/roles
  Future<RoleModel?> createRole({
    required String displayName,
    required String name,
    String? description,
    String scope = 'system',
    String? color,
    List<String>? permissions,
    dynamic cloneRoleId,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _service.createRole(
        displayName: displayName,
        name: name,
        description: description,
        scope: scope,
        color: color,
        permissions: permissions,
        cloneRoleId: cloneRoleId,
      );

      if (created != null) {
        _roles.insert(0, created);
        _selectedRole = created;
      }
      return created;
    } on AppException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } catch (e) {
      debugPrint('RoleManagementController.createRole error: $e');
      _errorMessage = 'Failed to create role';
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// 3. Updates role profile via PUT /admin/roles/:id
  Future<RoleModel?> updateRoleProfile({
    required dynamic roleId,
    String? displayName,
    String? description,
    String? color,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _service.updateRole(
        roleId: roleId,
        displayName: displayName,
        description: description,
        color: color,
      );

      if (updated != null) {
        final idx = _roles.indexWhere((r) => r.id == roleId);
        if (idx != -1) {
          _roles[idx] = updated;
        }
        if (_selectedRole?.id == roleId) {
          _selectedRole = updated;
        }
      }
      return updated;
    } on AppException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } catch (e) {
      debugPrint('RoleManagementController.updateRoleProfile error: $e');
      _errorMessage = 'Failed to update role profile';
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// 4. Toggles a single permission on a role via POST /admin/roles/:id/toggle-permission
  Future<bool> togglePermissionOnRole({
    required dynamic roleId,
    required String permissionName,
    required bool granted,
  }) async {
    final idx = _roles.indexWhere((r) => r.id == roleId);
    if (idx == -1) return false;

    final targetRole = _roles[idx];
    final originalPermissions = List<String>.from(targetRole.permissions);
    final updatedPermissions = List<String>.from(targetRole.permissions);

    if (granted) {
      if (!updatedPermissions.any((p) => p.toLowerCase() == permissionName.toLowerCase())) {
        updatedPermissions.add(permissionName);
      }
    } else {
      updatedPermissions.removeWhere((p) => p.toLowerCase() == permissionName.toLowerCase());
    }

    // Optimistic update
    final optimisticRole = targetRole.copyWith(permissions: updatedPermissions);
    _roles[idx] = optimisticRole;
    if (_selectedRole?.id == roleId) {
      _selectedRole = optimisticRole;
    }
    notifyListeners();

    try {
      final success = await _service.toggleRolePermission(
        roleId: roleId,
        permissionName: permissionName,
        granted: granted,
      );
      if (!success) {
        // Rollback on failure
        _roles[idx] = targetRole.copyWith(permissions: originalPermissions);
        if (_selectedRole?.id == roleId) {
          _selectedRole = _roles[idx];
        }
        notifyListeners();
      }
      return success;
    } catch (e) {
      // Rollback on exception
      _roles[idx] = targetRole.copyWith(permissions: originalPermissions);
      if (_selectedRole?.id == roleId) {
        _selectedRole = _roles[idx];
      }
      notifyListeners();
      debugPrint('RoleManagementController.togglePermissionOnRole error: $e');
      rethrow;
    }
  }

  /// 5. Bulk syncs role permissions via POST /admin/roles/:id/sync-permissions
  Future<bool> bulkSyncPermissions({
    required dynamic roleId,
    required List<String> permissions,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _service.syncRolePermissions(
        roleId: roleId,
        permissions: permissions,
      );

      if (success) {
        final idx = _roles.indexWhere((r) => r.id == roleId);
        if (idx != -1) {
          _roles[idx] = _roles[idx].copyWith(permissions: permissions);
          if (_selectedRole?.id == roleId) {
            _selectedRole = _roles[idx];
          }
        }
      }
      return success;
    } on AppException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } catch (e) {
      debugPrint('RoleManagementController.bulkSyncPermissions error: $e');
      _errorMessage = 'Failed to sync permissions';
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// 6. Deletes a custom role via DELETE /admin/roles/:id
  Future<bool> deleteRole(dynamic roleId) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _service.deleteRole(roleId);
      if (success) {
        _roles.removeWhere((r) => r.id == roleId);
        if (_selectedRole?.id == roleId) {
          _selectedRole = _roles.isNotEmpty ? _roles.first : null;
        }
      }
      return success;
    } on AppException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } catch (e) {
      debugPrint('RoleManagementController.deleteRole error: $e');
      _errorMessage = 'Failed to delete role';
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
