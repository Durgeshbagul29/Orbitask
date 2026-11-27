import 'package:flutter/foundation.dart';
import 'package:sarachat/core/error/app_exception.dart';
import 'package:sarachat/core/error/error_messages.dart';
import 'package:sarachat/features/admin/models/permission_model.dart';
import 'package:sarachat/features/admin/models/permission_catalog_response.dart';
import 'package:sarachat/features/admin/services/admin_service.dart';

/// Controller managing Permission Catalog state, API fetching, filtering, search, and category expansion
class PermissionCatalogController extends ChangeNotifier {
  final AdminService _service;

  PermissionCatalogController({AdminService? service})
      : _service = service ?? const AdminService();

  static final PermissionCatalogController instance =
      PermissionCatalogController();

  List<PermissionModel> _permissions = [];
  Map<String, List<PermissionModel>> _permissionsByCategory = {};

  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedCategory = 'all'; // 'all' or lowercase category identifier
  String _selectedScope = 'all'; // 'all', 'system', 'project', 'both'

  final Set<String> _expandedCategories = {};
  bool _initializedExpansion = false;

  // Getters
  List<PermissionModel> get permissions => List.unmodifiable(_permissions);
  Map<String, List<PermissionModel>> get permissionsByCategory =>
      Map.unmodifiable(_permissionsByCategory);

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null && _errorMessage!.isNotEmpty;
  bool get hasData => _permissions.isNotEmpty;

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedScope => _selectedScope;

  bool isCategoryExpanded(String category) =>
      _expandedCategories.contains(category.toLowerCase());

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != 'all' ||
      _selectedScope != 'all';

  // Statistics calculated dynamically from the API response
  int get totalPermissions => _permissions.length;

  int get totalCategories => _permissionsByCategory.keys.length;

  int get systemScopeCount => _permissions
      .where((p) => p.scope.toLowerCase() == 'system')
      .length;

  int get projectScopeCount => _permissions
      .where((p) => p.scope.toLowerCase() == 'project')
      .length;

  int get bothScopeCount => _permissions
      .where((p) => p.scope.toLowerCase() == 'both')
      .length;

  /// Dynamic list of available category keys from API response
  List<String> get availableCategories {
    final cats = _permissionsByCategory.keys.toList();
    cats.sort((a, b) => a.compareTo(b));
    return cats;
  }

  /// Available scope filter options
  List<String> get availableScopes => const ['all', 'system', 'project', 'both'];

  /// Filtered flat permissions matching search, category filter, and scope filter
  List<PermissionModel> get filteredPermissions {
    final query = _searchQuery.trim().toLowerCase();
    final catFilter = _selectedCategory.toLowerCase();
    final scopeFilter = _selectedScope.toLowerCase();

    return _permissions.where((perm) {
      // Scope match
      if (scopeFilter != 'all' && perm.scope.toLowerCase() != scopeFilter) {
        return false;
      }

      // Category match
      if (catFilter != 'all' && perm.category.toLowerCase() != catFilter) {
        return false;
      }

      // Search match
      if (query.isNotEmpty) {
        final matchDisplayName =
            perm.displayName.toLowerCase().contains(query);
        final matchName = perm.name.toLowerCase().contains(query);
        final matchDesc = perm.description.toLowerCase().contains(query);
        final matchCat = perm.category.toLowerCase().contains(query);

        if (!matchDisplayName && !matchName && !matchDesc && !matchCat) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  /// Filtered permissions organized by category
  Map<String, List<PermissionModel>> get filteredPermissionsByCategory {
    final filtered = filteredPermissions;
    final Map<String, List<PermissionModel>> grouped = {};

    for (final perm in filtered) {
      final cat = perm.category.isNotEmpty ? perm.category.toLowerCase() : 'general';
      grouped.putIfAbsent(cat, () => []).add(perm);
    }

    return grouped;
  }

  /// Fetches permissions from GET /admin/permissions?scope=system|project|both
  Future<void> fetchPermissions({bool isRefresh = false, String? scope}) async {
    if (_isLoading && !isRefresh) return;

    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getPermissions(
        scope: scope ?? (_selectedScope != 'all' ? _selectedScope : null),
      );
      _permissions = response.permissions;
      _permissionsByCategory = response.permissionsByCategory;

      // Categories start collapsed by default so user can manually expand them
      if (!_initializedExpansion) {
        _expandedCategories.clear();
        _initializedExpansion = true;
      }

      _errorMessage = null;
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      debugPrint('PermissionCatalogController.fetchPermissions error: $e');
      _errorMessage = ErrorMessages.unknown;
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      notifyListeners();
    }
  }

  void setSelectedCategory(String category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      notifyListeners();
    }
  }

  void setSelectedScope(String scope) {
    if (_selectedScope != scope) {
      _selectedScope = scope;
      notifyListeners();
    }
  }

  void toggleCategoryExpanded(String category) {
    final lower = category.toLowerCase();
    if (_expandedCategories.contains(lower)) {
      _expandedCategories.remove(lower);
    } else {
      _expandedCategories.add(lower);
    }
    notifyListeners();
  }

  void expandAllCategories() {
    _expandedCategories.addAll(
        _permissionsByCategory.keys.map((c) => c.toLowerCase()));
    notifyListeners();
  }

  void collapseAllCategories() {
    _expandedCategories.clear();
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = 'all';
    _selectedScope = 'all';
    notifyListeners();
  }
}
