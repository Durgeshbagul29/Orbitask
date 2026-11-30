import 'package:flutter/foundation.dart';
import 'package:projectchat/core/config/api_endpoints.dart';
import 'package:projectchat/features/project/models/media_download_state.dart';
import 'package:projectchat/features/project/services/media_download_service.dart';
import '../../../core/network/api_client.dart';
import '../models/project_file_model.dart';
/// Service executing Files & Documents API operations
class FileService {
  final MediaDownloadService _downloadService;

  FileService({MediaDownloadService? downloadService})
      : _downloadService = downloadService ?? MediaDownloadService();

  /// Fetches files optionally filtered by projectId:
  /// GET {{baseUrl}}/files?project_id={{projectId}}
  /// If [projectId] is null or 'all', calls GET {{baseUrl}}/files
  Future<List<ProjectFileModel>> getFiles({
    dynamic projectId,
    List<dynamic>? fallbackProjectIds,
  }) async {
    final hasProject = projectId != null &&
        projectId.toString().isNotEmpty &&
        projectId.toString().toLowerCase() != 'all';

    final endpoint = hasProject
        ? ApiEndpoints.files(projectId: projectId)
        : ApiEndpoints.files();

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('📁 [FileService] GET FILES API REQUEST');
    debugPrint('🌐 Method & URL: GET $endpoint');
    debugPrint(
        '🏷️ Project Filter: ${hasProject ? "Project ID: $projectId" : "All Projects"}');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final response = ProjectFileListResponse.fromJson(responseMap);

      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('✅ [FileService] GET FILES API SUCCESS');
      debugPrint(
          '📥 Status: ${responseMap['success']} | Message: "${responseMap['message']}"');
      debugPrint('📊 Total Files Retrieved: ${response.data.length}');
      for (int i = 0; i < response.data.length && i < 5; i++) {
        final f = response.data[i];
        debugPrint(
            '   • [#${f.id}] "${f.name}" (${f.formattedSize}, ${f.category}, project: ${f.project?.name ?? f.projectId})');
      }
      if (response.data.length > 5) {
        debugPrint('   • ... and ${response.data.length - 5} more files');
      }
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      return response.data;
    } catch (e) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [FileService] GET FILES API FAILED: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      // If "All Projects" failed (backend missing accessibleProjectIds method) and we have project IDs:
      if (!hasProject &&
          fallbackProjectIds != null &&
          fallbackProjectIds.isNotEmpty) {
        try {
          debugPrint(
              '🔄 [FileService] Gracefully falling back to aggregating files across ${fallbackProjectIds.length} accessible projects in parallel...');
          final results = await Future.wait(
            fallbackProjectIds.map((pid) => getFiles(projectId: pid)
                .catchError((_) => <ProjectFileModel>[])),
          );
          final seen = <int>{};
          final merged = <ProjectFileModel>[];
          for (final list in results) {
            for (final item in list) {
              if (seen.add(item.id)) {
                merged.add(item);
              }
            }
          }
          debugPrint(
              '✅ [FileService] Aggregation successful: ${merged.length} files aggregated across projects');
          return merged;
        } catch (fallbackError) {
          debugPrint(
              '⚠️ [FileService] Fallback aggregation failed: $fallbackError');
        }
      }

      rethrow;
    }
  }

  /// Fetches complete file metadata and details:
  /// GET {{baseUrl}}/files/{{fileId}}
  Future<ProjectFileModel> getFileDetails(dynamic fileId) async {
    final endpoint = ApiEndpoints.fileDetails(fileId);

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('📄 [FileService] GET FILE DETAILS API REQUEST');
    debugPrint('🌐 Method & URL: GET $endpoint');
    debugPrint('🔢 File ID: $fileId');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final responseMap = await ApiClient.get(endpoint, requiresAuth: true);
      final dataMap = responseMap['data'] as Map<String, dynamic>;
      final file = ProjectFileModel.fromJson(dataMap);

      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('✅ [FileService] GET FILE DETAILS API SUCCESS');
      debugPrint(
          '📥 Status: ${responseMap['success']} | Message: "${responseMap['message']}"');
      debugPrint('📄 File Details:');
      debugPrint('   • ID: ${file.id}');
      debugPrint('   • Name: "${file.name}"');
      debugPrint('   • Category: ${file.category} | MIME: ${file.mimeType}');
      debugPrint('   • Size: ${file.formattedSize} (${file.size} bytes)');
      debugPrint(
          '   • Flags: is_image=${file.isImage}, is_pdf=${file.isPdf}, is_text=${file.isText}');
      debugPrint('   • Uploaded By: ${file.uploader?.name ?? "N/A"}');
      debugPrint('   • Download URL: ${file.downloadUrl}');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      return file;
    } catch (e) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [FileService] GET FILE DETAILS API FAILED: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    }
  }

  /// Downloads file to local disk with progress tracking:
  /// GET {{baseUrl}}/files/{{fileId}}/download
  Future<String?> downloadFile(ProjectFileModel file) async {
    final fileKey = 'file_${file.id}';
    final targetUrl = file.resolvedUrl;

    if (targetUrl.isEmpty) {
      throw Exception('No valid download URL available for this file.');
    }

    final downloadUrl =
        file.downloadUrl.isNotEmpty ? file.downloadUrl : targetUrl;
    final mediaType = _mapCategoryToMediaType(file);

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('⬇️ [FileService] DOWNLOAD FILE API REQUEST');
    debugPrint('🌐 Download URL: $downloadUrl');
    debugPrint(
        '📦 Target File: [#${file.id}] "${file.name}" (${file.formattedSize})');
    debugPrint('📂 Storage Category: $mediaType');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final downloadedPath = await _downloadService.downloadMedia(
        url: downloadUrl,
        messageId: fileKey,
        type: mediaType,
        originalFileName: file.name,
        mimeType: file.mimeType,
      );

      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('✅ [FileService] DOWNLOAD FILE SUCCESS');
      debugPrint('💾 Saved to Local Path: $downloadedPath');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      return downloadedPath;
    } catch (e) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [FileService] DOWNLOAD FILE FAILED: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    }
  }

  /// Checks if file is already cached locally on device
  Future<String?> getLocalPath(ProjectFileModel file) async {
    final fileKey = 'file_${file.id}';
    final mediaType = _mapCategoryToMediaType(file);

    return await _downloadService.getLocalMediaPath(
      messageId: fileKey,
      type: mediaType,
      originalFileName: file.name,
      mimeType: file.mimeType,
      url: file.resolvedUrl,
    );
  }

  /// Maps [ProjectFileModel] to chat [MediaType] for proper folder storage
  MediaType _mapCategoryToMediaType(ProjectFileModel file) {
    if (file.isImage) return MediaType.image;
    if (file.isAudio) return MediaType.voice;
    return MediaType.document;
  }

  /// Uploads a file via multipart/form-data:
  /// POST {{baseUrl}}/files
  /// Fields: project_id, category
  /// Files: files[], file
  Future<ProjectFileModel> uploadFile({
    required dynamic projectId,
    required String filePath,
    String? category,
    String? mimeType,
  }) async {
    final endpoint = ApiEndpoints.files();

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('📤 [FileService] UPLOAD FILE API REQUEST');
    debugPrint('🌐 Method & URL: POST $endpoint');
    debugPrint('📁 Project ID: $projectId');
    debugPrint('📂 Category: $category');
    debugPrint('📄 File Path: $filePath');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final fields = <String, String>{
        'project_id': projectId.toString(),
      };
      if (category != null && category.isNotEmpty) {
        fields['category'] = category;
      }

      // Attach as both 'files[]' (backend array requirement) and 'file' (direct field alias)
      final files = <String, String>{
        'files[]': filePath,
        'file': filePath,
      };

      final responseMap = await ApiClient.postMultipart(
        endpoint,
        fields: fields,
        files: files,
        mimeType: mimeType,
        requiresAuth: true,
      );

      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('✅ [FileService] UPLOAD FILE API SUCCESS');
      debugPrint(
          '📥 Status: ${responseMap['success']} | Message: "${responseMap['message']}"');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      final rawData = responseMap['data'];
      if (rawData is List && rawData.isNotEmpty) {
        return ProjectFileModel.fromJson(rawData.first as Map<String, dynamic>);
      } else if (rawData is Map<String, dynamic>) {
        return ProjectFileModel.fromJson(rawData);
      } else {
        throw const FormatException(
            'Invalid server response format for uploaded file.');
      }
    } catch (e) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [FileService] UPLOAD FILE API FAILED: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    }
  }

  /// Deletes a file by ID:
  /// DELETE {{baseUrl}}/files/{{fileId}}
  Future<bool> deleteFile(dynamic fileId) async {
    final endpoint = ApiEndpoints.fileDetails(fileId);

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('🗑️ [FileService] DELETE FILE API REQUEST');
    debugPrint('🌐 Method & URL: DELETE $endpoint');
    debugPrint('🔢 File ID: $fileId');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final responseMap = await ApiClient.delete(endpoint, requiresAuth: true);

      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('✅ [FileService] DELETE FILE API SUCCESS');
      debugPrint(
          '📥 Status: ${responseMap['success']} | Message: "${responseMap['message']}"');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      return responseMap['success'] == true;
    } catch (e) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ [FileService] DELETE FILE API FAILED: $e');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      rethrow;
    }
  }
}
