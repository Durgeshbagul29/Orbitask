/// Permission Model matching GET /admin/permissions API payload
class PermissionModel {
  final int id;
  final String name;
  final String displayName;
  final String category;
  final String description;
  final String scope; // system, project, both
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PermissionModel({
    required this.id,
    required this.name,
    required this.displayName,
    required this.category,
    required this.description,
    required this.scope,
    this.createdAt,
    this.updatedAt,
  });

  factory PermissionModel.fromJson(Map<String, dynamic> json) {
    return PermissionModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? json['name']?.toString() ?? '',
      category: json['category']?.toString().toLowerCase() ?? 'general',
      description: json['description']?.toString() ?? '',
      scope: json['scope']?.toString().toLowerCase() ?? 'both',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'display_name': displayName,
      'category': category,
      'description': description,
      'scope': scope,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
