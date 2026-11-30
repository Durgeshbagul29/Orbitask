import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/features/project/models/project_model.dart';
import 'package:projectchat/features/project/services/project_service.dart';
import '../../controllers/files_controller.dart';

/// Professional Upload File Dialog / Modal matching the app's Task Details design language.
class FileUploadDialog extends StatefulWidget {
  final FilesController controller;
  final dynamic initialProjectId;

  const FileUploadDialog({
    super.key,
    required this.controller,
    this.initialProjectId,
  });

  /// Displays the upload modal and returns true if a file was successfully uploaded.
  static Future<bool?> show(
    BuildContext context, {
    required FilesController controller,
    dynamic initialProjectId,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FileUploadDialog(
        controller: controller,
        initialProjectId: initialProjectId,
      ),
    );
  }

  @override
  State<FileUploadDialog> createState() => _FileUploadDialogState();
}

class _FileUploadDialogState extends State<FileUploadDialog> {
  final ProjectService _projectService = const ProjectService();

  List<ProjectModel> _projects = [];
  dynamic _selectedProjectId;
  String _selectedCategory = 'document';

  dynamic _pickedFile;
  bool _isLoadingProjects = false;
  bool _isUploading = false;
  String? _errorMessage;

  static const List<Map<String, dynamic>> _categoryOptions = [
    {'key': 'document', 'label': 'Document', 'icon': Icons.description_rounded},
    {'key': 'image', 'label': 'Image', 'icon': Icons.image_rounded},
    {'key': 'audio', 'label': 'Audio', 'icon': Icons.graphic_eq_rounded},
    {'key': 'video', 'label': 'Video', 'icon': Icons.videocam_rounded},
    {'key': 'archive', 'label': 'Archive', 'icon': Icons.folder_zip_rounded},
    {'key': 'other', 'label': 'Other', 'icon': Icons.insert_drive_file_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _initProjects();
  }

  int get _fileSize {
    if (_pickedFile?.path != null) {
      final f = File(_pickedFile.path.toString());
      if (f.existsSync()) return f.lengthSync();
    }
    return 0;
  }

  Color _parseProjectColor(String hex) {
    try {
      final clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) {
        return Color(int.parse('0xFF$clean'));
      }
      return const Color(0xFF209D77);
    } catch (_) {
      return const Color(0xFF209D77);
    }
  }

  Future<void> _initProjects() async {
    // 1. Check if controller already has projects loaded
    if (widget.controller.projects.isNotEmpty) {
      _projects = List.from(widget.controller.projects);
    } else {
      setState(() => _isLoadingProjects = true);
      try {
        _projects = await _projectService.getProjects();
      } catch (e) {
        debugPrint('⚠️ [FileUploadDialog] Failed to load projects: $e');
      } finally {
        if (mounted) setState(() => _isLoadingProjects = false);
      }
    }

    // 2. Pre-select project if available
    final currentTarget =
        widget.initialProjectId ?? widget.controller.selectedProjectId;
    if (currentTarget != null &&
        currentTarget.toString().toLowerCase() != 'all') {
      final exists =
          _projects.any((p) => p.id.toString() == currentTarget.toString());
      if (exists) {
        _selectedProjectId = currentTarget;
      }
    }

    // Default to the first available project if none preselected
    if (_selectedProjectId == null && _projects.isNotEmpty) {
      _selectedProjectId = _projects.first.id;
    }

    if (mounted) setState(() {});
  }

  /// Picks a file using FilePicker
  Future<void> _pickFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.any,
      );

      if (files.isNotEmpty) {
        final file = files.first;
        if (file.path != null && File(file.path.toString()).existsSync()) {
          setState(() {
            _pickedFile = file;
            _errorMessage = null;
            _selectedCategory =
                _detectCategoryFromExtension(file.extension?.toString());
          });
        } else {
          AppToast.error('Selected file is not accessible on disk.');
        }
      }
    } catch (e) {
      debugPrint('❌ [FileUploadDialog] File pick error: $e');
      AppToast.error('Could not select file: $e');
    }
  }

  /// Auto-detects category from extension
  String _detectCategoryFromExtension(String? ext) {
    if (ext == null || ext.isEmpty) return 'document';
    final clean = ext.toLowerCase().replaceAll('.', '');

    const imageExts = [
      'jpg',
      'jpeg',
      'png',
      'gif',
      'webp',
      'bmp',
      'svg',
      'heic'
    ];
    const docExts = [
      'pdf',
      'doc',
      'docx',
      'txt',
      'rtf',
      'odt',
      'xls',
      'xlsx',
      'csv',
      'ppt',
      'pptx'
    ];
    const audioExts = ['mp3', 'm4a', 'wav', 'aac', 'ogg', 'flac', 'wma'];
    const videoExts = ['mp4', 'mov', 'avi', 'mkv', 'webm', '3gp'];
    const archiveExts = ['zip', 'rar', '7z', 'tar', 'gz', 'bz2'];

    if (imageExts.contains(clean)) return 'image';
    if (docExts.contains(clean)) return 'document';
    if (audioExts.contains(clean)) return 'audio';
    if (videoExts.contains(clean)) return 'video';
    if (archiveExts.contains(clean)) return 'archive';
    return 'document';
  }

  /// Formats byte count to readable string
  String _formatFileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  /// Handles submit upload
  Future<void> _handleSubmit() async {
    if (_isUploading) return;

    // Validation
    if (_selectedProjectId == null ||
        _selectedProjectId.toString().toLowerCase() == 'all') {
      setState(() =>
          _errorMessage = 'Please choose a target project for this file.');
      AppToast.warning('Please choose a target project');
      return;
    }

    if (_pickedFile == null || _pickedFile!.path == null) {
      setState(() => _errorMessage = 'Please select a file to upload.');
      AppToast.warning('Please select a file to upload');
      return;
    }

    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });

    try {
      final uploaded = await widget.controller.uploadFile(
        projectId: _selectedProjectId,
        filePath: _pickedFile!.path!,
        category: _selectedCategory,
      );

      if (mounted) {
        AppToast.success(
            'File "${uploaded?.name ?? _pickedFile!.name}" uploaded successfully');
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploading = false;
          final raw =
              e.toString().replaceFirst(RegExp(r'^[A-Za-z]+Exception:\s*'), '');
          _errorMessage =
              raw.isEmpty ? 'Failed to upload file. Please try again.' : raw;
        });
        AppToast.error(_errorMessage!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle Bar
              Center(
                child: Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Header
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: c.accent.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.cloud_upload_rounded,
                      color: c.accent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Upload Project File',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Share documents, media, or archives with your team',
                          style: TextStyle(fontSize: 12, color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _isUploading
                        ? null
                        : () => Navigator.of(context).pop(false),
                    icon: Icon(Icons.close_rounded, color: c.textMuted),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Divider(height: 1, color: c.border.withAlpha(80)),
              const SizedBox(height: 18),

              // 1. Project Selection Field
              Text(
                'Target Project *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              _buildProjectDropdown(c),

              const SizedBox(height: 18),

              // 2. File Selection Zone
              Text(
                'Select File *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              _buildFilePickerArea(c),

              const SizedBox(height: 18),

              // 3. Category Selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Category',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  if (_pickedFile != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: c.accent.withAlpha(15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Auto-detected',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: c.accent,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              _buildCategoryChips(c),

              // Error display
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withAlpha(18),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.withAlpha(60)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded,
                          color: Colors.redAccent, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Uploading indicator
              if (_isUploading) ...[
                const SizedBox(height: 18),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: c.accent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Uploading ${_pickedFile?.name ?? "file"}...',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: c.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        backgroundColor: c.border,
                        color: c.accent,
                        minHeight: 5,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isUploading
                          ? null
                          : () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.textPrimary,
                        side: BorderSide(color: c.border),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isUploading ? null : _handleSubmit,
                      icon: _isUploading
                          ? const SizedBox.shrink()
                          : const Icon(Icons.upload_rounded, size: 20),
                      label: Text(
                        _isUploading ? 'Uploading...' : 'Upload File',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Project Selection Dropdown
  Widget _buildProjectDropdown(AppColors c) {
    if (_isLoadingProjects) {
      return Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: c.pageBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.border),
        ),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: c.accent),
            ),
            const SizedBox(width: 12),
            Text('Loading accessible projects...',
                style: TextStyle(color: c.textMuted, fontSize: 13)),
          ],
        ),
      );
    }

    if (_projects.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.pageBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.border),
        ),
        child: Text(
          'No accessible projects found.',
          style: TextStyle(color: c.textMuted, fontSize: 13),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: c.pageBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<dynamic>(
          value: _selectedProjectId,
          isExpanded: true,
          dropdownColor: c.surface,
          borderRadius: BorderRadius.circular(12),
          icon:
              Icon(Icons.arrow_drop_down_rounded, color: c.textMuted, size: 28),
          hint: Text('Select project',
              style: TextStyle(color: c.textMuted, fontSize: 13.5)),
          items: _projects.map((proj) {
            return DropdownMenuItem<dynamic>(
              value: proj.id,
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _parseProjectColor(proj.colorHex),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      proj.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  if (proj.status.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: c.border),
                      ),
                      child: Text(
                        proj.status,
                        style: TextStyle(fontSize: 10, color: c.textMuted),
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
          onChanged: _isUploading
              ? null
              : (val) {
                  setState(() {
                    _selectedProjectId = val;
                    _errorMessage = null;
                  });
                },
        ),
      ),
    );
  }

  /// File Picker Drop/Tap Area
  Widget _buildFilePickerArea(AppColors c) {
    if (_pickedFile != null) {
      final ext = _pickedFile.extension?.toString() ?? '';
      final sizeStr = _formatFileSize(_fileSize);

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.pageBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.accent.withAlpha(90), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: c.accent.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _getIconForCategory(_selectedCategory),
                color: c.accent,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _pickedFile!.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: c.border),
                        ),
                        child: Text(
                          ext.toUpperCase().isEmpty
                              ? 'FILE'
                              : ext.toUpperCase(),
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: c.accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        sizeStr,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.close_rounded, color: c.textMuted, size: 20),
              tooltip: 'Remove file',
              onPressed: _isUploading
                  ? null
                  : () {
                      setState(() {
                        _pickedFile = null;
                        _errorMessage = null;
                      });
                    },
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: _isUploading ? null : _pickFile,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: c.pageBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: c.border,
            style: BorderStyle.solid,
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: c.accent.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.folder_open_rounded,
                color: c.accent,
                size: 26,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap to browse device file',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Supports Images, Documents, Audio, Video & Archives',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: c.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  /// Category Selection Chips
  Widget _buildCategoryChips(AppColors c) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _categoryOptions.map((opt) {
          final isSelected = _selectedCategory == opt['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    opt['icon'] as IconData,
                    size: 15,
                    color: isSelected ? Colors.white : c.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(opt['label'] as String),
                ],
              ),
              selected: isSelected,
              selectedColor: c.accent,
              backgroundColor: c.pageBg,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : c.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 12,
              ),
              side: BorderSide(
                color: isSelected ? c.accent : c.border,
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              onSelected: _isUploading
                  ? null
                  : (selected) {
                      if (selected) {
                        setState(
                            () => _selectedCategory = opt['key'] as String);
                      }
                    },
            ),
          );
        }).toList(),
      ),
    );
  }

  IconData _getIconForCategory(String category) {
    switch (category) {
      case 'image':
        return Icons.image_rounded;
      case 'audio':
        return Icons.graphic_eq_rounded;
      case 'video':
        return Icons.videocam_rounded;
      case 'archive':
        return Icons.folder_zip_rounded;
      case 'document':
      default:
        return Icons.description_rounded;
    }
  }
}
