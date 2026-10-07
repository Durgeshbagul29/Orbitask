import 'package:flutter/material.dart';

/// Model representing a project file attachment returned from:
/// GET {{baseUrl}}/files?project_id={{projectId}}
class ProjectFileModel {
  final int id;
  final int projectId;
  final int? uploadedBy;
  final int? messageId;
  final String name;
  final String path;
  final String mimeType;
  final int size;
  final String
      category; // 'audio', 'video', 'image', 'document', 'archive', etc.
  final String? createdAt;
  final String? updatedAt;
  final String url;
  final String fileUrl;
  final String filePath;
  final String downloadUrl;
  final String humanSize;
  final bool? isImageFlag;
  final bool? isPdfFlag;
  final bool? isTextFlag;
  final String? textContent;
  final FileUploaderModel? uploader;
  final FileProjectModel? project;

  const ProjectFileModel({
    required this.id,
    required this.projectId,
    this.uploadedBy,
    this.messageId,
    required this.name,
    required this.path,
    this.mimeType = '',
    this.size = 0,
    this.category = 'document',
    this.createdAt,
    this.updatedAt,
    this.url = '',
    this.fileUrl = '',
    this.filePath = '',
    this.downloadUrl = '',
    this.humanSize = '',
    this.isImageFlag,
    this.isPdfFlag,
    this.isTextFlag,
    this.textContent,
    this.uploader,
    this.project,
  });

  factory ProjectFileModel.fromJson(Map<String, dynamic> json) {
    FileUploaderModel? parsedUploader;
    if (json['uploader'] is Map<String, dynamic>) {
      parsedUploader = FileUploaderModel.fromJson(json['uploader']);
    } else if (json['uploaded_by'] is String &&
        (json['uploaded_by'] as String).isNotEmpty) {
      final nameStr = json['uploaded_by'] as String;
      parsedUploader = FileUploaderModel(
        id: 0,
        name: nameStr,
        initials: nameStr
            .trim()
            .split(' ')
            .map((e) => e.isNotEmpty ? e[0] : '')
            .take(2)
            .join()
            .toUpperCase(),
      );
    }

    return ProjectFileModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      projectId: json['project_id'] is int
          ? json['project_id']
          : int.tryParse(json['project_id']?.toString() ?? '0') ?? 0,
      uploadedBy: json['uploaded_by'] is int
          ? json['uploaded_by']
          : int.tryParse(json['uploaded_by']?.toString() ?? ''),
      messageId: json['message_id'] is int
          ? json['message_id']
          : int.tryParse(json['message_id']?.toString() ?? ''),
      name: json['name']?.toString() ??
          json['file_name']?.toString() ??
          json['original_name']?.toString() ??
          'Untitled File',
      path: json['path']?.toString() ?? '',
      mimeType: json['mime_type']?.toString() ?? json['mime']?.toString() ?? '',
      size: json['size'] is int
          ? json['size']
          : int.tryParse(json['size']?.toString() ?? '0') ?? 0,
      category: json['category']?.toString().toLowerCase().trim() ?? 'document',
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      url: json['url']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? '',
      filePath: json['file_path']?.toString() ?? '',
      downloadUrl: json['download_url']?.toString() ?? '',
      humanSize: json['human_size']?.toString() ?? '',
      isImageFlag: json['is_image'] == true,
      isPdfFlag: json['is_pdf'] == true,
      isTextFlag: json['is_text'] == true,
      textContent: json['text_content']?.toString(),
      uploader: parsedUploader,
      project: json['project'] is Map<String, dynamic>
          ? FileProjectModel.fromJson(json['project'])
          : null,
    );
  }

  /// Best resolved preview/download URL
  String get resolvedUrl {
    if (fileUrl.isNotEmpty) return fileUrl;
    if (url.isNotEmpty) return url;
    if (filePath.isNotEmpty) return filePath;
    if (path.isNotEmpty) return path;
    if (downloadUrl.isNotEmpty) return downloadUrl;
    return '';
  }

  /// Formatted size string
  String get formattedSize {
    if (humanSize.isNotEmpty) return humanSize;
    if (size <= 0) return '0 B';
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// File extension in uppercase (e.g. "PDF", "PNG", "WEBM")
  String get extension {
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < name.length - 1) {
      return name.substring(dotIndex + 1).toUpperCase();
    }
    return category.toUpperCase();
  }

  /// Clean file extension in lowercase
  String get extLower => extension.toLowerCase();

  // Type checks
  bool get isImage {
    if (isImageFlag == true) return true;
    final ext = extLower;
    final mime = mimeType.toLowerCase();
    return category == 'image' ||
        mime.startsWith('image/') ||
        ['png', 'jpg', 'jpeg', 'gif', 'webp', 'bmp', 'svg'].contains(ext);
  }

  bool get isAudio {
    final ext = extLower;
    final mime = mimeType.toLowerCase();
    return category == 'audio' ||
        mime.startsWith('audio/') ||
        ['mp3', 'wav', 'ogg', 'm4a', 'aac', 'flac', 'opus', 'webm']
                .contains(ext) &&
            !isVideo;
  }

  bool get isVideo {
    final ext = extLower;
    final mime = mimeType.toLowerCase();
    return category == 'video' ||
        mime.startsWith('video/') ||
        ['mp4', 'mov', 'avi', 'mkv', 'flv'].contains(ext);
  }

  bool get isPdf {
    if (isPdfFlag == true) return true;
    final ext = extLower;
    final mime = mimeType.toLowerCase();
    return ext == 'pdf' || mime.contains('pdf');
  }

  bool get isText {
    if (isTextFlag == true) return true;
    final ext = extLower;
    final mime = mimeType.toLowerCase();
    return ['txt', 'md', 'json', 'log', 'xml', 'csv', 'yaml', 'yml']
            .contains(ext) ||
        mime.startsWith('text/') ||
        (textContent != null && textContent!.isNotEmpty);
  }

  bool get isArchive {
    final ext = extLower;
    final mime = mimeType.toLowerCase();
    return category == 'archive' ||
        ['zip', 'rar', '7z', 'tar', 'gz', 'bz2'].contains(ext) ||
        mime.contains('zip') ||
        mime.contains('compressed');
  }

  bool get isSpreadsheet {
    final ext = extLower;
    return ['xls', 'xlsx', 'csv', 'ods'].contains(ext) ||
        mimeType.contains('excel') ||
        mimeType.contains('spreadsheet');
  }

  bool get isWordDoc {
    final ext = extLower;
    return ['doc', 'docx', 'odt', 'rtf'].contains(ext) ||
        mimeType.contains('word');
  }

  bool get isPresentation {
    final ext = extLower;
    return ['ppt', 'pptx', 'odp'].contains(ext) ||
        mimeType.contains('presentation') ||
        mimeType.contains('powerpoint');
  }

  bool get isCode {
    final ext = extLower;
    return [
      'dart',
      'js',
      'ts',
      'html',
      'css',
      'json',
      'py',
      'java',
      'cpp',
      'c',
      'php',
      'sql',
      'xml',
      'yaml',
      'yml'
    ].contains(ext);
  }

  bool get isDocument {
    return isPdf ||
        isSpreadsheet ||
        isWordDoc ||
        isPresentation ||
        category == 'document';
  }

  /// Normalized filter category
  String get filterCategory {
    if (isImage) return 'image';
    if (isAudio) return 'audio';
    if (isVideo) return 'video';
    if (isArchive) return 'archive';
    if (isDocument) return 'document';
    return 'other';
  }

  /// Vibrant accent color representing the file type
  Color get typeColor {
    if (isPdf) return const Color(0xFFEF4444); // Crimson / Red
    if (isSpreadsheet) return const Color(0xFF10B981); // Emerald / Green
    if (isWordDoc) return const Color(0xFF2563EB); // Royal Blue
    if (isPresentation) return const Color(0xFFF97316); // Orange
    if (isImage) return const Color(0xFF6366F1); // Indigo
    if (isAudio) return const Color(0xFF8B5CF6); // Violet / Purple
    if (isVideo) return const Color(0xFFEC4899); // Pink / Rose
    if (isArchive) return const Color(0xFFF59E0B); // Amber
    if (isCode) return const Color(0xFF06B6D4); // Cyan
    return const Color(0xFF64748B); // Slate
  }

  /// Appropriate icon for this file type
  IconData get typeIcon {
    if (isPdf) return Icons.picture_as_pdf_rounded;
    if (isSpreadsheet) return Icons.table_chart_rounded;
    if (isWordDoc) return Icons.article_rounded;
    if (isPresentation) return Icons.slideshow_rounded;
    if (isImage) return Icons.image_rounded;
    if (isAudio) return Icons.graphic_eq_rounded;
    if (isVideo) return Icons.play_circle_rounded;
    if (isArchive) return Icons.folder_zip_rounded;
    if (isCode) return Icons.code_rounded;
    return Icons.insert_drive_file_rounded;
  }

  /// Human-friendly display label (e.g. "PDF Document", "Audio Recording")
  String get typeLabel {
    if (isPdf) return 'PDF Document';
    if (isSpreadsheet) return 'Spreadsheet';
    if (isWordDoc) return 'Word Document';
    if (isPresentation) return 'Presentation';
    if (isImage) return '$extension Image';
    if (isAudio) return 'Audio Note';
    if (isVideo) return 'Video File';
    if (isArchive) return 'ZIP Archive';
    if (isCode) return 'Source Code';
    return '$extension File';
  }

  /// Formatted upload date
  String get formattedDate {
    if (createdAt == null || createdAt!.isEmpty) return '';
    try {
      final dt = DateTime.parse(createdAt!).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);

      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';

      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      final month = months[dt.month - 1];
      if (dt.year == now.year) {
        return '$month ${dt.day}';
      }
      return '$month ${dt.day}, ${dt.year}';
    } catch (_) {
      return createdAt ?? '';
    }
  }
}

/// Model representing the uploader user metadata in files API
class FileUploaderModel {
  final int id;
  final String name;
  final String? avatarColor;
  final String? avatarPath;
  final String? initials;
  final String? avatarUrl;
  final String? username;

  const FileUploaderModel({
    required this.id,
    required this.name,
    this.avatarColor,
    this.avatarPath,
    this.initials,
    this.avatarUrl,
    this.username,
  });

  factory FileUploaderModel.fromJson(Map<String, dynamic> json) {
    return FileUploaderModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Unknown User',
      avatarColor: json['avatar_color']?.toString(),
      avatarPath: json['avatar_path']?.toString(),
      initials: json['initials']?.toString() ??
          (json['name'] != null && json['name'].toString().isNotEmpty
              ? json['name']
                  .toString()
                  .trim()
                  .split(' ')
                  .map((e) => e.isNotEmpty ? e[0] : '')
                  .take(2)
                  .join()
                  .toUpperCase()
              : 'U'),
      avatarUrl: json['avatar_url']?.toString(),
      username: json['username']?.toString(),
    );
  }

  Color get parsedAvatarColor {
    if (avatarColor != null && avatarColor!.isNotEmpty) {
      try {
        final hex = avatarColor!.replaceAll('#', '');
        return Color(int.parse('FF$hex', radix: 16));
      } catch (_) {}
    }
    return const Color(0xFF6D5BD0);
  }
}

/// Model representing the project metadata in files API
class FileProjectModel {
  final int id;
  final String name;
  final String? color;

  const FileProjectModel({
    required this.id,
    required this.name,
    this.color,
  });

  factory FileProjectModel.fromJson(Map<String, dynamic> json) {
    return FileProjectModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Untitled Project',
      color: json['color']?.toString(),
    );
  }

  Color get parsedColor {
    if (color != null && color!.isNotEmpty) {
      try {
        final hex = color!.replaceAll('#', '');
        return Color(int.parse('FF$hex', radix: 16));
      } catch (_) {}
    }
    return const Color(0xFF00B8A9);
  }
}

/// API Response envelope for GET {{baseUrl}}/files
class ProjectFileListResponse {
  final bool success;
  final String message;
  final List<ProjectFileModel> data;

  const ProjectFileListResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ProjectFileListResponse.fromJson(Map<String, dynamic> json) {
    final list = <ProjectFileModel>[];
    if (json['data'] is List) {
      for (final item in json['data'] as List) {
        if (item is Map<String, dynamic>) {
          list.add(ProjectFileModel.fromJson(item));
        }
      }
    }
    return ProjectFileListResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: list,
    );
  }
}
