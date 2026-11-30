import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/data/widgets/shimmer_loading.dart';
import 'package:projectchat/features/project/models/project_details_model.dart';
import 'package:projectchat/features/project/screens/project_details/widgets/image_preview_viewer.dart';
import '../models/project_file_model.dart';
import '../services/file_service.dart';
import 'widgets/file_delete_dialog.dart';

/// Professional, comprehensive File Details Screen matching GET /files/{id}
/// and downloading via GET /files/{id}/download with format-specific preview.
class FileDetailsScreen extends StatefulWidget {
  final dynamic fileId;
  final ProjectFileModel? initialFile;

  const FileDetailsScreen({
    super.key,
    required this.fileId,
    this.initialFile,
  });

  @override
  State<FileDetailsScreen> createState() => _FileDetailsScreenState();
}

class _FileDetailsScreenState extends State<FileDetailsScreen> {
  final FileService _service = FileService();
  ProjectFileModel? _file;
  bool _isLoading = false;
  String? _errorMessage;

  // Download & local file state
  bool _isDownloading = false;
  String? _localPath;

  // Audio player state for audio/voice files
  AudioPlayer? _audioPlayer;
  bool _isPlaying = false;
  bool _isAudioLoading = false;
  Duration _audioPosition = Duration.zero;
  Duration _audioDuration = Duration.zero;
  StreamSubscription? _playerStateSub;
  StreamSubscription? _positionSub;
  StreamSubscription? _durationSub;

  @override
  void initState() {
    super.initState();
    _file = widget.initialFile;
    _fetchDetails();
  }

  @override
  void dispose() {
    _disposeAudioPlayer();
    super.dispose();
  }

  void _disposeAudioPlayer() {
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _audioPlayer?.dispose();
    _audioPlayer = null;
  }

  Future<void> _fetchDetails({bool isRefresh = false}) async {
    debugPrint(
        '⚡ [FileDetailsScreen] Fetching details for file ID: ${widget.fileId} (refresh: $isRefresh)');
    if (!isRefresh && _file == null) {
      setState(() => _isLoading = true);
    }
    _errorMessage = null;

    try {
      final fetched = await _service.getFileDetails(widget.fileId);
      if (mounted) {
        setState(() {
          _file = fetched;
          _isLoading = false;
        });
        debugPrint(
            '✅ [FileDetailsScreen] Loaded file: "${fetched.name}" (${fetched.formattedSize}, ${fetched.category}, is_image: ${fetched.isImage}, is_pdf: ${fetched.isPdf})');
        _checkLocalPath();
        if (fetched.isAudio) {
          _initAudioPlayer();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
        debugPrint('❌ [FileDetailsScreen] Failed to load details: $e');
      }
    }
  }

  Future<void> _checkLocalPath() async {
    if (_file == null) return;
    final path = await _service.getLocalPath(_file!);
    if (mounted && path != null) {
      setState(() => _localPath = path);
    }
  }

  Future<void> _initAudioPlayer() async {
    if (_file == null || !_file!.isAudio) return;
    _audioPlayer ??= AudioPlayer();

    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();

    _playerStateSub = _audioPlayer!.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
          _isAudioLoading = state.processingState == ProcessingState.loading ||
              state.processingState == ProcessingState.buffering;
        });
        if (state.processingState == ProcessingState.completed) {
          _audioPlayer!.seek(Duration.zero);
          _audioPlayer!.pause();
        }
      }
    });

    _positionSub = _audioPlayer!.positionStream.listen((pos) {
      if (mounted) setState(() => _audioPosition = pos);
    });

    _durationSub = _audioPlayer!.durationStream.listen((dur) {
      if (mounted && dur != null) setState(() => _audioDuration = dur);
    });

    try {
      final audioUrl = _localPath ?? _file!.resolvedUrl;
      if (audioUrl.isNotEmpty) {
        if (_localPath != null) {
          await _audioPlayer!.setFilePath(_localPath!);
        } else {
          await _audioPlayer!.setUrl(audioUrl);
        }
      }
    } catch (e) {
      debugPrint('⚠️ [FileDetailsScreen] Audio player init error: $e');
    }
  }

  Future<void> _toggleAudioPlay() async {
    if (_audioPlayer == null) return;
    if (_isPlaying) {
      await _audioPlayer!.pause();
    } else {
      await _audioPlayer!.play();
    }
  }

  Future<void> _downloadOrOpenFile() async {
    if (_file == null) return;

    // 1. If already cached, open directly
    if (_localPath != null) {
      final result = await OpenFilex.open(
        _localPath!,
        type: _file!.mimeType.isNotEmpty ? _file!.mimeType : null,
      );
      if (result.type != ResultType.done && mounted) {
        AppToast.warning('Could not open file: ${result.message}');
      }
      return;
    }

    // 2. Download via GET /files/{id}/download
    setState(() {
      _isDownloading = true;
    });

    AppToast.info('Downloading ${_file!.name}...');

    try {
      final downloadedPath = await _service.downloadFile(_file!);
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _localPath = downloadedPath;
        });

        if (downloadedPath != null) {
          AppToast.success('File downloaded successfully');
          final result = await OpenFilex.open(
            downloadedPath,
            type: _file!.mimeType.isNotEmpty ? _file!.mimeType : null,
          );
          if (result.type != ResultType.done && mounted) {
            AppToast.info('Saved to: $downloadedPath');
          }
        } else {
          AppToast.error('Download failed');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDownloading = false);
        AppToast.error('Download error: $e');
      }
    }
  }

  void _openImageFullscreen() {
    if (_file == null) return;
    final detailModel = ProjectFileDetailModel(
      id: _file!.id,
      projectId: _file!.projectId,
      name: _file!.name,
      path: _file!.resolvedUrl,
      mimeType: _file!.mimeType,
      size: _file!.size,
      category: _file!.category,
      createdAt: _file!.createdAt,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ImagePreviewViewer(
          images: [detailModel],
          initialIndex: 0,
          projectId: _file!.projectId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        title: Text(
          _file != null ? _file!.name : 'File Details',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
        actions: [
          if (_file != null) ...[
            IconButton(
              icon: const Icon(Icons.share_outlined),
              tooltip: 'Copy Link',
              onPressed: () {
                final url = _file!.resolvedUrl;
                if (url.isNotEmpty) {
                  Clipboard.setData(ClipboardData(text: url));
                  AppToast.success('File link copied');
                }
              },
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              color: c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: c.border),
              ),
              onSelected: (val) async {
                switch (val) {
                  case 'refresh':
                    _fetchDetails(isRefresh: true);
                    break;
                  case 'copy_url':
                    if (_file != null && _file!.resolvedUrl.isNotEmpty) {
                      Clipboard.setData(
                          ClipboardData(text: _file!.resolvedUrl));
                      AppToast.success('Download link copied');
                    }
                    break;
                  case 'open':
                    _downloadOrOpenFile();
                    break;
                  case 'delete':
                    if (_file != null) {
                      final currentFile = _file!;
                      final nav = Navigator.of(context);
                      final deleted = await FileDeleteDialog.show(context,
                          file: currentFile);
                      if (deleted == true && mounted) {
                        nav.pop(true);
                      }
                    }
                    break;
                }
              },
              itemBuilder: (ctx) => [
                PopupMenuItem(
                  value: 'refresh',
                  child: Row(
                    children: [
                      Icon(Icons.refresh_rounded, size: 18, color: c.accent),
                      const SizedBox(width: 10),
                      Text('Refresh Details',
                          style: TextStyle(color: c.textPrimary)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'copy_url',
                  child: Row(
                    children: [
                      Icon(Icons.link_rounded, size: 18, color: c.textPrimary),
                      const SizedBox(width: 10),
                      Text('Copy URL', style: TextStyle(color: c.textPrimary)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'open',
                  child: Row(
                    children: [
                      Icon(Icons.open_in_new_rounded,
                          size: 18, color: c.textPrimary),
                      const SizedBox(width: 10),
                      Text(_localPath != null ? 'Open File' : 'Download & Open',
                          style: TextStyle(color: c.textPrimary)),
                    ],
                  ),
                ),
                const PopupMenuDivider(height: 1),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 18, color: Colors.redAccent),
                      SizedBox(width: 10),
                      Text(
                        'Delete File',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      body: _buildBody(c),
      bottomNavigationBar: _file != null ? _buildBottomActions(c) : null,
    );
  }

  Widget _buildBody(AppColors c) {
    if (_isLoading) {
      return _buildShimmerLoading(c);
    }

    if (_errorMessage != null && _file == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_rounded, size: 52, color: c.danger),
              const SizedBox(height: 14),
              Text(
                'Failed to load file details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textMuted),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () => _fetchDetails(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_file == null) {
      return const SizedBox.shrink();
    }

    final file = _file!;
    final projectColor = file.project?.parsedColor ?? c.accent;

    return RefreshIndicator(
      onRefresh: () => _fetchDetails(isRefresh: true),
      color: c.accent,
      backgroundColor: c.surface,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Format-specific Preview Hero Card
            _buildFormatPreviewHero(c, file),

            const SizedBox(height: 14),

            // 2. File Title & Badges Hero Card
            _buildFileHeaderCard(c, file, projectColor),

            const SizedBox(height: 14),

            // 3. Text content view (if text file)
            if (file.isText &&
                file.textContent != null &&
                file.textContent!.isNotEmpty) ...[
              _buildTextContentCard(c, file),
              const SizedBox(height: 14),
            ],

            // 4. File Metadata Card
            _buildMetadataCard(c, file, projectColor),

            const SizedBox(height: 14),

            // 5. Uploader & Project Details Card
            _buildUploaderCard(c, file, projectColor),
          ],
        ),
      ),
    );
  }

  /// Format-specific interactive hero preview
  Widget _buildFormatPreviewHero(AppColors c, ProjectFileModel file) {
    // A. Image: Tap to fullscreen zoom
    if (file.isImage && file.resolvedUrl.isNotEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border.withAlpha(90)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: _openImageFullscreen,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 240,
                    width: double.infinity,
                    color: c.accent.withAlpha(15),
                    child: Image.network(
                      file.resolvedUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          _buildFallbackHeroBox(c, file),
                      loadingBuilder: (ctx, child, progress) {
                        if (progress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: progress.expectedTotalBytes != null
                                ? progress.cumulativeBytesLoaded /
                                    progress.expectedTotalBytes!
                                : null,
                            color: c.accent,
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(160),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.fullscreen_rounded,
                              size: 16, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'Full Screen',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // B. Audio / Voice: Interactive player card
    if (file.isAudio) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border.withAlpha(90)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: file.typeColor.withAlpha(25),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.graphic_eq_rounded,
                      size: 32, color: file.typeColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Audio Note / Recording',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        file.formattedSize,
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                // Play / Pause Button
                InkWell(
                  onTap: _isAudioLoading ? null : _toggleAudioPlay,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: file.typeColor,
                      shape: BoxShape.circle,
                    ),
                    child: _isAudioLoading
                        ? const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : Icon(
                            _isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Progress slider
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: file.typeColor,
                thumbColor: file.typeColor,
                inactiveTrackColor: file.typeColor.withAlpha(40),
              ),
              child: Slider(
                min: 0.0,
                max: _audioDuration.inMilliseconds > 0
                    ? _audioDuration.inMilliseconds.toDouble()
                    : 1.0,
                value: _audioPosition.inMilliseconds
                    .clamp(0, _audioDuration.inMilliseconds)
                    .toDouble(),
                onChanged: (val) {
                  _audioPlayer?.seek(Duration(milliseconds: val.toInt()));
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDuration(_audioPosition),
                    style: TextStyle(fontSize: 11, color: c.textMuted),
                  ),
                  Text(
                    _formatDuration(_audioDuration),
                    style: TextStyle(fontSize: 11, color: c.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // C. PDF / Documents / Other: Icon Hero Container
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border.withAlpha(90)),
      ),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: file.typeColor.withAlpha(25),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: file.typeColor.withAlpha(60), width: 1.5),
              ),
              child: Icon(file.typeIcon, size: 64, color: file.typeColor),
            ),
            const SizedBox(height: 14),
            Text(
              file.typeLabel,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: file.typeColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${file.extension} · ${file.formattedSize}',
              style: TextStyle(fontSize: 13, color: c.textMuted),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _downloadOrOpenFile,
              icon: Icon(
                _localPath != null
                    ? Icons.folder_open_rounded
                    : Icons.download_rounded,
                size: 18,
                color: file.typeColor,
              ),
              label: Text(
                _localPath != null ? 'Open Document' : 'Download Document',
                style: TextStyle(
                    color: file.typeColor, fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: file.typeColor),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackHeroBox(AppColors c, ProjectFileModel file) {
    return Center(
      child: Icon(file.typeIcon, size: 64, color: file.typeColor),
    );
  }

  /// File Header Card with title, size pill, category, and date
  Widget _buildFileHeaderCard(
      AppColors c, ProjectFileModel file, Color projectColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SelectableText(
                  file.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: file.typeColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: file.typeColor.withAlpha(80)),
                ),
                child: Text(
                  file.extension,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: file.typeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (file.project != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: projectColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: projectColor.withAlpha(70)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.workspaces_rounded,
                          size: 13, color: projectColor),
                      const SizedBox(width: 5),
                      Text(
                        file.project!.name,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: projectColor,
                        ),
                      ),
                    ],
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.pageBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: c.border),
                ),
                child: Text(
                  file.formattedSize,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              ),
              if (file.formattedDate.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: c.pageBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today_rounded,
                          size: 12, color: c.textMuted),
                      const SizedBox(width: 5),
                      Text(
                        file.formattedDate,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Text / Code viewer card
  Widget _buildTextContentCard(AppColors c, ProjectFileModel file) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.subject_rounded, size: 18, color: c.accent),
                  const SizedBox(width: 8),
                  Text(
                    'Text Content Preview',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.copy_rounded, size: 18),
                tooltip: 'Copy text',
                onPressed: () {
                  if (file.textContent != null) {
                    Clipboard.setData(ClipboardData(text: file.textContent!));
                    AppToast.success('Text copied to clipboard');
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.pageBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.border),
            ),
            child: SelectableText(
              file.textContent!,
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 12.5,
                color: c.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Complete metadata table
  Widget _buildMetadataCard(
      AppColors c, ProjectFileModel file, Color projectColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 18, color: c.accent),
              const SizedBox(width: 8),
              Text(
                'File Information',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: c.border.withAlpha(80)),
          const SizedBox(height: 12),
          _buildMetaRow(c, 'File Name', file.name),
          _buildMetaRow(
              c, 'File Type', '${file.typeLabel} (${file.extension})'),
          _buildMetaRow(c, 'MIME Type',
              file.mimeType.isNotEmpty ? file.mimeType : 'Unknown'),
          _buildMetaRow(
              c, 'Size', '${file.formattedSize} (${file.size} bytes)'),
          if (file.createdAt != null)
            _buildMetaRow(c, 'Created At', file.createdAt!),
          if (file.downloadUrl.isNotEmpty)
            _buildMetaRow(c, 'Download Endpoint', file.downloadUrl,
                isLink: true),
        ],
      ),
    );
  }

  Widget _buildMetaRow(AppColors c, String label, String value,
      {bool isLink = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: c.textMuted,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: isLink ? c.accent : c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Uploader metadata card
  Widget _buildUploaderCard(
      AppColors c, ProjectFileModel file, Color projectColor) {
    if (file.uploader == null) return const SizedBox.shrink();

    final uploader = file.uploader!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withAlpha(90)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: uploader.parsedAvatarColor,
            backgroundImage:
                uploader.avatarUrl != null && uploader.avatarUrl!.isNotEmpty
                    ? NetworkImage(uploader.avatarUrl!)
                    : null,
            child: (uploader.avatarUrl == null || uploader.avatarUrl!.isEmpty)
                ? Text(
                    uploader.initials ?? 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  uploader.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Uploaded this file',
                  style: TextStyle(fontSize: 11.5, color: c.textMuted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: c.accent.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Uploader',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: c.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Docked bottom action bar
  Widget _buildBottomActions(AppColors c) {
    final isCached = _localPath != null;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border.withAlpha(90))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Copy Link
            OutlinedButton(
              onPressed: () {
                if (_file != null && _file!.resolvedUrl.isNotEmpty) {
                  Clipboard.setData(ClipboardData(text: _file!.resolvedUrl));
                  AppToast.success('File link copied');
                }
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: c.border),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              ),
              child: Icon(Icons.link_rounded, color: c.textPrimary, size: 20),
            ),
            const SizedBox(width: 12),

            // Primary Download / Open Button
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isDownloading ? null : _downloadOrOpenFile,
                icon: _isDownloading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        isCached
                            ? Icons.folder_open_rounded
                            : Icons.download_rounded,
                        size: 20,
                      ),
                label: Text(
                  _isDownloading
                      ? 'Downloading...'
                      : (isCached ? 'Open in System Viewer' : 'Download File'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isCached ? const Color(0xFF10B981) : c.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerLoading(AppColors c) {
    return const AppShimmer(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ShimmerBox(height: 220, borderRadius: 18),
            SizedBox(height: 14),
            ShimmerBox(height: 100, borderRadius: 16),
            SizedBox(height: 14),
            ShimmerBox(height: 180, borderRadius: 16),
            SizedBox(height: 14),
            ShimmerBox(height: 80, borderRadius: 16),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
