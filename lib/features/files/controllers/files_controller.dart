import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:projectchat/features/project/models/project_model.dart';
import 'package:projectchat/features/project/services/project_service.dart';
import '../models/project_file_model.dart';
import '../services/file_service.dart';

/// Controller managing live files state, project filters, categories, search, sorting and downloads.
class FilesController extends ChangeNotifier {
  final FileService _fileService;
  final ProjectService _projectService;

  FilesController({
    FileService? fileService,
    ProjectService? projectService,
    dynamic initialProjectId,
  })  : _fileService = fileService ?? FileService(),
        _projectService = projectService ?? const ProjectService(),
        _selectedProjectId = initialProjectId ?? 'all';

  List<ProjectFileModel> _files = [];
  List<ProjectModel> _projects = [];
  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;

  dynamic _selectedProjectId = 'all'; // 'all' or int/String id
  String _selectedCategory =
      'all'; // 'all', 'document', 'image', 'audio', 'video', 'archive'
  String _searchQuery = '';
  bool _isGridView = true;
  String _sortBy = 'newest'; // 'newest', 'oldest', 'name', 'size'

  // Getters
  List<ProjectFileModel> get allFiles => _files;
  List<ProjectModel> get projects => _projects;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;

  dynamic get selectedProjectId => _selectedProjectId;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isGridView => _isGridView;
  String get sortBy => _sortBy;

  /// Returns the actively selected ProjectModel if any
  ProjectModel? get selectedProjectModel {
    if (_selectedProjectId == null || _selectedProjectId.toString() == 'all') {
      return null;
    }
    try {
      return _projects.firstWhere(
        (p) => p.id.toString() == _selectedProjectId.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Filtered, searched, and sorted files list
  List<ProjectFileModel> get filteredFiles {
    var result = _files.where((f) {
      // 1. Project Filter (in case backend returned broader dataset)
      if (_selectedProjectId != null &&
          _selectedProjectId.toString().toLowerCase() != 'all') {
        if (f.projectId.toString() != _selectedProjectId.toString()) {
          return false;
        }
      }

      // 2. Category Filter
      if (_selectedCategory != 'all') {
        final cat = _selectedCategory.toLowerCase();
        if (cat == 'document' && !f.isDocument) return false;
        if (cat == 'image' && !f.isImage) return false;
        if (cat == 'audio' && !f.isAudio) return false;
        if (cat == 'video' && !f.isVideo) return false;
        if (cat == 'archive' && !f.isArchive) return false;
      }

      // 3. Search Query Filter
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesName = f.name.toLowerCase().contains(q);
        final matchesProject =
            f.project?.name.toLowerCase().contains(q) ?? false;
        final matchesUploader =
            f.uploader?.name.toLowerCase().contains(q) ?? false;
        final matchesExt = f.extension.toLowerCase().contains(q);
        if (!matchesName &&
            !matchesProject &&
            !matchesUploader &&
            !matchesExt) {
          return false;
        }
      }

      return true;
    }).toList();

    // 4. Sort
    result.sort((a, b) {
      switch (_sortBy) {
        case 'oldest':
          final dtA = DateTime.tryParse(a.createdAt ?? '') ?? DateTime(1970);
          final dtB = DateTime.tryParse(b.createdAt ?? '') ?? DateTime(1970);
          return dtA.compareTo(dtB);
        case 'name':
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case 'size':
          return b.size.compareTo(a.size);
        case 'newest':
        default:
          final dtA = DateTime.tryParse(a.createdAt ?? '') ?? DateTime(1970);
          final dtB = DateTime.tryParse(b.createdAt ?? '') ?? DateTime(1970);
          return dtB.compareTo(dtA);
      }
    });

    return result;
  }

  /// Calculates file count per category
  int countForCategory(String category) {
    if (category == 'all') return _files.length;
    final cat = category.toLowerCase();
    return _files.where((f) {
      if (cat == 'document') return f.isDocument;
      if (cat == 'image') return f.isImage;
      if (cat == 'audio') return f.isAudio;
      if (cat == 'video') return f.isVideo;
      if (cat == 'archive') return f.isArchive;
      return false;
    }).length;
  }

  /// Initializes controller by loading projects and files
  Future<void> initialize() async {
    await fetchProjects();
    await fetchFiles();
  }

  /// Fetches available projects for filter chips
  Future<void> fetchProjects() async {
    try {
      _projects = await _projectService.getProjects();
      notifyListeners();
    } catch (e) {
      debugPrint('⚠️ [FilesController] fetchProjects error: $e');
    }
  }

  /// Fetches files from API: GET /files?project_id={{projectId}}
  Future<void> fetchFiles({dynamic projectId, bool isRefresh = false}) async {
    final targetProjectId = projectId ?? _selectedProjectId;

    debugPrint(
        '⚡ [FilesController] Starting fetchFiles for project: "$targetProjectId" (isRefresh: $isRefresh)');

    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      var projectIds = _projects.map((p) => p.id).toList();
      if (projectIds.isEmpty) {
        try {
          final fetched = await _projectService.getProjects();
          if (fetched.isNotEmpty) {
            _projects = fetched;
            projectIds = _projects.map((p) => p.id).toList();
          }
        } catch (_) {}
      }

      final data = await _fileService.getFiles(
        projectId: targetProjectId,
        fallbackProjectIds: projectIds,
      );
      _files = data;
      _errorMessage = null;
      debugPrint(
          '⚡ [FilesController] fetchFiles completed: ${_files.length} files in state, ${filteredFiles.length} match current filters');
    } catch (e) {
      final raw =
          e.toString().replaceFirst(RegExp(r'^[A-Za-z]+Exception:\s*'), '');
      final lower = raw.toLowerCase();
      if (lower.contains('accessibleprojectids') ||
          lower.contains('call to undefined') ||
          lower.contains('badmethodcall') ||
          lower.contains('syntax error') ||
          lower.contains('sqlstate') ||
          lower.contains('server error') ||
          lower.contains('internal server') ||
          lower.contains('illuminate\\') ||
          lower.contains('.php')) {
        _errorMessage =
            'Unable to load all files at this moment. Please select a specific project or tap retry.';
      } else {
        _errorMessage = raw.isEmpty
            ? 'Something went wrong while fetching files. Please try again.'
            : raw;
      }
      debugPrint('❌ [FilesController] fetchFiles error: $e');
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// Changes selected project filter and reloads files
  Future<void> selectProject(dynamic projectId) async {
    if (_selectedProjectId == projectId) return;
    debugPrint('🎯 [FilesController] Project filter changed to: $projectId');
    _selectedProjectId = projectId;
    notifyListeners();
    await fetchFiles(projectId: projectId);
  }

  /// Changes selected category chip
  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    debugPrint('🏷️ [FilesController] Category filter changed to: "$category"');
    _selectedCategory = category;
    notifyListeners();
  }

  /// Updates live search query
  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    debugPrint(
        '🔍 [FilesController] Search query updated: "$_searchQuery" (${filteredFiles.length} matches)');
    notifyListeners();
  }

  /// Toggles Grid vs List view
  void toggleViewMode() {
    _isGridView = !_isGridView;
    debugPrint(
        '🔄 [FilesController] View mode toggled to: ${_isGridView ? "Grid" : "List"}');
    notifyListeners();
  }

  void setGridView(bool isGrid) {
    if (_isGridView == isGrid) return;
    _isGridView = isGrid;
    notifyListeners();
  }

  /// Sets sorting order
  void setSortBy(String sort) {
    if (_sortBy == sort) return;
    debugPrint('🔀 [FilesController] Sort order changed to: $sort');
    _sortBy = sort;
    notifyListeners();
  }

  /// Downloads file or opens if already downloaded
  Future<bool> downloadOrOpenFile(ProjectFileModel file) async {
    debugPrint(
        '🚀 [FilesController] downloadOrOpenFile initiated for file #${file.id}: "${file.name}"');
    try {
      final existingPath = await _fileService.getLocalPath(file);
      if (existingPath != null) {
        debugPrint(
            '📂 [FilesController] File already cached locally at: $existingPath — opening with OpenFilex');
        final result = await OpenFilex.open(
          existingPath,
          type: file.mimeType.isNotEmpty ? file.mimeType : null,
        );
        return result.type == ResultType.done;
      }

      debugPrint(
          '⬇️ [FilesController] File not found in local cache — downloading from server...');
      final downloadedPath = await _fileService.downloadFile(file);
      if (downloadedPath != null) {
        debugPrint(
            '📂 [FilesController] File downloaded to: $downloadedPath — opening with OpenFilex');
        final result = await OpenFilex.open(
          downloadedPath,
          type: file.mimeType.isNotEmpty ? file.mimeType : null,
        );
        return result.type == ResultType.done;
      }
      return false;
    } catch (e) {
      debugPrint('❌ [FilesController] downloadOrOpenFile error: $e');
      return false;
    }
  }

  bool _isUploading = false;
  bool get isUploading => _isUploading;

  bool _isDeleting = false;
  bool get isDeleting => _isDeleting;

  /// Uploads a file via multipart form-data, prepends to list, and notifies listeners
  Future<ProjectFileModel?> uploadFile({
    required dynamic projectId,
    required String filePath,
    String? category,
    String? mimeType,
  }) async {
    _isUploading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newFile = await _fileService.uploadFile(
        projectId: projectId,
        filePath: filePath,
        category: category,
        mimeType: mimeType,
      );

      // Prepend to current file list
      _files.insert(0, newFile);
      debugPrint(
          '✅ [FilesController] File uploaded successfully: [#${newFile.id}] "${newFile.name}"');
      notifyListeners();
      return newFile;
    } catch (e) {
      debugPrint('❌ [FilesController] uploadFile error: $e');
      rethrow;
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  /// Deletes a file by ID, removes from local list, and notifies listeners
  Future<bool> deleteFile(dynamic fileId) async {
    _isDeleting = true;
    notifyListeners();

    try {
      final success = await _fileService.deleteFile(fileId);
      if (success) {
        _files.removeWhere((f) => f.id.toString() == fileId.toString());
        debugPrint(
            '✅ [FilesController] File #$fileId deleted and removed from state');
        notifyListeners();
      }
      return success;
    } catch (e) {
      debugPrint('❌ [FilesController] deleteFile error: $e');
      rethrow;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }
}
