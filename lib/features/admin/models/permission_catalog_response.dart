import 'permission_model.dart';

/// Response container for GET /admin/permissions
class PermissionCatalogResponse {
  final bool success;
  final String message;
  final List<PermissionModel> permissions;
  final Map<String, List<PermissionModel>> permissionsByCategory;

  const PermissionCatalogResponse({
    this.success = true,
    this.message = '',
    this.permissions = const [],
    this.permissionsByCategory = const {},
  });

  factory PermissionCatalogResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : (json['data'] is Map ? Map<String, dynamic>.from(json['data']) : <String, dynamic>{});

    final rawList = data['permissions'];
    final List<PermissionModel> parsedPermissions = [];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          parsedPermissions.add(PermissionModel.fromJson(item));
        } else if (item is Map) {
          parsedPermissions.add(PermissionModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    final rawByCategory = data['permissions_by_category'];
    final Map<String, List<PermissionModel>> parsedByCategory = {};

    if (rawByCategory is Map) {
      rawByCategory.forEach((key, val) {
        final catKey = key.toString().toLowerCase();
        if (val is List) {
          final list = <PermissionModel>[];
          for (final item in val) {
            if (item is Map<String, dynamic>) {
              list.add(PermissionModel.fromJson(item));
            } else if (item is Map) {
              list.add(PermissionModel.fromJson(Map<String, dynamic>.from(item)));
            }
          }
          parsedByCategory[catKey] = list;
        }
      });
    }

    // Gracefully fallback to grouping permissions array if permissions_by_category was missing or empty
    if (parsedByCategory.isEmpty && parsedPermissions.isNotEmpty) {
      for (final perm in parsedPermissions) {
        final cat = perm.category.isEmpty ? 'general' : perm.category.toLowerCase();
        parsedByCategory.putIfAbsent(cat, () => []).add(perm);
      }
    }

    // Ensure permissions list is populated if only permissions_by_category was provided
    if (parsedPermissions.isEmpty && parsedByCategory.isNotEmpty) {
      final seenIds = <int>{};
      for (final list in parsedByCategory.values) {
        for (final p in list) {
          if (seenIds.add(p.id)) {
            parsedPermissions.add(p);
          }
        }
      }
    }

    return PermissionCatalogResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      permissions: parsedPermissions,
      permissionsByCategory: parsedByCategory,
    );
  }
}
