import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';
import '../models/media_download_state.dart';

/// Legacy enum alias for backward compatibility
typedef MediaCategory = MediaType;

/// Manages the `OrbiTask/` folder structure, deterministic filename generation,
/// verified atomic file placement, persistent mapping, and native Gallery synchronization.
///
/// Hierarchy in Internal Storage:
/// ```text
/// OrbiTask/
/// ├── Images/
/// ├── Voice/
/// └── Documents/
/// ```
class MediaStorageService {
  MediaStorageService._();

  static const String _root = 'OrbiTask';
  static final Map<MediaType, String> _folders = {
    MediaType.image: 'Images',
    MediaType.voice: 'Voice',
    MediaType.document: 'Documents',
    MediaType.video: 'Videos',
  };

  static final GetStorage _storageBox = GetStorage('OrbiTaskMedia');

  /// Returns (and creates if missing) the target folder for [type].
  static Future<Directory> folderFor(MediaType type) async {
    final base = await _baseDir();
    final subFolder = _folders[type] ?? 'Documents';
    final targetPath = base.path.endsWith(_root)
        ? '${base.path}/$subFolder'
        : '${base.path}/$_root/$subFolder';
    final folder = Directory(targetPath);
    if (!folder.existsSync()) {
      await folder.create(recursive: true);
    }
    return folder;
  }

  /// Generates a stable, deterministic local filename based on [messageId] and extension.
  /// Example: `message_107.jpg`, `message_109.m4a`, `message_125.pdf`
  static String generateStableFileName({
    required String messageId,
    required MediaType type,
    String? originalFileName,
    String? mimeType,
    String? url,
  }) {
    final ext = extractExtension(
      originalFileName: originalFileName,
      mimeType: mimeType,
      url: url,
      type: type,
    );
    return 'message_$messageId.$ext';
  }

  /// Generates the temporary download filename used while streaming.
  /// Example: `.message_107.jpg.download`
  static String generateTempFileName({
    required String messageId,
    required MediaType type,
    String? originalFileName,
    String? mimeType,
    String? url,
  }) {
    final stable = generateStableFileName(
      messageId: messageId,
      type: type,
      originalFileName: originalFileName,
      mimeType: mimeType,
      url: url,
    );
    return '.$stable.download';
  }

  /// Returns the final destination path for a given message media.
  static Future<String> getFinalPath({
    required String messageId,
    required MediaType type,
    String? originalFileName,
    String? mimeType,
    String? url,
  }) async {
    final dir = await folderFor(type);
    final fileName = generateStableFileName(
      messageId: messageId,
      type: type,
      originalFileName: originalFileName,
      mimeType: mimeType,
      url: url,
    );
    return '${dir.path}/$fileName';
  }

  /// Returns the temporary download path for a given message media.
  static Future<String> getTempPath({
    required String messageId,
    required MediaType type,
    String? originalFileName,
    String? mimeType,
    String? url,
  }) async {
    final dir = await folderFor(type);
    final tempName = generateTempFileName(
      messageId: messageId,
      type: type,
      originalFileName: originalFileName,
      mimeType: mimeType,
      url: url,
    );
    return '${dir.path}/$tempName';
  }

  /// Checks if a file path is non-null, actually exists on disk, and has size > 0.
  static bool isFileValid(String? path) {
    if (path == null || path.isEmpty) return false;
    try {
      final f = File(path);
      return f.existsSync() && f.lengthSync() > 0;
    } catch (_) {
      return false;
    }
  }

  /// Legacy helper for compatibility
  static bool existsAndValid(String? path) => isFileValid(path);

  /// Checks whether a media file for [messageId] already exists locally.
  ///
  /// Verification process:
  /// 1. Reads stored path from persistent metadata box.
  /// 2. Verifies `File.existsSync()` and `lengthSync() > 0`.
  ///    - If verified: returns path.
  ///    - If stale/deleted: removes mapping.
  /// 3. Checks deterministic file location (`OrbiTask/<Category>/message_<id>.<ext>`).
  ///    - If verified: saves mapping and returns path.
  /// 4. Otherwise returns null (not downloaded).
  static Future<String?> checkExistingLocalFile({
    required String messageId,
    required MediaType type,
    String? originalFileName,
    String? mimeType,
    String? url,
  }) async {
    if (messageId.isEmpty || messageId == '0') return null;

    // 1. Check persistent mapping
    final storedPath = _storageBox.read<String>('msg_$messageId');
    if (isFileValid(storedPath)) {
      return storedPath;
    } else if (storedPath != null) {
      // Stale record: file was deleted from disk
      await _storageBox.remove('msg_$messageId');
    }

    // 2. Check deterministic path directly on filesystem
    try {
      final expectedPath = await getFinalPath(
        messageId: messageId,
        type: type,
        originalFileName: originalFileName,
        mimeType: mimeType,
        url: url,
      );

      if (isFileValid(expectedPath)) {
        await saveMediaMapping(
          messageId: messageId,
          type: type,
          localPath: expectedPath,
        );
        return expectedPath;
      }
    } catch (e) {
      debugPrint('[MediaStorageService] Error checking deterministic path: $e');
    }

    return null;
  }

  /// Persists local path mapping so media state survives app restarts and navigation.
  static Future<void> saveMediaMapping({
    required String messageId,
    required MediaType type,
    required String localPath,
  }) async {
    if (messageId.isEmpty || messageId == '0') return;
    await _storageBox.write('msg_$messageId', localPath);
    await _storageBox.write('msg_${messageId}_type', type.name);
    await _storageBox.save();
  }

  /// Removes persistent mapping for [messageId].
  static Future<void> removeMediaMapping(String messageId) async {
    await _storageBox.remove('msg_$messageId');
    await _storageBox.remove('msg_${messageId}_type');
    await _storageBox.save();
  }

  /// Extracts the file extension cleanly from filename, URL, or MIME type.
  static String extractExtension({
    String? originalFileName,
    String? mimeType,
    String? url,
    required MediaType type,
  }) {
    // 1. Check original filename
    if (originalFileName != null && originalFileName.contains('.')) {
      final ext = originalFileName.split('.').last.toLowerCase().trim();
      if (ext.isNotEmpty &&
          ext.length <= 5 &&
          !ext.contains('?') &&
          !ext.contains('/')) {
        return ext;
      }
    }

    // 2. Check URL (strip query string)
    if (url != null && url.isNotEmpty) {
      final clean = url.split('?').first.split('#').first;
      if (clean.contains('.')) {
        final ext = clean.split('.').last.toLowerCase().trim();
        if (ext.isNotEmpty && ext.length <= 5 && !ext.contains('/')) {
          return ext;
        }
      }
    }

    // 3. Check MIME type
    final mime = (mimeType ?? '').toLowerCase().trim();
    if (mime == 'image/png') return 'png';
    if (mime == 'image/jpeg' || mime == 'image/jpg') return 'jpg';
    if (mime == 'image/webp') return 'webp';
    if (mime == 'image/gif') return 'gif';
    if (mime == 'image/svg+xml') return 'svg';
    if (mime == 'audio/m4a' || mime == 'audio/mp4') return 'm4a';
    if (mime == 'audio/mpeg' || mime == 'audio/mp3') return 'mp3';
    if (mime == 'audio/wav' || mime == 'audio/x-wav') return 'wav';
    if (mime == 'audio/ogg' || mime == 'audio/opus') return 'ogg';
    if (mime == 'audio/aac') return 'aac';
    if (mime == 'audio/webm') return 'webm';
    if (mime == 'application/pdf') return 'pdf';
    if (mime == 'application/zip') return 'zip';
    if (mime.contains('word') || mime.contains('document')) return 'docx';
    if (mime.contains('excel') || mime.contains('sheet')) return 'xlsx';
    if (mime.contains('powerpoint') || mime.contains('presentation'))
      return 'pptx';

    // 4. Fallback defaults per MediaType
    switch (type) {
      case MediaType.image:
        return 'jpg';
      case MediaType.voice:
        return 'webm';
      case MediaType.document:
        return 'pdf';
      case MediaType.video:
        return 'mp4';
    }
  }

  /// Determines [MediaType] based on MIME type, filename, or message type.
  static MediaType categoryFor({
    String? mimeType,
    String? fileName,
    String? messageType,
  }) {
    final mType = (messageType ?? '').toLowerCase().trim();
    if (mType == 'image') return MediaType.image;
    if (mType == 'voice' || mType == 'audio') return MediaType.voice;

    final mime = (mimeType ?? '').toLowerCase();
    final name = (fileName ?? '').toLowerCase();

    if (mType == 'video' ||
        mime.startsWith('video/') ||
        name.endsWith('.mp4') ||
        name.endsWith('.mov') ||
        name.endsWith('.avi') ||
        name.endsWith('.mkv') ||
        name.endsWith('.webm') ||
        name.endsWith('.3gp')) {
      return MediaType.video;
    }

    if (mime.startsWith('image/') ||
        name.endsWith('.png') ||
        name.endsWith('.jpg') ||
        name.endsWith('.jpeg') ||
        name.endsWith('.gif') ||
        name.endsWith('.webp') ||
        name.endsWith('.svg') ||
        name.endsWith('.bmp')) {
      return MediaType.image;
    }

    if (mime.startsWith('audio/') ||
        name.endsWith('.m4a') ||
        name.endsWith('.mp3') ||
        name.endsWith('.ogg') ||
        name.endsWith('.aac') ||
        name.endsWith('.wav') ||
        name.endsWith('.opus') ||
        name.endsWith('.webm')) {
      return MediaType.voice;
    }

    return MediaType.document;
  }

  /// Legacy helper for path resolution
  static Future<String> localPathFor(
    String url,
    MediaType category, {
    String? preferredName,
  }) async {
    final folder = await folderFor(category);
    final cleanUrl = url.split('?').first;
    var base = preferredName ?? cleanUrl.split('/').last;
    base = base.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    if (base.isEmpty)
      base = 'attachment_${DateTime.now().millisecondsSinceEpoch}';
    return '${folder.path}/$base';
  }

  // ─── Native Gallery Integration ───────────────────────────────────────────

  /// Saves an image file to the device's native Gallery (album: 'OrbiTask')
  /// using MediaStore so it immediately appears in the Gallery/Photos app.
  static Future<bool> saveImageToGallery(String filePath) async {
    try {
      if (!isFileValid(filePath)) return false;
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: true);
        if (!granted) {
          debugPrint(
              '[MediaStorageService] Gallery access permission not granted');
          return false;
        }
      }
      await Gal.putImage(filePath, album: 'OrbiTask');
      debugPrint(
          '[MediaStorageService] Successfully saved to Gallery: $filePath');
      return true;
    } catch (e) {
      debugPrint('[MediaStorageService] Error saving to gallery: $e');
      return false;
    }
  }

  /// Saves a video file to the device's native Gallery (album: 'OrbiTask')
  /// using MediaStore so it immediately appears in the Gallery/Photos app.
  static Future<bool> saveVideoToGallery(String filePath) async {
    try {
      if (!isFileValid(filePath)) return false;
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: true);
        if (!granted) {
          debugPrint(
              '[MediaStorageService] Gallery access permission not granted');
          return false;
        }
      }
      await Gal.putVideo(filePath, album: 'OrbiTask');
      debugPrint(
          '[MediaStorageService] Successfully saved video to Gallery: $filePath');
      return true;
    } catch (e) {
      debugPrint('[MediaStorageService] Error saving video to gallery: $e');
      return false;
    }
  }

  // ─── Internal base directory helper ────────────────────────────────────────

  /// Resolves the internal storage directory for OrbiTask.
  /// Strategy:
  /// 1. Try public internal storage root: `/storage/emulated/0/OrbiTask`
  /// 2. Try standard public Downloads directory: `/storage/emulated/0/Download/OrbiTask`
  /// 3. Fallback to path_provider getDownloadsDirectory / external storage / app docs.
  static Future<Directory> _baseDir() async {
    if (Platform.isAndroid) {
      // 1. Try public internal storage root (/storage/emulated/0/OrbiTask)
      try {
        final publicOrbiTask = Directory('/storage/emulated/0/OrbiTask');
        if (!publicOrbiTask.existsSync()) {
          publicOrbiTask.createSync(recursive: true);
        }
        // Verify write access
        final testFile = File('${publicOrbiTask.path}/.test_access');
        testFile.writeAsStringSync('ok');
        testFile.deleteSync();
        return publicOrbiTask;
      } catch (_) {
        // Scoped storage on Android 11+ restricts arbitrary root writes without MANAGE permission
      }

      // 2. Try public Download folder (/storage/emulated/0/Download/OrbiTask)
      // This is publicly visible to users in device File Managers under Internal Storage > Download > OrbiTask
      try {
        final downloadOrbiTask =
            Directory('/storage/emulated/0/Download/OrbiTask');
        if (!downloadOrbiTask.existsSync()) {
          downloadOrbiTask.createSync(recursive: true);
        }
        final testFile = File('${downloadOrbiTask.path}/.test_access');
        testFile.writeAsStringSync('ok');
        testFile.deleteSync();
        return downloadOrbiTask;
      } catch (_) {}

      // 3. Try path_provider getDownloadsDirectory()
      try {
        final dl = await getDownloadsDirectory();
        if (dl != null) {
          final dir = Directory('${dl.path}/OrbiTask');
          if (!dir.existsSync()) dir.createSync(recursive: true);
          return dir;
        }
      } catch (_) {}

      // 4. Try external storage directories
      try {
        final dirs = await getExternalStorageDirectories();
        if (dirs != null && dirs.isNotEmpty) {
          final dir = Directory('${dirs.first.path}/OrbiTask');
          if (!dir.existsSync()) dir.createSync(recursive: true);
          return dir;
        }
      } catch (_) {}
    }

    final appDoc = await getApplicationDocumentsDirectory();
    final dir = Directory('${appDoc.path}/OrbiTask');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }
}

/// Backward compatibility alias
typedef LocalStorageService = MediaStorageService;
