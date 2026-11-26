/// Explicit state of media in local storage and download lifecycle.
enum MediaState {
  /// File is only on server; user can initiate download.
  remote,

  /// File is actively being downloaded with progress.
  downloading,

  /// File is verified and available locally on disk.
  downloaded,

  /// Download failed after an explicit user attempt; user can retry.
  error,
}

/// Category of media for folder routing.
enum MediaType {
  image,
  voice,
  document,
  video,
}

/// Model capturing current download progress and status for a specific message.
class MediaDownloadState {
  final String messageId;
  final MediaState state;
  final double progress; // 0.0 to 1.0
  final String? localPath;
  final String? errorMessage;

  const MediaDownloadState({
    required this.messageId,
    required this.state,
    this.progress = 0.0,
    this.localPath,
    this.errorMessage,
  });

  bool get isRemote => state == MediaState.remote;
  bool get isDownloading => state == MediaState.downloading;
  bool get isDownloaded => state == MediaState.downloaded;
  bool get isError => state == MediaState.error;

  MediaDownloadState copyWith({
    String? messageId,
    MediaState? state,
    double? progress,
    String? localPath,
    String? errorMessage,
  }) {
    return MediaDownloadState(
      messageId: messageId ?? this.messageId,
      state: state ?? this.state,
      progress: progress ?? this.progress,
      localPath: localPath ?? this.localPath,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
