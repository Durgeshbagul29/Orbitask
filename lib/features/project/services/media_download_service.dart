import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:projectchat/core/config/api_endpoints.dart';
import '../../../core/storage/auth_storage.dart';
import '../models/media_download_state.dart';
import 'media_storage_service.dart';
import 'media_permission_service.dart';

/// Legacy download status enum for backward compatibility
enum DownloadStatus { idle, downloading, done, error }

/// Legacy download result model for backward compatibility
class DownloadResult {
  final DownloadStatus status;
  final String? localPath;
  final String? errorMessage;

  const DownloadResult({
    required this.status,
    this.localPath,
    this.errorMessage,
  });
}

/// Production-ready WhatsApp-style media download service with:
/// - Deterministic stable filename generation (message_<id>.<ext>)
/// - Temporary download verification (.message_<id>.<ext>.download -> verify -> atomic rename)
/// - Duplicate download prevention via active task tracking
/// - Automatic URL resolution (full URL and relative backend paths)
/// - Persistent local-file detection and reactive ValueNotifiers
/// - Safe authenticated streaming (never logs Bearer tokens)
class MediaDownloadService {
  // Singleton instance
  static final MediaDownloadService _instance =
      MediaDownloadService._internal();
  factory MediaDownloadService() => _instance;
  MediaDownloadService._internal();

  /// Active download futures to prevent redundant concurrent downloads for the same message
  static final Map<String, Future<String?>> _activeDownloads = {};

  /// Reactive notifiers for each messageId so UI updates seamlessly
  static final Map<String, ValueNotifier<MediaDownloadState>> _notifiers = {};

  /// Cancellation flags per messageId
  static final Map<String, bool> _cancellations = {};

  /// Returns (or creates) a reactive [ValueNotifier] for [messageId].
  static ValueNotifier<MediaDownloadState> getNotifier(String messageId) {
    return _notifiers.putIfAbsent(
      messageId,
      () => ValueNotifier<MediaDownloadState>(
        MediaDownloadState(
          messageId: messageId,
          state: MediaState.remote,
          progress: 0.0,
        ),
      ),
    );
  }

  /// Cancels an in-flight download for [messageId].
  static void cancelDownload(String messageId) {
    _cancellations[messageId] = true;
  }

  /// Instance method for backward-compatibility
  void cancel() {}

  /// Resolves any relative attachment path or URL against the backend domain.
  /// Handles `/storage/...`, `storage/...`, `attachments/...`, or full `https://...` URLs.
  static String resolveMediaUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final domain = ApiConfig.domain.endsWith('/')
        ? ApiConfig.domain.substring(0, ApiConfig.domain.length - 1)
        : ApiConfig.domain;

    if (trimmed.startsWith('/')) {
      return '$domain$trimmed';
    }
    return '$domain/$trimmed';
  }

  /// Checks if a file for [messageId] exists locally and has size > 0.
  Future<bool> isMediaDownloaded({
    required String messageId,
    required MediaType type,
    String? originalFileName,
    String? mimeType,
    String? url,
  }) async {
    final path = await getLocalMediaPath(
      messageId: messageId,
      type: type,
      originalFileName: originalFileName,
      mimeType: mimeType,
      url: url,
    );
    return path != null;
  }

  /// Returns the verified local path if the file exists on disk, otherwise null.
  Future<String?> getLocalMediaPath({
    required String messageId,
    required MediaType type,
    String? originalFileName,
    String? mimeType,
    String? url,
  }) async {
    final verified = await MediaStorageService.checkExistingLocalFile(
      messageId: messageId,
      type: type,
      originalFileName: originalFileName,
      mimeType: mimeType,
      url: url,
    );

    if (verified != null) {
      // Update notifier to downloaded state
      final notifier = getNotifier(messageId);
      if (notifier.value.state != MediaState.downloaded ||
          notifier.value.localPath != verified) {
        notifier.value = MediaDownloadState(
          messageId: messageId,
          state: MediaState.downloaded,
          progress: 1.0,
          localPath: verified,
        );
      }
      return verified;
    }

    return null;
  }

  /// Static helper for backward-compatibility
  static Future<String?> getExistingLocalPath({
    required String url,
    String? mimeType,
    String? fileName,
    MediaType? category,
    String? messageId,
  }) async {
    final cat = category ??
        MediaStorageService.categoryFor(mimeType: mimeType, fileName: fileName);
    final msgId = messageId ?? _extractMessageIdFromUrl(url);

    return MediaDownloadService().getLocalMediaPath(
      messageId: msgId,
      type: cat,
      originalFileName: fileName,
      mimeType: mimeType,
      url: url,
    );
  }

  /// Opens a local file with the system default viewer app.
  static Future<OpenResult> openFile(String path, {String? mimeType}) async {
    try {
      if (!File(path).existsSync()) {
        return OpenResult(
          type: ResultType.fileNotFound,
          message: 'Local file does not exist on disk.',
        );
      }
      return await OpenFilex.open(path, type: mimeType);
    } catch (e) {
      debugPrint('[MediaDownload] openFile error: $e');
      return OpenResult(
        type: ResultType.error,
        message: 'Could not open file: $e',
      );
    }
  }

  /// Downloads remote media with WhatsApp-style verified flow.
  ///
  /// Steps:
  /// 1. Reuses existing local file if verified.
  /// 2. Deduplicates concurrent requests for the same messageId.
  /// 3. Downloads to `.message_<id>.<ext>.download` temporary file.
  /// 4. Verifies HTTP status 200..299, temp file existence, and size > 0.
  /// 5. Atomically renames temp file to `message_<id>.<ext>`.
  /// 6. Verifies final file exists and size > 0.
  /// 7. Persists local path mapping.
  /// 8. Returns verified local path.
  Future<String?> downloadMedia({
    required String url,
    required String messageId,
    required MediaType type,
    String? originalFileName,
    String? mimeType,
    void Function(double progress)? onProgress,
    bool openAfter = false,
    BuildContext? context,
  }) async {
    if (url.trim().isEmpty) {
      _emitError(messageId, 'Missing or empty media URL.');
      return null;
    }

    // 1. Android permission check (Android ≤ 9 only) before async gaps
    if (context != null && context.mounted) {
      final outcome = await MediaPermissionService.requestStorageWrite(context);
      if (outcome == PermissionOutcome.permanentlyDenied) {
        if (context.mounted) {
          await MediaPermissionService.showPermanentlyDeniedDialog(
            context,
            feature: 'storage',
          );
        }
        _emitError(messageId, 'Storage permission was permanently denied.');
        return null;
      }
      if (outcome == PermissionOutcome.denied) {
        _emitError(messageId, 'Storage permission denied.');
        return null;
      }
    }

    // 2. Check if already downloaded and verified on disk
    final existing = await getLocalMediaPath(
      messageId: messageId,
      type: type,
      originalFileName: originalFileName,
      mimeType: mimeType,
      url: url,
    );
    if (existing != null) {
      debugPrint(
          '[MediaDownload] Local file already verified for message $messageId');
      if (openAfter) await openFile(existing, mimeType: mimeType);
      return existing;
    }

    // 3. Prevent duplicate concurrent downloads for the same message
    if (_activeDownloads.containsKey(messageId)) {
      debugPrint(
          '[MediaDownload] Download already in progress for message $messageId — attaching to existing task');
      return await _activeDownloads[messageId];
    }

    // Wrap execution in an active task future
    final completer = Completer<String?>();
    _activeDownloads[messageId] = completer.future;

    try {
      final result = await _executeDownload(
        url: url,
        messageId: messageId,
        type: type,
        originalFileName: originalFileName,
        mimeType: mimeType,
        onProgress: onProgress,
        openAfter: openAfter,
      );
      completer.complete(result);
      return result;
    } catch (e) {
      completer.complete(null);
      return null;
    } finally {
      _activeDownloads.remove(messageId);
    }
  }

  /// Internal download execution pipeline
  Future<String?> _executeDownload({
    required String url,
    required String messageId,
    required MediaType type,
    String? originalFileName,
    String? mimeType,
    void Function(double progress)? onProgress,
    bool openAfter = false,
  }) async {
    final notifier = getNotifier(messageId);
    _cancellations[messageId] = false;

    // Resolve URL
    final resolvedUrl = resolveMediaUrl(url);
    Uri uri;
    try {
      uri = Uri.parse(resolvedUrl);
      if (!uri.hasScheme || uri.host.isEmpty) {
        throw FormatException('Invalid media URL host: $resolvedUrl');
      }
    } catch (e) {
      _emitError(messageId, 'Invalid media URL: $e');
      return null;
    }

    debugPrint(
        '[MediaDownload] Media URL resolved successfully for message $messageId');

    // Set initial downloading state
    notifier.value = MediaDownloadState(
      messageId: messageId,
      state: MediaState.downloading,
      progress: 0.0,
    );
    onProgress?.call(0.0);

    final tempPath = await MediaStorageService.getTempPath(
      messageId: messageId,
      type: type,
      originalFileName: originalFileName,
      mimeType: mimeType,
      url: url,
    );

    final finalPath = await MediaStorageService.getFinalPath(
      messageId: messageId,
      type: type,
      originalFileName: originalFileName,
      mimeType: mimeType,
      url: url,
    );

    debugPrint('[MediaDownload] Download started for message $messageId');

    // Ensure temp file parent directory exists
    final tempFile = File(tempPath);
    if (!tempFile.parent.existsSync()) {
      tempFile.parent.createSync(recursive: true);
    }
    // Delete any stale temp file
    if (tempFile.existsSync()) {
      tempFile.deleteSync();
    }

    try {
      final headers = <String, String>{
        'Accept': '*/*',
      };

      // Safely attach token without logging
      final token = AuthStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final request = http.Request('GET', uri)..headers.addAll(headers);
      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 120));

      if (streamedResponse.statusCode < 200 ||
          streamedResponse.statusCode >= 300) {
        _cleanFile(tempPath);
        _emitError(
          messageId,
          'Server returned status code ${streamedResponse.statusCode}',
        );
        return null;
      }

      final totalBytes = streamedResponse.contentLength ?? 0;
      int receivedBytes = 0;

      final IOSink sink = tempFile.openWrite();

      try {
        await for (final chunk in streamedResponse.stream) {
          if (_cancellations[messageId] == true) {
            await sink.close();
            _cleanFile(tempPath);
            _emitError(messageId, 'Download cancelled.');
            return null;
          }

          sink.add(chunk);
          receivedBytes += chunk.length;

          if (totalBytes > 0) {
            final progress = (receivedBytes / totalBytes).clamp(0.0, 1.0);
            notifier.value = MediaDownloadState(
              messageId: messageId,
              state: MediaState.downloading,
              progress: progress,
            );
            onProgress?.call(progress);
          }
        }

        await sink.flush();
      } finally {
        await sink.close();
      }

      // ─── Step 6: Verify Download Completed Successfully ───────────────────
      if (!tempFile.existsSync() || tempFile.lengthSync() <= 0) {
        _cleanFile(tempPath);
        _emitError(
            messageId, 'Download verification failed: 0 bytes received.');
        return null;
      }

      debugPrint(
          '[MediaDownload] Download completed for message $messageId (${tempFile.lengthSync()} bytes)');

      // ─── Step 7: Atomic Move/Rename to Final Path ──────────────────────────
      final finalFile = File(finalPath);
      if (finalFile.existsSync()) {
        try {
          finalFile.deleteSync();
        } catch (_) {}
      }

      try {
        tempFile.renameSync(finalPath);
      } catch (_) {
        // Fallback for cross-device mount rename
        final bytes = tempFile.readAsBytesSync();
        finalFile.writeAsBytesSync(bytes, flush: true);
        _cleanFile(tempPath);
      }

      // ─── Step 8: Verify Final File on Disk ────────────────────────────────
      if (!MediaStorageService.isFileValid(finalPath)) {
        _cleanFile(finalPath);
        _emitError(messageId, 'Final file verification failed on disk.');
        return null;
      }

      debugPrint('[MediaDownload] Local file verified for message $messageId');

      // ─── Step 9: Persist Media Mapping ────────────────────────────────────
      await MediaStorageService.saveMediaMapping(
        messageId: messageId,
        type: type,
        localPath: finalPath,
      );

      // If image, sync with native device Gallery proper (album: 'OrbiTask')
      if (type == MediaType.image) {
        try {
          await MediaStorageService.saveImageToGallery(finalPath);
        } catch (e) {
          debugPrint('[MediaDownload] Auto gallery sync warning: $e');
        }
      }

      // ─── Step 10: Update State to Downloaded ──────────────────────────────
      notifier.value = MediaDownloadState(
        messageId: messageId,
        state: MediaState.downloaded,
        progress: 1.0,
        localPath: finalPath,
      );
      onProgress?.call(1.0);

      if (openAfter) {
        await openFile(finalPath, mimeType: mimeType);
      }

      return finalPath;
    } on SocketException catch (e) {
      _cleanFile(tempPath);
      _emitError(messageId, 'Network error: ${e.message}');
      return null;
    } on TimeoutException {
      _cleanFile(tempPath);
      _emitError(messageId, 'Download timed out. Please try again.');
      return null;
    } catch (e) {
      _cleanFile(tempPath);
      _emitError(messageId, 'Download failed: $e');
      return null;
    }
  }

  void _emitError(String messageId, String errorMessage) {
    debugPrint('[MediaDownload] Error for message $messageId: $errorMessage');
    final notifier = getNotifier(messageId);
    notifier.value = MediaDownloadState(
      messageId: messageId,
      state: MediaState.error,
      errorMessage: errorMessage,
    );
  }

  void _cleanFile(String path) {
    try {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }

  static String _extractMessageIdFromUrl(String url) {
    try {
      final clean = url.split('?').first;
      final name = clean.split('/').last;
      return name.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    } catch (_) {
      return 'unknown_${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  // ─── Backward Compatibility: downloadAndOpen ───────────────────────────────
  Future<DownloadResult> downloadAndOpen({
    required String url,
    String? mimeType,
    String? fileName,
    MediaType? category,
    void Function(double progress)? onProgress,
    bool openAfter = false,
    BuildContext? context,
    String? messageId,
  }) async {
    final cat = category ??
        MediaStorageService.categoryFor(mimeType: mimeType, fileName: fileName);
    final id = messageId ?? _extractMessageIdFromUrl(url);

    final localPath = await downloadMedia(
      url: url,
      messageId: id,
      type: cat,
      originalFileName: fileName,
      mimeType: mimeType,
      onProgress: onProgress,
      openAfter: openAfter,
      context: context,
    );

    if (localPath != null) {
      return DownloadResult(
        status: DownloadStatus.done,
        localPath: localPath,
      );
    } else {
      final notifier = getNotifier(id);
      return DownloadResult(
        status: DownloadStatus.error,
        errorMessage: notifier.value.errorMessage ?? 'Download failed',
      );
    }
  }
}
